import 'package:equatable/equatable.dart';

/// Identifiers for the available in-game helpers (spec v0.3, section 5).
///
/// The names match the backend helper ids exactly (`available_helpers`).
/// Display names and descriptions live in the ARB localization files.
enum HelperId {
  callFriend,
  ambush,
  twoAnswers,
  benchPlayer,
  bounceBack;

  /// `ambush` is armed on the board before a cell is chosen; the others are
  /// used on the question screen.
  bool get isUsedOnBoard => this == HelperId.ambush;

  /// The team that may use it while it is [turn]'s turn: `benchPlayer` goes on
  /// the other team's question, every other helper on the team's own.
  TeamSide userOn(TeamSide turn) => this == HelperId.benchPlayer ? turn.other : turn;
}

/// Identifies one of the two competing teams.
enum TeamSide {
  a,
  b;

  /// Returns the opposing team.
  TeamSide get other => this == TeamSide.a ? TeamSide.b : TeamSide.a;
}

/// Single immutable source of truth for all configurable game rules.
///
/// Pure Dart (no Flutter imports) so both the game engine and UI layers can
/// depend on it without hard-coding magic numbers anywhere else.
class GameConfig extends Equatable {
  GameConfig({
    this.categoriesPerGame = 6,
    this.categoriesPerTeam = 3,
    this.pointValues = const [200, 400, 600],
    this.questionsPerValue = 2,
    this.helpersPerTeam = 3,
    this.availableHelpers = HelperId.values,
    this.callFriendSeconds = 60,
    this.questionWarnSeconds = 60,
    this.scoreStep = 100,
    this.allowNegativeScore = true,
    this.startingTeam = TeamSide.a,
    this.splitPlayersMin = 2,
    this.splitPlayersMax = 20,
    this.defaultSplitPlayers = 4,
  }) : assert(
          helpersPerTeam <= availableHelpers.length,
          'helpersPerTeam ($helpersPerTeam) cannot exceed availableHelpers (${availableHelpers.length})',
        ),
        assert(
          categoriesPerGame == categoriesPerTeam * 2,
          'categoriesPerGame ($categoriesPerGame) must equal categoriesPerTeam * 2 (${categoriesPerTeam * 2})',
        ),
        assert(
          pointValues.isNotEmpty && _isStrictlyAscending(pointValues),
          'pointValues must be non-empty and strictly ascending',
        ),
        assert(
          questionWarnSeconds > 0,
          'questionWarnSeconds ($questionWarnSeconds) must be positive',
        ),
        assert(
          splitPlayersMin <= splitPlayersMax,
          'splitPlayersMin ($splitPlayersMin) must be <= splitPlayersMax ($splitPlayersMax)',
        ),
        assert(
          defaultSplitPlayers >= splitPlayersMin && defaultSplitPlayers <= splitPlayersMax,
          'defaultSplitPlayers ($defaultSplitPlayers) must be between $splitPlayersMin and $splitPlayersMax',
        );

  static bool _isStrictlyAscending(List<int> values) {
    for (var i = 1; i < values.length; i++) {
      if (values[i] <= values[i - 1]) return false;
    }
    return true;
  }

  /// Total number of categories selected for one game.
  final int categoriesPerGame;

  /// Number of categories presented per team in the picker copy.
  final int categoriesPerTeam;

  /// Distinct point tiers inside every category.
  final List<int> pointValues;

  /// Number of questions per point value inside each category.
  final int questionsPerValue;

  /// Number of helpers each team selects at game creation.
  final int helpersPerTeam;

  /// Full catalog of helpers available to pick from.
  final List<HelperId> availableHelpers;

  /// Countdown duration in seconds for the `callFriend` helper panel.
  /// (The question timer itself counts up from 00:00 and never closes a question.)
  final int callFriendSeconds;

  /// The question timer turns red once it reaches this many seconds
  /// (client decision 2026-12-11). It still never closes the question.
  final int questionWarnSeconds;

  /// Whether a question timer showing [elapsedSeconds] should be shown in red.
  bool isQuestionOverTime(int elapsedSeconds) => elapsedSeconds >= questionWarnSeconds;

  /// Step used by manual −/+ score adjustments on team cards.
  final int scoreStep;

  /// Whether team scores may drop below zero.
  final bool allowNegativeScore;

  /// Which team takes the first turn of a new round.
  final TeamSide startingTeam;

  /// Minimum player count in the "Split the teams for me" tool.
  final int splitPlayersMin;

  /// Maximum player count in the "Split the teams for me" tool.
  final int splitPlayersMax;

  /// Default player count shown when opening the "Split the teams for me" tool.
  final int defaultSplitPlayers;

  /// Number of cells per category (`pointValues.length * questionsPerValue`).
  int get cellsPerCategory => pointValues.length * questionsPerValue;

  /// Total number of questions on the board.
  int get totalQuestionsPerGame => categoriesPerGame * cellsPerCategory;

  @override
  List<Object?> get props => [
        categoriesPerGame,
        categoriesPerTeam,
        pointValues,
        questionsPerValue,
        helpersPerTeam,
        availableHelpers,
        callFriendSeconds,
        questionWarnSeconds,
        scoreStep,
        allowNegativeScore,
        startingTeam,
        splitPlayersMin,
        splitPlayersMax,
        defaultSplitPlayers,
      ];
}
