import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/constants/cache_keys.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/home_category.dart';
import '../../content/models/localized_text.dart';
import '../../content/repo/catalog_repo.dart';
import '../../content/repo/content_repo.dart';
import '../../game/models/game_models.dart';
import '../../games_store/models/game_balance.dart';
import '../../games_store/models/game_summary.dart';
import '../../games_store/repo/games_repo.dart';
import '../../games_store/repo/online_games_repo.dart';
import '../../game/engine/online_game_mapper.dart';
import '../../online_room/models/room.dart';
import '../../online_room/repo/room_repo.dart';

class HomeState extends Equatable {
  const HomeState({
    this.categories = const GenericListState<HomeCategory>(),
    this.lastGame,
    this.balance = const GenericDataState<GameBalance>(),
    this.room,
  });

  /// The carousel cards, in the server's order.
  final GenericListState<HomeCategory> categories;

  /// The newest unfinished game, on this device or (signed in) on the
  /// player's account: «كمّل الجيم».
  final Game? lastGame;

  /// The signed-in player's games; empty when signed out.
  final GenericDataState<GameBalance> balance;

  /// The online room whose game this player is in the middle of.
  final Room? room;

  /// «كمّل الجيم» has something to open.
  bool get hasGame => room != null || lastGame != null;

  /// At least one card is a new category: show «فئات جديدة».
  bool get hasNewCategories => categories.data.any((c) => c.isNew);

  HomeState copyWith({
    GenericListState<HomeCategory>? categories,
    Game? Function()? lastGame,
    GenericDataState<GameBalance>? balance,
    Room? Function()? room,
  }) => HomeState(
    categories: categories ?? this.categories,
    lastGame: lastGame == null ? this.lastGame : lastGame(),
    balance: balance ?? this.balance,
    room: room == null ? this.room : room(),
  );

  @override
  List<Object?> get props => [categories, lastGame, balance, room];
}

