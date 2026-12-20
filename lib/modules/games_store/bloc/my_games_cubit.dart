import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/remote/failure.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../game/engine/online_game_mapper.dart';
import '../../game/models/game_models.dart';
import '../../online_room/models/room.dart';
import '../../online_room/repo/room_repo.dart';
import '../models/game_summary.dart';
import '../repo/games_repo.dart';
import '../repo/online_games_repo.dart';

/// One row of "My games": the server's summary, merged with the device copy.
class MyGame extends Equatable {
  const MyGame({required this.summary, this.onDevice = false, this.onServer = true, this.room});

  /// A game only the device has (offline, or not synced yet).
  factory MyGame.fromDevice(Game game) => MyGame(
    summary: GameSummary(
      id: game.id,
      name: game.name,
      team1Name: game.currentRound.teamA.name,
      team2Name: game.currentRound.teamB.name,
      team1Score: game.currentRound.teamA.score,
      team2Score: game.currentRound.teamB.score,
      status: game.status,
      isFree: false,
      createdAt: game.createdAt,
      updatedAt: game.updatedAt,
      // No images on the device: the rows show the fallback icons.
      categoryImages: [for (final _ in game.categoryIds) ''],
      playedCount: game.currentRound.cells.where((c) => c.isClosed).length,
      cellCount: game.currentRound.cells.length,
    ),
    onDevice: true,
    onServer: false,
  );

  final GameSummary summary;

  /// Saved on this device (opens without internet).
  final bool onDevice;
  final bool onServer;

  /// The online room this game is still played in, waiting for its owner.
  final Room? room;

  String get id => summary.id;

  bool get isFinished => summary.status == GameStatus.finished;

  @override
  List<Object?> get props => [summary, onDevice, onServer, room];
}

class MyGamesState extends Equatable {
  const MyGamesState({
    this.games = const GenericListState<MyGame>(),
    this.offline = false,
    this.open = const GenericDataState<Game>(),
    this.openingId,
  });

  /// Newest first.
  final GenericListState<MyGame> games;

  /// The server could not be reached: the list is the device's games only.
  final bool offline;

  /// Opening a game ("Continue" / view the result).
  final GenericDataState<Game> open;
  final String? openingId;

  MyGamesState copyWith({
    GenericListState<MyGame>? games,
    bool? offline,
    GenericDataState<Game>? open,
    String? openingId,
  }) => MyGamesState(
    games: games ?? this.games,
    offline: offline ?? this.offline,
    open: open ?? this.open,
    openingId: openingId ?? this.openingId,
  );

  @override
  List<Object?> get props => [games, offline, open, openingId];
}

/// "My games": the player's games from the server, merged with the ones saved
/// on this device, and "Continue" on any device.
class MyGamesCubit extends Cubit<MyGamesState> {
  MyGamesCubit({required this.onlineGamesRepo, required this.gamesRepo, this.roomRepo, this.syncPending})
    : super(const MyGamesState());

  final OnlineGamesRepo onlineGamesRepo;
  final GamesRepo gamesRepo;
  final RoomRepo? roomRepo;

  /// Sends games waiting to sync first, so the server list is up to date
  /// (`GameSaver.syncPending` in the app).
  final Future<int> Function()? syncPending;

  Future<void> load() async {
    emit(state.copyWith(games: state.games.asLoading()));
    await syncPending?.call();
    final server = await onlineGamesRepo.listMyGames();
    final device = await gamesRepo.listGames();
    final rooms = (await roomRepo?.getMyRooms())?.getOrElse(() => const <Room>[]) ?? const [];
    if (isClosed) return;
    final roomOf = {
      for (final r in rooms)
        if (r.isOwner && r.status == RoomStatus.playing && r.gameId != null) r.gameId!: r,
    };

    final local = device.getOrElse(() => const []);
    final localIds = {for (final g in local) g.id};

    server.fold(
      (failure) {
        // No internet: show what the device has.
        if (device.isLeft()) {
          emit(state.copyWith(games: state.games.asFailed(failure)));
          return;
        }
        emit(
          state.copyWith(games: GenericListState(data: [for (final g in local) MyGame.fromDevice(g)]), offline: true),
        );
      },
      (summaries) {
        final serverIds = {for (final s in summaries) s.id};
        final merged = [
          for (final s in summaries) MyGame(summary: s, onDevice: localIds.contains(s.id), room: roomOf[s.id]),
          // Offline games and online ones the server does not list yet.
          for (final g in local)
            if (!serverIds.contains(g.id)) MyGame.fromDevice(g),
        ]..sort((a, b) => _time(b).compareTo(_time(a)));
        emit(state.copyWith(games: GenericListState(data: merged), offline: false));
      },
    );
  }

  static DateTime _time(MyGame g) => g.summary.updatedAt ?? g.summary.createdAt ?? DateTime(2000);

  /// Opens [id]: the newer of the device copy and the server's (another
  /// device may have played on). The server's copy is saved on the device.
  /// `null` on failure, which is in [MyGamesState.open].
  Future<Game?> openGame(String id) async {
    emit(state.copyWith(openingId: id, open: const GenericDataState(loading: true)));
    final device = (await gamesRepo.loadGame(id)).getOrElse(() => null);
    final entry = state.games.data.where((g) => g.id == id).firstOrNull;
    final serverTime = entry?.summary.updatedAt;

    final deviceIsNewest =
        device != null &&
        (entry == null || !entry.onServer || serverTime == null || !device.updatedAt.isBefore(serverTime));
    if (deviceIsNewest) return _opened(device);

    final result = await onlineGamesRepo.getGame(id);
    if (isClosed) return null;
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      // No internet: the device copy is better than nothing.
      if (device != null) return _opened(device);
      emit(state.copyWith(open: GenericDataState(failure: failure)));
      return null;
    }
    final game = OnlineGameMapper.toGame(result.getOrElse(() => throw StateError('unreachable')));
    await gamesRepo.saveGame(game);
    return _opened(game);
  }

  /// «كمّلها أوفلاين»: closes [game]'s room. Its game is a normal one from
  /// then on. `false` on failure, which is in [MyGamesState.open].
  Future<bool> continueOffline(MyGame game) async {
    final room = game.room;
    final repo = roomRepo;
    if (room == null || repo == null) return false;
    emit(state.copyWith(openingId: game.id, open: const GenericDataState(loading: true)));
    final result = await repo.continueOffline(room.id);
    if (isClosed) return false;
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    emit(state.copyWith(open: GenericDataState(failure: failure)));
    return failure == null;
  }

  Game? _opened(Game game) {
    if (isClosed) return game;
    emit(state.copyWith(open: GenericDataState(data: game)));
    return game;
  }
}
