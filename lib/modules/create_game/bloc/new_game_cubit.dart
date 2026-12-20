import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/catalog_section.dart';
import '../../content/models/game_settings.dart';
import '../../content/repo/catalog_repo.dart';
import '../../game/engine/online_game_mapper.dart';
import '../../game/models/game_models.dart';
import '../../game/models/online_game_requests.dart';
import '../../games_store/models/game_balance.dart';
import '../../games_store/repo/games_repo.dart';
import '../../games_store/repo/online_games_repo.dart';
import 'new_game_state.dart';

export 'new_game_state.dart';

/// The new-game screens over Supabase: loads the catalog (sections, the game
/// numbers, games left per category, the balance), keeps the form, shows the
/// "try it" question, and starts the game on the server.
///
/// The started game is saved on the device too, so it plays offline; scores
/// go back to the server through `GameSaver`.
class NewGameCubit extends Cubit<NewGameState> {
  NewGameCubit({
    required this.catalogRepo,
    required this.onlineGamesRepo,
    required this.gamesRepo,
    this.baseConfig,
    Random? random,
  }) : _random = random ?? Random(),
       super(const NewGameState());

  final CatalogRepo catalogRepo;
  final OnlineGamesRepo onlineGamesRepo;
  final GamesRepo gamesRepo;

  /// App defaults for what the server does not set (the split default).
  final GameConfig? baseConfig;
  final Random _random;

  // ------------------------------------------------------------------ loading

  /// Loads everything the screen needs at once. [forceRefresh] skips the
  /// in-memory catalog cache (pull to refresh). [pick] starts with that
  /// category picked (a card tapped on the home) when it still has games left.
  /// [online]: for an online room.
  Future<void> load({bool forceRefresh = false, String? pick, bool? online}) async {
    emit(
      state.copyWith(
        online: online,
        sections: const GenericListState<CatalogSection>(loading: true),
        balance: state.balance.asLoading(),
      ),
    );
    final results = await Future.wait([
      catalogRepo.getSettings(forceRefresh: forceRefresh),
      catalogRepo.getSections(forceRefresh: forceRefresh),
      catalogRepo.getRemainingPlays(),
      onlineGamesRepo.getBalance(),
    ]);
    if (isClosed) return;

    final settings = results[0] as Either<Failure, GameSettings>;
    final sections = results[1] as Either<Failure, List<CatalogSection>>;
    final plays = results[2] as Either<Failure, Map<String, int>>;
    final balance = results[3] as Either<Failure, GameBalance>;

    // The balance is extra: the form works without it.
    final balanceState = balance.fold(
      (failure) => state.balance.asFailed(failure),
      (value) => state.balance.asSuccess(value),
    );

    final failure = [settings, sections, plays].map((r) => r.fold((f) => f, (_) => null)).whereType<Failure>();
    if (failure.isNotEmpty) {
      emit(state.copyWith(sections: state.sections.asFailed(failure.first), balance: balanceState));
      return;
    }

    final config = settings.getOrElse(() => throw StateError('unreachable')).toGameConfig(baseConfig);
    final playsLeft = plays.getOrElse(() => const {});
    final first = state.config == null;
    final loaded = state.copyWith(
      sections: GenericListState<CatalogSection>(data: sections.getOrElse(() => const [])),
      playsLeft: playsLeft,
    );
    bool canPick(String id) => switch (loaded.categoryById(id)) {
      final category? => loaded.canPick(category),
      null => !loaded.online && loaded.gamesLeft(id) > 0,
    };
    // Keep only picks that can still be played.
    final picked = state.selectedCategoryIds.where(canPick).toList();
    if (pick != null && !picked.contains(pick) && canPick(pick) && picked.length < config.categoriesPerGame) {
      picked.add(pick);
    }
    emit(
      state.copyWith(
        sections: GenericListState<CatalogSection>(data: sections.getOrElse(() => const [])),
        config: config,
        playsLeft: playsLeft,
        balance: balanceState,
        selectedCategoryIds: picked,
        teamAHelpers: first ? config.availableHelpers.take(config.helpersPerTeam).toList() : null,
        teamBHelpers: first ? config.availableHelpers.take(config.helpersPerTeam).toList() : null,
        splitPlayerCount: first ? config.defaultSplitPlayers : null,
        splitPlayerNames: first ? List.filled(config.defaultSplitPlayers, '') : null,
      ),
    );
  }

  /// The "try it" question of [categoryId] (free, no game used).
  Future<void> loadPreview(String categoryId) async {
    emit(state.copyWith(previewCategoryId: categoryId, preview: const GenericDataState(loading: true)));
    final result = await catalogRepo.getPreview(categoryId);
    if (isClosed || state.previewCategoryId != categoryId) return;
    emit(
      state.copyWith(
        preview: result.fold((f) => GenericDataState(failure: f), (q) => GenericDataState(data: q)),
      ),
    );
  }

  // --------------------------------------------------------------- categories

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  /// Adds or removes [categoryId]: only categories with games left, up to
  /// the number per game.
  void toggleCategory(String categoryId) {
    final config = state.config;
    if (config == null) return;
    final picked = List<String>.of(state.selectedCategoryIds);
    if (picked.remove(categoryId)) {
      emit(state.copyWith(selectedCategoryIds: picked));
      return;
    }
    final category = state.categoryById(categoryId);
    if (category == null || !state.canPick(category) || picked.length >= config.categoriesPerGame) return;
    emit(state.copyWith(selectedCategoryIds: picked..add(categoryId)));
  }

