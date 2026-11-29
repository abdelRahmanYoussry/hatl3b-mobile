import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../../content/repo/content_repo.dart';
import '../../game/engine/game_engine.dart';
import '../../game/models/game_models.dart';
import '../../games_store/games_left_calculator.dart';
import '../../games_store/repo/games_repo.dart';
import 'create_game_state.dart';

export 'create_game_state.dart';

/// Manages the full Create Game form: category selection, search, random fill,
/// team & game names, helper choices, timer picker, random team split, and
/// game creation + persistence.
class CreateGameCubit extends Cubit<CreateGameState> {
  CreateGameCubit({
    required this.contentRepo,
    required this.gamesRepo,
    required this.gameEngine,
    required this.config,
    this.gamesLeftCalculator = const GamesLeftCalculator(),
    Random? random,
    String Function()? idGenerator,
  })  : _random = random ?? Random(),
        _idGenerator = idGenerator ?? const Uuid().v4,
        super(
          CreateGameState(
            teamAHelpers: config.availableHelpers.take(config.helpersPerTeam).toList(),
            teamBHelpers: config.availableHelpers.take(config.helpersPerTeam).toList(),
            timerSeconds: config.defaultTimer,
            splitPlayerCount: config.defaultSplitPlayers,
            splitPlayerNames: List.filled(config.defaultSplitPlayers, ''),
          ),
        );

  final ContentRepo contentRepo;
  final GamesRepo gamesRepo;
  final GameEngine gameEngine;
  final GameConfig config;
  final GamesLeftCalculator gamesLeftCalculator;
  final Random _random;
  final String Function() _idGenerator;

