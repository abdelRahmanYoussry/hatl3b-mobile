import 'dart:math';

import '../../../core/config/game_config.dart';
import '../../content/models/category.dart';
import '../../content/models/content_bundle.dart';
import '../models/game_models.dart';
import 'game_engine_exception.dart';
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
    DateTime Function()? clock,
    Random? random,
  })  : _clock = clock ?? DateTime.now,
        _random = random ?? Random();

  final GameConfig config;
  final QuestionPicker questionPicker;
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