  /// Fills the empty places with random categories that have games left.
  void fillRandomCategories() {
    final config = state.config;
    if (config == null) return;
    final picked = List<String>.of(state.selectedCategoryIds);
    final needed = config.categoriesPerGame - picked.length;
    if (needed <= 0) return;
    final eligible = [
      for (final section in state.sections.data)
        for (final category in section.categories)
          if (!picked.contains(category.id) && state.canPick(category)) category.id,
    ]..shuffle(_random);
    emit(state.copyWith(selectedCategoryIds: picked..addAll(eligible.take(needed))));
  }

  // --------------------------------------------------------- names & helpers

  /// Fills empty team names with the screen's defaults; typed names stay.
  void seedDefaultTeamNames({required String teamA, required String teamB}) {
    emit(
      state.copyWith(
        teamAName: state.teamAName.isEmpty ? teamA : null,
        teamBName: state.teamBName.isEmpty ? teamB : null,
      ),
    );
  }

  void setGameName(String value) => emit(state.copyWith(gameName: value));

  /// The screen's default name («جيم الجمعة»); a typed name stays.
  void seedGameName(String name) {
    if (state.gameName.isEmpty) emit(state.copyWith(gameName: name));
  }

  void setTeamAName(String value) => emit(state.copyWith(teamAName: value));

  void setTeamBName(String value) => emit(state.copyWith(teamBName: value));

  /// Picks or drops [helper] for [team], up to the helpers per team.
  void toggleHelper(TeamSide team, HelperId helper) {
    final config = state.config;
    if (config == null || !config.availableHelpers.contains(helper)) return;
    final list = List<HelperId>.of(team == TeamSide.a ? state.teamAHelpers : state.teamBHelpers);
    if (!list.remove(helper)) {
      if (list.length >= config.helpersPerTeam) return;
      list.add(helper);
    }
    emit(team == TeamSide.a ? state.copyWith(teamAHelpers: list) : state.copyWith(teamBHelpers: list));
  }

  // ---------------------------------------------------------- split the teams

  void setSplitPlayerCount(int count) {
    final config = state.config;
    if (config == null) return;
    final clamped = count.clamp(config.splitPlayersMin, config.splitPlayersMax);
    if (clamped == state.splitPlayerCount) return;
    emit(
      state.copyWith(
        splitPlayerCount: clamped,
        splitPlayerNames: List.generate(
          clamped,
          (i) => i < state.splitPlayerNames.length ? state.splitPlayerNames[i] : '',
        ),
      ),
    );
  }

  void setSplitPlayerName(int index, String value) {
    if (index < 0 || index >= state.splitPlayerNames.length) return;
    emit(state.copyWith(splitPlayerNames: List.of(state.splitPlayerNames)..[index] = value));
  }

  /// Splits the typed names at random between the two teams.
  void splitTeams() {
    if (!state.canSplit) return;
    final names = state.splitPlayerNames.map((n) => n.trim()).toList()..shuffle(_random);
    final mid = (names.length / 2).ceil();
    emit(
      state.copyWith(
        teamAPlayers: names.sublist(0, mid).map((n) => Player(name: n)).toList(),
        teamBPlayers: names.sublist(mid).map((n) => Player(name: n)).toList(),
      ),
    );
  }

  // -------------------------------------------------------------------- start

  /// Starts the game on the server (uses the free game or one paid game),
  /// saves it on the device and returns it. `null` on failure, which is in
  /// [NewGameState.start] (`insufficient_balance` → open the shop).
  Future<Game?> startGame() async {
    if (!state.canStart) return null;
    emit(state.copyWith(start: const GenericDataState(loading: true)));

    final result = await onlineGamesRepo.startGame(
      StartGameRequest(
        categoryIds: state.selectedCategoryIds,
        name: state.gameName,
        team1Name: state.teamAName,
        team2Name: state.teamBName,
        team1Helpers: state.teamAHelpers.map((h) => h.name).toList(),
        team2Helpers: state.teamBHelpers.map((h) => h.name).toList(),
        state: OnlineGameMapper.initialState(teamAPlayers: state.teamAPlayers, teamBPlayers: state.teamBPlayers),
      ),
    );
    if (isClosed) return null;

    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      emit(state.copyWith(start: GenericDataState(failure: failure)));
      return null;
    }

    final game = OnlineGameMapper.toGame(result.getOrElse(() => throw StateError('unreachable')));
    // The server has the game already; a failed device save is not fatal
    // ("Continue" reloads it from the server).
    await gamesRepo.saveGame(game);
    if (isClosed) return game;
    emit(state.copyWith(start: GenericDataState(data: game)));
    refreshAccount();
    return game;
  }

  /// The balance and the games left again: after a game was used, or after
  /// the player signed in from the screen.
  Future<void> refreshAccount() async {
    final results = await Future.wait([catalogRepo.getRemainingPlays(), onlineGamesRepo.getBalance()]);
    if (isClosed) return;
    final plays = results[0] as Either<Failure, Map<String, int>>;
    final balance = results[1] as Either<Failure, GameBalance>;
    emit(
      state.copyWith(
        playsLeft: plays.getOrElse(() => state.playsLeft),
        balance: balance.fold((_) => null, (b) => state.balance.asSuccess(b)),
      ),
    );
  }
}