  /// Loads content sections/categories and computes "games left" per category.
  Future<void> load() async {
    emit(state.copyWith(content: state.content.asLoading()));

    final contentResult = await contentRepo.loadContent();
    await contentResult.fold(
      (failure) async {
        emit(state.copyWith(content: state.content.asFailed(failure)));
      },
      (bundle) async {
        final historyResult = await gamesRepo.loadUsedQuestionHistory();
        final history = historyResult.getOrElse(() => const {});
        final gamesLeft = gamesLeftCalculator.gamesLeftByCategory(
          content: bundle,
          config: config,
          usedQuestionIds: history.keys.toSet(),
        );
        emit(
          state.copyWith(
            content: state.content.asSuccess(bundle),
            usedQuestionHistory: history,
            gamesLeftByCategory: gamesLeft,
          ),
        );
      },
    );
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  /// Toggles [categoryId] in the selection list (respecting gamesLeft > 0 and max limit).
  void toggleCategory(String categoryId) {
    final current = List<String>.of(state.selectedCategoryIds);
    if (current.contains(categoryId)) {
      current.remove(categoryId);
      emit(state.copyWith(selectedCategoryIds: current));
      return;
    }

    final gamesLeft = state.gamesLeftByCategory[categoryId] ?? 0;
    if (gamesLeft <= 0) return;
    if (current.length >= config.categoriesPerGame) return;

    current.add(categoryId);
    emit(state.copyWith(selectedCategoryIds: current));
  }

  void removeCategory(String categoryId) {
    if (!state.selectedCategoryIds.contains(categoryId)) return;
    final updated = List<String>.of(state.selectedCategoryIds)..remove(categoryId);
    emit(state.copyWith(selectedCategoryIds: updated));
  }

  /// Randomly fills remaining category slots up to `config.categoriesPerGame`
  /// from categories that still have `gamesLeft > 0`.
  void fillRandomCategories() {
    final bundle = state.content.data;
    if (bundle == null) return;

    final selected = List<String>.of(state.selectedCategoryIds);
    final needed = config.categoriesPerGame - selected.length;
    if (needed <= 0) return;

    final eligible = bundle.allCategories
        .where(
          (c) => !selected.contains(c.id) && (state.gamesLeftByCategory[c.id] ?? 0) > 0,
        )
        .map((c) => c.id)
        .toList()
      ..shuffle(_random);

    selected.addAll(eligible.take(needed));
    emit(state.copyWith(selectedCategoryIds: selected));
  }

  /// Seeds localized default team names when the page first opens,
  /// without overwriting any name the user has already typed.
  void seedDefaultTeamNames({required String teamA, required String teamB}) {
    final nextA = state.teamAName.isEmpty ? teamA : state.teamAName;
    final nextB = state.teamBName.isEmpty ? teamB : state.teamBName;
    if (nextA == state.teamAName && nextB == state.teamBName) return;
    emit(state.copyWith(teamAName: nextA, teamBName: nextB));
  }

  void setGameName(String value) => emit(state.copyWith(gameName: value));

  void setTeamAName(String value) => emit(state.copyWith(teamAName: value));

  void setTeamBName(String value) => emit(state.copyWith(teamBName: value));

  /// Toggles [helper] for [team] up to `config.helpersPerTeam`.
  void toggleHelper(TeamSide team, HelperId helper) {
    if (!config.availableHelpers.contains(helper)) return;
    final list = List<HelperId>.of(
      team == TeamSide.a ? state.teamAHelpers : state.teamBHelpers,
    );

    if (list.contains(helper)) {
      list.remove(helper);
    } else {
      if (list.length >= config.helpersPerTeam) return;
      list.add(helper);
    }

    emit(
      team == TeamSide.a
          ? state.copyWith(teamAHelpers: list)
          : state.copyWith(teamBHelpers: list),
    );
  }

  void setTimerSeconds(int? seconds) {
    if (!config.timerOptions.contains(seconds)) return;
    emit(
      state.copyWith(
        timerSeconds: seconds,
        clearTimerSeconds: seconds == null,
      ),
    );
  }

  void setSplitPlayerCount(int count) {
    final clamped = count.clamp(config.splitPlayersMin, config.splitPlayersMax);
    if (clamped == state.splitPlayerCount) return;

    final names = List<String>.generate(
      clamped,
      (i) => i < state.splitPlayerNames.length ? state.splitPlayerNames[i] : '',
    );
    emit(state.copyWith(splitPlayerCount: clamped, splitPlayerNames: names));
  }

  void setSplitPlayerName(int index, String value) {
    if (index < 0 || index >= state.splitPlayerNames.length) return;
    final updated = List<String>.of(state.splitPlayerNames);
    updated[index] = value;
    emit(state.copyWith(splitPlayerNames: updated));
  }

  /// Randomly assigns entered non-empty player names into Team A and Team B.
  void splitTeams() {
    final names = state.splitPlayerNames
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    if (names.length < config.splitPlayersMin) return;

    names.shuffle(_random);
    final mid = (names.length / 2).ceil();
    final teamA = names.sublist(0, mid).map((n) => Player(name: n)).toList();
    final teamB = names.sublist(mid).map((n) => Player(name: n)).toList();

    emit(state.copyWith(teamAPlayers: teamA, teamBPlayers: teamB));
  }

  /// Creates the [Game] via [GameEngine], persists it and records used questions.
  Future<Game?> createAndSaveGame() async {
    final bundle = state.content.data;
    if (bundle == null || !state.canStart(config)) return null;

    emit(state.copyWith(createStatus: state.createStatus.asLoading()));
    try {
      final result = gameEngine.create(
        id: _idGenerator(),
        name: state.gameName,
        categoryIds: state.selectedCategoryIds,
        content: bundle,
        teamAName: state.teamAName,
        teamBName: state.teamBName,
        teamAHelpers: state.teamAHelpers,
        teamBHelpers: state.teamBHelpers,
        teamAPlayers: state.teamAPlayers,
        teamBPlayers: state.teamBPlayers,
        timerSeconds: state.timerSeconds,
        usedQuestionHistory: state.usedQuestionHistory,
      );

      final saveRes = await gamesRepo.saveGame(result.game);
      if (saveRes.isLeft()) {
        final failure = saveRes.swap().getOrElse(() => const UnknownFailure());
        emit(state.copyWith(createStatus: state.createStatus.asFailed(failure)));
        return null;
      }

      await gamesRepo.recordUsedQuestions(result.pickedQuestionIds);
      emit(state.copyWith(createStatus: state.createStatus.asSuccess(result.game)));
      return result.game;
    } catch (e) {
      emit(state.copyWith(createStatus: state.createStatus.asFailed(UnknownFailure(e.toString()))));
      return null;
    }
  }
}
