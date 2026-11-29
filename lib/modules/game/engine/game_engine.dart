import 'dart:math';

import '../../../core/config/game_config.dart';
import '../../content/models/category.dart';
import '../../content/models/content_bundle.dart';
import '../models/game_models.dart';
import 'answer_resolution.dart';
import 'game_engine_exception.dart';
import 'helpers/helper_registry.dart';
import 'helpers/helper_strategy.dart';
import 'question_picker.dart';

/// Result of creating or replaying a game: the new [game] plus the IDs of all
/// questions placed on the board so the persistence layer can record them.
class GameRoundCreationResult {
  GameRoundCreationResult({
    required this.game,
    required List<String> pickedQuestionIds,
  }) : pickedQuestionIds = List.unmodifiable(pickedQuestionIds);

  final Game game;
  final List<String> pickedQuestionIds;
}

/// Pure-Dart game rules engine. No Flutter imports.
///
/// Every method returns a new immutable [Game] instance without mutating inputs.
class GameEngine {
  GameEngine({
    required this.config,
    this.questionPicker = const QuestionPicker(),
    HelperRegistry? helperRegistry,
    DateTime Function()? clock,
    Random? random,
  })  : helperRegistry = helperRegistry ?? HelperRegistry.defaults(),
        _clock = clock ?? DateTime.now,
        _random = random ?? Random();

  final GameConfig config;
  final QuestionPicker questionPicker;
  final HelperRegistry helperRegistry;
  final DateTime Function() _clock;
  final Random _random;

  /// Creates a new [Game] with its first [Round], picking unseen questions first
  /// and recycling least-recently-used questions if needed.
  GameRoundCreationResult create({
    required String id,
    required String name,
    required List<String> categoryIds,
    required ContentBundle content,
    required String teamAName,
    required String teamBName,
    required List<HelperId> teamAHelpers,
    required List<HelperId> teamBHelpers,
    List<Player> teamAPlayers = const [],
    List<Player> teamBPlayers = const [],
    int? timerSeconds,
    bool useDefaultTimer = false,
    ScoringMode? scoringMode,
    Map<String, DateTime> usedQuestionHistory = const {},
  }) {
    final trimmedName = name.trim();
    final trimmedTeamA = teamAName.trim();
    final trimmedTeamB = teamBName.trim();

    if (trimmedName.isEmpty) {
      throw const GameEngineException('Game name must not be empty.');
    }
    if (trimmedTeamA.isEmpty || trimmedTeamB.isEmpty) {
      throw const GameEngineException('Team names must not be empty.');
    }
    if (categoryIds.length != config.categoriesPerGame ||
        categoryIds.toSet().length != config.categoriesPerGame) {
      throw GameEngineException(
        'Exactly ${config.categoriesPerGame} unique categories are required.',
      );
    }

    final resolvedTimer = useDefaultTimer ? config.defaultTimer : timerSeconds;
    if (!config.timerOptions.contains(resolvedTimer)) {
      throw GameEngineException('Unsupported timer option: $resolvedTimer.');
    }

    _validateHelpers(teamAHelpers, 'Team A');
    _validateHelpers(teamBHelpers, 'Team B');

    final categories = _resolveCategories(categoryIds, content);
    final cells = <BoardCell>[];
    for (final category in categories) {
      cells.addAll(
        questionPicker.pickCellsForCategory(
          category: category,
          config: config,
          usedHistory: usedQuestionHistory,
          random: _random,
        ),
      );
    }

    final now = _clock().toUtc();
    final round = Round(
      roundNumber: 1,
      teamA: Team(
        side: TeamSide.a,
        name: trimmedTeamA,
        players: teamAPlayers,
        selectedHelpers: teamAHelpers,
      ),
      teamB: Team(
        side: TeamSide.b,
        name: trimmedTeamB,
        players: teamBPlayers,
        selectedHelpers: teamBHelpers,
      ),
      cells: cells,
      currentTurn: config.startingTeam,
    );

    final game = Game(
      id: id,
      name: trimmedName,
      categoryIds: categoryIds,
      timerSeconds: resolvedTimer,
      scoringMode: scoringMode ?? config.scoringMode,
      timesPlayed: 1,
      createdAt: now,
      updatedAt: now,
      currentRound: round,
    );

    return GameRoundCreationResult(
      game: game,
      pickedQuestionIds: cells.map((c) => c.questionId).toList(),
    );
  }