/// Home (S01): the category carousel, the unfinished game and the balance.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required this.contentRepo,
    required this.gamesRepo,
    this.catalogRepo,
    this.onlineGamesRepo,
    this.roomRepo,
    this.cacheHelper,
  }) : super(const HomeState());

  /// Keeps the last cards from the server, shown at once on the next start
  /// so a slow connection never leaves the carousel empty.
  final CacheHelper? cacheHelper;

  /// The local content, used for the cards when the server is not reachable.
  final ContentRepo contentRepo;
  final GamesRepo gamesRepo;

  /// Null when the app runs without Supabase.
  final CatalogRepo? catalogRepo;
  final OnlineGamesRepo? onlineGamesRepo;
  final RoomRepo? roomRepo;

  /// How many cards the local fallback shows (the server's default too).
  static const int fallbackCount = 6;

  Future<void> load() async {
    emit(state.copyWith(categories: state.categories.asLoading()));
    await Future.wait([loadCategories(), loadLastGame()]);
  }

  /// The carousel only (the free-game gate shows it too). The last cards
  /// from the server show while the server answers; it is asked every time,
  /// so new categories appear. Without internet the home shows «النت فصل!».
  Future<void> loadCategories() async {
    final saved = _savedCategories();
    if (saved.isNotEmpty && state.categories.data.isEmpty && !isClosed) {
      emit(state.copyWith(categories: GenericListState(data: saved, loading: true)));
    }
    final repo = catalogRepo;
    if (repo != null) {
      final online = await repo.getHomeCategories();
      if (isClosed) return;
      final failure = online.fold((f) => f, (_) => null);
      if (failure != null) return emit(state.copyWith(categories: state.categories.asFailed(failure)));
      final fromServer = online.getOrElse(() => const []);
      if (fromServer.isNotEmpty) {
        emit(state.copyWith(categories: GenericListState(data: fromServer)));
        await cacheHelper?.put(CacheKeys.homeCategories, [for (final c in fromServer) c.toJson()]);
        return;
      }
    }
    // No server (or nothing published yet): the device's own categories.
    final local = await contentRepo.loadContent();
    if (isClosed) return;
    local.fold(
      (failure) => emit(state.copyWith(categories: state.categories.asFailed(failure))),
      (bundle) => emit(
        state.copyWith(
          categories: GenericListState(
            data: [
              for (final c in bundle.allCategories.take(fallbackCount))
                HomeCategory(
                  id: c.id,
                  sectionId: '',
                  name: LocalizedText(ar: c.name),
                  imageUrl: '',
                  mode: c.mode,
                ),
            ],
          ),
        ),
      ),
    );
  }

  List<HomeCategory> _savedCategories() {
    final raw = cacheHelper?.get(CacheKeys.homeCategories);
    if (raw is! List) return const [];
    return [for (final e in raw.whereType<Map>()) HomeCategory.fromCache(Map<String, dynamic>.from(e))];
  }

  /// Reloads the unfinished game (after coming back from a game). When
  /// [signedIn], a newer unfinished game on the account (played on another
  /// device, or this app was reinstalled) is fetched and saved on the device.
  Future<void> loadLastGame({bool signedIn = false}) async {
    final games = await gamesRepo.listGames();
    if (isClosed) return;
    final open = games.getOrElse(() => const []).where((g) => g.status == GameStatus.inProgress).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final last = open.firstOrNull;
    emit(state.copyWith(lastGame: () => last));

    await _loadRoom(signedIn: signedIn);
    if (isClosed) return;

    final repo = onlineGamesRepo;
    if (!signedIn || repo == null) return;
    final summaries = (await repo.listMyGames()).getOrElse(() => const []);
    final unfinished = summaries.where((g) => g.status == GameStatus.inProgress).toList()
      ..sort((a, b) => (b.updatedAt ?? DateTime(2000)).compareTo(a.updatedAt ?? DateTime(2000)));
    if (isClosed) return;
    for (final summary in unfinished) {
      // A game of an online room opens from «ألعابي», so it is refused here
      // and the next one is tried.
      if (!await _takeFromServer(repo, summary, last, open)) continue;
      return;
    }
  }

  /// The online game this player is in the middle of: «كمّل الجيم» goes back
  /// to it before any game on this phone.
  Future<void> _loadRoom({required bool signedIn}) async {
    final repo = roomRepo;
    final rooms = !signedIn || repo == null ? const <Room>[] : (await repo.getMyRooms()).getOrElse(() => const []);
    if (isClosed) return;
    // The game started last. Not the server's order (last changed): opening an
    // old room gives it a new code, which would put it first.
    final running = rooms.where((r) => r.status == RoomStatus.playing).toList()
      ..sort((a, b) => (b.startedAt ?? DateTime(2000)).compareTo(a.startedAt ?? DateTime(2000)));
    emit(state.copyWith(room: () => running.firstOrNull));
  }

  /// Saves and shows the account's game when it is newer than [last]. `false`
  /// when the server does not give it.
  Future<bool> _takeFromServer(OnlineGamesRepo repo, GameSummary newest, Game? last, List<Game> open) async {
    final serverTime = newest.updatedAt ?? DateTime(2000);
    if (last != null && !last.updatedAt.isBefore(serverTime)) return true;
    final local = open.where((g) => g.id == newest.id).firstOrNull;
    if (local != null && !local.updatedAt.isBefore(serverTime)) return true;

    final result = await repo.getGame(newest.id);
    if (isClosed) return true;
    final failure = result.fold((f) => f, (_) => null);
    if (failure is BackendFailure && failure.error == BackendError.roomGame) return false;
    final online = result.fold((_) => null, (g) => g);
    if (online == null) return true;
    final game = OnlineGameMapper.toGame(online);
    await gamesRepo.saveGame(game);
    if (!isClosed) emit(state.copyWith(lastGame: () => game));
    return true;
  }

  /// The balance pill: loads it when [signedIn], clears it otherwise.
  Future<void> loadBalance({required bool signedIn}) async {
    final repo = onlineGamesRepo;
    if (!signedIn || repo == null) {
      emit(state.copyWith(balance: const GenericDataState()));
      return;
    }
    emit(state.copyWith(balance: state.balance.asLoading()));
    final result = await repo.getBalance();
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(balance: state.balance.asFailed(failure))),
      (balance) => emit(state.copyWith(balance: GenericDataState(data: balance))),
    );
  }
}
