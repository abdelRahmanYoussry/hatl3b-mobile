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

/// Result of creating a game: the new [game] plus the IDs of all questions
/// placed on the board so the persistence layer can record them.
class GameRoundCreationResult {
  GameRoundCreationResult({
    required this.game,
    required List<String> pickedQuestionIds,
  }) : pickedQuestionIds = List.unmodifiable(pickedQuestionIds);

  final Game game;
  final List<String> pickedQuestionIds;
}

/// Pure-Dart game rules engine (spec v0.3, sections 4 and 5). No Flutter imports.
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

  /// Creates a new offline [Game] from local content, picking unseen questions
  /// first and recycling least-recently-used questions if needed.
  ///
  /// Online games are created by the server (`start_game`) and turned into a
  /// [Game] with `OnlineGameMapper.toGame`.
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
    Map<String, DateTime> usedQuestionHistory = const {},
    String? replayOf,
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

    _validateHelpers(teamAHelpers, 'Team A');
    _validateHelpers(teamBHelpers, 'Team B');

    final cells = <BoardCell>[];
    for (final category in _resolveCategories(categoryIds, content)) {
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
    final game = Game(
      id: id,
      name: trimmedName,
      categoryIds: categoryIds,
      createdAt: now,
      updatedAt: now,
      replayOf: replayOf,
      currentRound: Round(
        roundNumber: 1,
        teamA: Team(side: TeamSide.a, name: trimmedTeamA, players: teamAPlayers, selectedHelpers: teamAHelpers),
        teamB: Team(side: TeamSide.b, name: trimmedTeamB, players: teamBPlayers, selectedHelpers: teamBHelpers),
        cells: cells,
        currentTurn: config.startingTeam,
      ),
    );

    return GameRoundCreationResult(
      game: game,
      pickedQuestionIds: cells.map((c) => c.questionId).toList(),
    );
  }

  /// "Play again" (spec v0.3, 3.7): a NEW game with the same categories, teams,
  /// players and helper picks, fresh questions, and scores from zero.
  /// Online, it is a paid game created by the server with `replay_of`.
  GameRoundCreationResult replay(
    Game game, {
    required String newId,
    required ContentBundle content,
    Map<String, DateTime> usedQuestionHistory = const {},
  }) {
    if (game.status != GameStatus.finished) {
      throw const GameEngineException('Only finished games can be replayed.');
    }
    final round = game.currentRound;
    return create(
      id: newId,
      name: game.name,
      categoryIds: game.categoryIds,
      content: content,
      teamAName: round.teamA.name,
      teamBName: round.teamB.name,
      teamAHelpers: round.teamA.selectedHelpers,
      teamBHelpers: round.teamB.selectedHelpers,
      teamAPlayers: round.teamA.players,
      teamBPlayers: round.teamB.players,
      usedQuestionHistory: usedQuestionHistory,
      replayOf: game.id,
    );
  }

  /// Opens an available board cell for the current turn team. An ambush the
  /// team armed on the board applies to this question.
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

    final ambushBy = round.pendingAmbush == round.currentTurn ? round.currentTurn : null;
    final active = ActiveQuestion(
      cellId: cell.id,
      categoryId: cell.categoryId,
      questionId: cell.questionId,
      points: cell.points,
      askingTeam: round.currentTurn,
      answeringTeam: round.currentTurn,
      ambushBy: ambushBy,
    );

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(activeQuestion: active, clearPendingAmbush: ambushBy != null),
    );
  }

  /// «الإجابة»: from here the open question must be judged.
  Game revealAnswer(Game game) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('No active question to reveal.');
    }
    if (active.answerRevealed) return game;
    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(activeQuestion: active.copyWith(answerRevealed: true)),
    );
  }

  /// «رجوع للوحة» (client decision, 2026-12-19): closes the open question
  /// without judging it. The cell stays available and the same team picks
  /// again. Helpers used on it, the ambush included, stay used. Not allowed
  /// once the answer was revealed.
  Game returnToBoard(Game game) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('No active question to leave.');
    }
    if (active.answerRevealed) {
      throw const GameEngineException('Cannot go back to the board after the answer was revealed.');
    }
    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(clearActiveQuestion: true),
    );
  }

  /// Uses a helper for [actingTeam] (spec v0.3, section 5).
  ///
  /// Rules enforced:
  /// - Only while the game is in progress, and only by the team whose turn it is;
  ///   `benchPlayer` only by the other team, on the open question.
  /// - Each helper once per game, and only one the team picked.
  /// - `ambush` is armed on the board, before a cell is chosen; every other
  ///   helper is used on an open question.
  Game activateHelper(
    Game game, {
    required TeamSide actingTeam,
    required HelperId helperId,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (actingTeam != helperId.userOn(round.currentTurn)) {
      throw GameEngineException('Helper "$helperId" is not for team ${actingTeam.name} on this turn.');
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

    final updatedTeam = team.copyWith(usedHelpers: {...team.usedHelpers, helperId});
    final withTeam = round.copyWith(
      teamA: actingTeam == TeamSide.a ? updatedTeam : round.teamA,
      teamB: actingTeam == TeamSide.b ? updatedTeam : round.teamB,
    );

    final Round updatedRound;
    if (helperId.isUsedOnBoard) {
      if (active != null) {
        throw const GameEngineException('Ambush is armed on the board, before choosing a cell.');
      }
      // Counts as used whether or not the team then answers correctly.
      updatedRound = withTeam.copyWith(pendingAmbush: actingTeam);
    } else {
      if (active == null) {
        throw const GameEngineException('This helper can only be used on the question screen.');
      }
      updatedRound = withTeam.copyWith(
        activeQuestion: helperRegistry.strategyFor(helperId).apply(
              activeQuestion: active,
              round: round,
              config: config,
              input: input,
            ),
      );
    }

    return game.copyWith(updatedAt: _clock().toUtc(), currentRound: updatedRound);
  }

  /// Applies the host's verdict ("who gets the points?"), updates scores,
  /// closes the cell, alternates the turn, and finishes the game when all
  /// cells are closed (spec v0.3, section 4).
  ///
  /// - [AwardToTeam]: that team gets the points.
  /// - [NoWinner]: nobody does.
  /// - `bounceBack`: only the bounced-to team can be awarded; [NoWinner] makes
  ///   it lose the points.
  /// - `ambush`: if the ambushing team gets the points, the other team loses
  ///   the same points.
  Game resolveActiveQuestion(Game game, AnswerResolution resolution) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final active = round.activeQuestion;
    if (active == null) {
      throw const GameEngineException('No active question to resolve.');
    }

    final deltas = {TeamSide.a: 0, TeamSide.b: 0};
    TeamSide? awardedTo;

    if (active.isBouncedBack) {
      final judgedTeam = active.answeringTeam;
      switch (resolution) {
        case AwardToTeam(:final team):
          if (team != judgedTeam) {
            throw const GameEngineException(
              'When bounceBack is active, only the bounced-to team can be awarded points.',
            );
          }
          awardedTo = judgedTeam;
          deltas[judgedTeam] = active.points;
        case NoWinner():
          deltas[judgedTeam] = -active.points;
      }
    } else {
      switch (resolution) {
        case AwardToTeam(:final team):
          awardedTo = team;
          deltas[team] = active.points;
        case NoWinner():
          awardedTo = null;
      }
    }

    final ambushBy = active.ambushBy;
    if (ambushBy != null && awardedTo == ambushBy) {
      deltas[ambushBy.other] = deltas[ambushBy.other]! - active.points;
    }

    final updatedTeamA = _applyScoreDelta(round.teamA, deltas[TeamSide.a]!);
    final updatedTeamB = _applyScoreDelta(round.teamB, deltas[TeamSide.b]!);

    final updatedCells = round.cells.map((cell) {
      if (cell.id != active.cellId) return cell;
      return cell.copyWith(isClosed: true, awardedTo: awardedTo, clearAwardedTo: awardedTo == null);
    }).toList();

    final allClosed = updatedCells.isNotEmpty && updatedCells.every((c) => c.isClosed);
    final winner = allClosed ? _computeWinner(updatedTeamA, updatedTeamB) : null;

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(
        teamA: updatedTeamA,
        teamB: updatedTeamB,
        cells: updatedCells,
        currentTurn: round.currentTurn.other,
        clearActiveQuestion: true,
        status: allClosed ? GameStatus.finished : GameStatus.inProgress,
        winner: winner,
        clearWinner: winner == null,
      ),
    );
  }

  /// Manually adjusts [team]'s score by `steps * config.scoreStep` (+ / − buttons).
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
    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(
        teamA: team == TeamSide.a ? _applyScoreDelta(round.teamA, delta) : round.teamA,
        teamB: team == TeamSide.b ? _applyScoreDelta(round.teamB, delta) : round.teamB,
      ),
    );
  }

  /// Ends an in-progress game (the "End" button) and computes the winner
  /// (`null` = draw).
  Game finishGame(Game game) {
    _ensureInProgress(game);
    final round = game.currentRound;
    final winner = _computeWinner(round.teamA, round.teamB);

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(
        status: GameStatus.finished,
        clearActiveQuestion: true,
        clearPendingAmbush: true,
        winner: winner,
        clearWinner: winner == null,
      ),
    );
  }

  /// Updates the question timer: [elapsedSeconds] counts up from 00:00 and
  /// never closes the question. Also the `callFriend` countdown (tick / close).
  Game updateActiveQuestionTimer(
    Game game, {
    int? elapsedSeconds,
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

    return game.copyWith(
      updatedAt: _clock().toUtc(),
      currentRound: round.copyWith(
        activeQuestion: active.copyWith(
          elapsedSeconds: elapsedSeconds == null ? null : max(0, elapsedSeconds),
          isTimerPaused: isTimerPaused,
          callFriendRemainingSeconds:
              callFriendRemainingSeconds == null ? null : max(0, callFriendRemainingSeconds),
          clearCallFriend: clearCallFriend,
        ),
      ),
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
    return team.copyWith(score: (!config.allowNegativeScore && next < 0) ? 0 : next);
  }

  TeamSide? _computeWinner(Team teamA, Team teamB) {
    if (teamA.score > teamB.score) return TeamSide.a;
    if (teamB.score > teamA.score) return TeamSide.b;
    return null;
  }

  void _validateHelpers(List<HelperId> helpers, String label) {
    if (helpers.length != config.helpersPerTeam || helpers.toSet().length != config.helpersPerTeam) {
      throw GameEngineException('$label must pick exactly ${config.helpersPerTeam} unique helpers.');
    }
    for (final helper in helpers) {
      if (!config.availableHelpers.contains(helper)) {
        throw GameEngineException('Helper "$helper" is not enabled in GameConfig.');
      }
    }
  }

  List<Category> _resolveCategories(List<String> categoryIds, ContentBundle content) {
    return [
      for (final catId in categoryIds)
        content.categoryById(catId) ?? (throw GameEngineException('Unknown category id: "$catId".')),
    ];
  }
}