  /// Opens an available board cell for the current turn team.
  Game selectCell(Game game, String cellId) {
    _ensureInProgress(game);
    final round = game.currentRound;
    if (round.activeQuestion != null) {
      throw const GameEngineException('Cannot select a cell while another question is active.');
    }

    final cell = round.cellById(cellId);
    if (cell == null) {
      throw GameEngineException('Board cell "$cellId" not found.');
    }
    if (cell.isClosed) {
      throw GameEngineException('Board cell "$cellId" is already closed.');
    }

    final active = ActiveQuestion(
      cellId: cell.id,
      categoryId: cell.categoryId,
      questionId: cell.questionId,
      points: cell.points,
      askingTeam: round.currentTurn,
      answeringTeam: round.currentTurn,
      remainingSeconds: game.timerSeconds,
    );

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(activeQuestion: active),
    );
  }

  /// Activates a helper for [actingTeam] on the currently open question.
  ///
  /// Rules enforced:
  /// - Only while the game is in progress and a question is active.
  /// - Only by the team whose turn it is.
  /// - Helper must be enabled in [config], selected by the team, and unused.
  Game activateHelper(
    Game game, {
    required TeamSide actingTeam,
    required HelperId helperId,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('Helpers can only be used on the question screen.');
    }
    if (actingTeam != round.currentTurn) {
      throw const GameEngineException('Only the team whose turn it is can use a helper.');
    }
    if (!config.availableHelpers.contains(helperId)) {
      throw GameEngineException('Helper "$helperId" is not enabled in GameConfig.');
    }

    final team = round.team(actingTeam);
    if (!team.selectedHelpers.contains(helperId)) {
      throw GameEngineException('Team ${actingTeam.name} did not select helper "$helperId".');
    }
    if (team.usedHelpers.contains(helperId)) {
      throw GameEngineException('Helper "$helperId" was already used by team ${actingTeam.name}.');
    }

    final strategy = helperRegistry.strategyFor(helperId);
    final updatedActive = strategy.apply(
      activeQuestion: active,
      round: round,
      config: config,
      input: input,
    );

    final updatedTeam = team.copyWith(usedHelpers: {...team.usedHelpers, helperId});
    final updatedRound = round.copyWith(
      teamA: actingTeam == TeamSide.a ? updatedTeam : round.teamA,
      teamB: actingTeam == TeamSide.b ? updatedTeam : round.teamB,
      activeQuestion: updatedActive,
    );

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: updatedRound,
    );
  }

  /// Resolves the currently active question, updates scores, closes the cell,
  /// alternates the turn, and auto-finishes the round if all cells are closed.
  Game resolveActiveQuestion(Game game, AnswerResolution resolution) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('No active question to resolve.');
    }

    var deltaA = 0;
    var deltaB = 0;
    TeamSide? awardedTo;

    if (active.isBouncedBack) {
      // On bounceBack, the opposing team (`active.answeringTeam`) answers in BOTH modes:
      // correct -> they gain points; wrong / nobody -> they lose points.
      final judgedTeam = active.answeringTeam;
      final bool judgedCorrect;
      switch (resolution) {
        case CorrectAnswer():
          judgedCorrect = true;
        case WrongAnswer() || NoWinner():
          judgedCorrect = false;
        case AwardToTeam(:final team):
          if (team != judgedTeam) {
            throw const GameEngineException(
              'When bounceBack is active, only the bounced-to team can be awarded points.',
            );
          }
          judgedCorrect = true;
      }

      final signedPoints = judgedCorrect ? active.points : -active.points;
      awardedTo = judgedCorrect ? judgedTeam : null;
      if (judgedTeam == TeamSide.a) {
        deltaA = signedPoints;
      } else {
        deltaB = signedPoints;
      }
    } else {
      switch (game.scoringMode) {
        case ScoringMode.currentTeamOnly:
          switch (resolution) {
            case CorrectAnswer():
              awardedTo = active.answeringTeam;
              if (active.answeringTeam == TeamSide.a) {
                deltaA = active.points;
              } else {
                deltaB = active.points;
              }
            case WrongAnswer():
              awardedTo = null;
            case AwardToTeam() || NoWinner():
              throw const GameEngineException(
                'ScoringMode.currentTeamOnly requires CorrectAnswer or WrongAnswer.',
              );
          }
        case ScoringMode.anyTeam:
          switch (resolution) {
            case AwardToTeam(:final team):
              awardedTo = team;
              if (team == TeamSide.a) {
                deltaA = active.points;
              } else {
                deltaB = active.points;
              }
            case NoWinner():
              awardedTo = null;
            case CorrectAnswer() || WrongAnswer():
              throw const GameEngineException(
                'ScoringMode.anyTeam requires AwardToTeam or NoWinner.',
              );
          }
      }
    }

    final updatedTeamA = _applyScoreDelta(round.teamA, deltaA);
    final updatedTeamB = _applyScoreDelta(round.teamB, deltaB);

    final updatedCells = round.cells.map((cell) {
      if (cell.id != active.cellId) return cell;
      return cell.copyWith(
        isClosed: true,
        awardedTo: awardedTo,
        clearAwardedTo: awardedTo == null,
      );
    }).toList();

    final allClosed = updatedCells.isNotEmpty && updatedCells.every((c) => c.isClosed);
    final nextStatus = allClosed ? GameStatus.finished : GameStatus.inProgress;
    final winner = allClosed ? _computeWinner(updatedTeamA, updatedTeamB) : null;

    final updatedRound = round.copyWith(
      teamA: updatedTeamA,
      teamB: updatedTeamB,
      cells: updatedCells,
      currentTurn: round.currentTurn.other,
      clearActiveQuestion: true,
      status: nextStatus,
      winner: winner,
      clearWinner: winner == null,
    );

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: updatedRound,
    );
  }

  /// Manually adjusts [team]'s score by `steps * config.scoreStep` (e.g. +1 or -1).
  ///
  /// Negative scores are allowed when `config.allowNegativeScore` is true;
  /// otherwise the score is clamped at 0.
  Game adjustScore(
    Game game, {
    required TeamSide team,
    required int steps,
  }) {
    _ensureInProgress(game);
    if (steps == 0) return game;

    final round = game.currentRound;
    final delta = steps * config.scoreStep;
    final updatedTeamA = team == TeamSide.a ? _applyScoreDelta(round.teamA, delta) : round.teamA;
    final updatedTeamB = team == TeamSide.b ? _applyScoreDelta(round.teamB, delta) : round.teamB;

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(teamA: updatedTeamA, teamB: updatedTeamB),
    );
  }

  /// Manually ends an in-progress game and computes the winner (or `null` for a draw).
  Game finishGame(Game game) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final winner = _computeWinner(round.teamA, round.teamB);

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(
        status: GameStatus.finished,
        clearActiveQuestion: true,
        winner: winner,
        clearWinner: winner == null,
      ),
    );
  }

  /// Updates timer fields on the active question (countdown tick, pause/resume,
  /// or `callFriend` countdown tick/close).
  Game updateActiveQuestionTimer(
    Game game, {
    int? remainingSeconds,
    bool? isTimerPaused,
    int? callFriendRemainingSeconds,
    bool clearCallFriend = false,
  }) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('No active question to update timer for.');
    }

    final clampedMain = remainingSeconds == null
        ? null
        : (remainingSeconds < 0 ? 0 : remainingSeconds);
    final clampedCallFriend = callFriendRemainingSeconds == null
        ? null
        : (callFriendRemainingSeconds < 0 ? 0 : callFriendRemainingSeconds);

    final updatedActive = active.copyWith(
      remainingSeconds: clampedMain,
      isTimerPaused: isTimerPaused,
      callFriendRemainingSeconds: clampedCallFriend,
      clearCallFriend: clearCallFriend,
    );

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(activeQuestion: updatedActive),
    );
  }

  /// Starts a new round for an existing game with the same categories, teams,
  /// players, helper choices, and timer, while picking fresh unseen questions
  /// (recycling least-recently-used when needed), resetting scores and used
  /// helpers, and incrementing `timesPlayed`.
  GameRoundCreationResult replay(
    Game game, {
    required ContentBundle content,
    Map<String, DateTime> usedQuestionHistory = const {},
  }) {
    if (game.status != GameStatus.finished) {
      throw const GameEngineException('Only finished games can be replayed.');
    }
    final categories = _resolveCategories(game.categoryIds, content);
    final cells = <BoardCell>[];
    for (final category in categories) {
      cells.addAll(
        questionPicker.pickCellsForCategory(
          category: category,
          config: config,
          usedHistory: usedQuestionHistory,
          random: _random,
        ),
      );
    }

    final prevRound = game.currentRound;
    final nextRound = Round(
      roundNumber: prevRound.roundNumber + 1,
      teamA: prevRound.teamA.copyWith(score: 0, usedHelpers: const {}),
      teamB: prevRound.teamB.copyWith(score: 0, usedHelpers: const {}),
      cells: cells,
      currentTurn: config.startingTeam,
      status: GameStatus.inProgress,
    );

    final updatedGame = game.copyWith(
      timesPlayed: game.timesPlayed + 1,
      updatedAt: _clock().toUtc(),
      currentRound: nextRound,
    );

    return GameRoundCreationResult(
      game: updatedGame,
      pickedQuestionIds: cells.map((c) => c.questionId).toList(),
    );
  }

  void _ensureInProgress(Game game) {
    if (game.status != GameStatus.inProgress) {
      throw const GameEngineException('Game is already finished.');
    }
  }

  Team _applyScoreDelta(Team team, int delta) {
    if (delta == 0) return team;
    final next = team.score + delta;
    final clamped = (!config.allowNegativeScore && next < 0) ? 0 : next;
    return team.copyWith(score: clamped);
  }

  TeamSide? _computeWinner(Team teamA, Team teamB) {
    if (teamA.score > teamB.score) return TeamSide.a;
    if (teamB.score > teamA.score) return TeamSide.b;
    return null;
  }

  void _validateHelpers(List<HelperId> helpers, String label) {
    if (helpers.length != config.helpersPerTeam ||
        helpers.toSet().length != config.helpersPerTeam) {
      throw GameEngineException(
        '$label must pick exactly ${config.helpersPerTeam} unique helpers.',
      );
    }
    for (final helper in helpers) {
      if (!config.availableHelpers.contains(helper)) {
        throw GameEngineException('Helper "$helper" is not enabled in GameConfig.');
      }
    }
  }

  List<Category> _resolveCategories(List<String> categoryIds, ContentBundle content) {
    final result = <Category>[];
    for (final catId in categoryIds) {
      final category = content.categoryById(catId);
      if (category == null) {
        throw GameEngineException('Unknown category id: "$catId".');
      }
      result.add(category);
    }
    return result;
  }
}
