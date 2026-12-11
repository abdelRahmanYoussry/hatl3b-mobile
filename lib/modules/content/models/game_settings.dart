import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';

/// Game numbers from the backend `public.app_settings` table (key/value rows).
///
/// Defaults match the backend seed; they are used only when a key is missing.
class GameSettings extends Equatable {
  const GameSettings({
    this.categoriesPerGame = 6,
    this.pointValues = const [200, 400, 600],
    this.questionsPerValue = 2,
    this.freeGamesPerAccount = 1,
    this.helpersPerTeam = 3,
    this.availableHelpers = const ['callFriend', 'ambush', 'twoAnswers', 'benchPlayer', 'bounceBack'],
    this.callFriendSeconds = 60,
    this.questionWarnSeconds = 60,
    this.scoreStep = 100,
    this.allowNegativeScore = true,
    this.startingTeam = 'team1',
    this.splitPlayersMin = 2,
    this.splitPlayersMax = 20,
  });

  /// Columns read from `public.app_settings`.
  static const String columns = 'key, value';

  /// Builds the settings from `[{key, value}, ...]` rows.
  factory GameSettings.fromRows(List<Map<String, dynamic>> rows) {
    final values = {for (final row in rows) validateString(row['key']): row['value']};
    const defaults = GameSettings();
    int intOf(String key, int def) => values.containsKey(key) ? validateInt(values[key], def) : def;
    List<T> listOf<T>(String key, List<T> def, T Function(dynamic) parse) {
      final raw = values[key];
      return raw is List ? List.unmodifiable(raw.map(parse)) : def;
    }

    return GameSettings(
      categoriesPerGame: intOf('categories_per_game', defaults.categoriesPerGame),
      pointValues: listOf('point_values', defaults.pointValues, (v) => validateInt(v)),
      questionsPerValue: intOf('questions_per_value', defaults.questionsPerValue),
      freeGamesPerAccount: intOf('free_games_per_account', defaults.freeGamesPerAccount),
      helpersPerTeam: intOf('helpers_per_team', defaults.helpersPerTeam),
      availableHelpers: listOf('available_helpers', defaults.availableHelpers, (v) => validateString(v)),
      callFriendSeconds: intOf('call_friend_seconds', defaults.callFriendSeconds),
      questionWarnSeconds: intOf('question_warn_seconds', defaults.questionWarnSeconds),
      scoreStep: intOf('score_step', defaults.scoreStep),
      allowNegativeScore: validateBool(values['allow_negative_score'], defaults.allowNegativeScore),
      startingTeam: validateString(values['starting_team'], defaults.startingTeam),
      splitPlayersMin: intOf('split_players_min', defaults.splitPlayersMin),
      splitPlayersMax: intOf('split_players_max', defaults.splitPlayersMax),
    );
  }

  final int categoriesPerGame;
  final List<int> pointValues;
  final int questionsPerValue;
  final int freeGamesPerAccount;
  final int helpersPerTeam;

  /// Helper ids (display names live in the ARB files).
  final List<String> availableHelpers;
  final int callFriendSeconds;

  /// Seconds after which the question timer turns red (`question_warn_seconds`).
  final int questionWarnSeconds;
  final int scoreStep;
  final bool allowNegativeScore;

  /// `team1` or `team2`.
  final String startingTeam;
  final int splitPlayersMin;
  final int splitPlayersMax;

  /// The engine's [GameConfig] with these server numbers. Helper ids the app
  /// does not know are skipped; settings the server does not have (e.g. the
  /// "split the teams" default) keep the [base] values.
  GameConfig toGameConfig([GameConfig? base]) {
    final defaults = base ?? GameConfig();
    final helpers = availableHelpers.map(HelperId.values.safeByName).whereType<HelperId>().toList();
    return GameConfig(
      categoriesPerGame: categoriesPerGame,
      categoriesPerTeam: categoriesPerGame ~/ 2,
      pointValues: pointValues,
      questionsPerValue: questionsPerValue,
      helpersPerTeam: helpersPerTeam,
      availableHelpers: helpers.isEmpty ? defaults.availableHelpers : helpers,
      callFriendSeconds: callFriendSeconds,
      questionWarnSeconds: questionWarnSeconds > 0 ? questionWarnSeconds : defaults.questionWarnSeconds,
      scoreStep: scoreStep,
      allowNegativeScore: allowNegativeScore,
      startingTeam: startingTeam == 'team2' ? TeamSide.b : TeamSide.a,
      splitPlayersMin: splitPlayersMin,
      splitPlayersMax: splitPlayersMax,
      defaultSplitPlayers: defaults.defaultSplitPlayers.clamp(splitPlayersMin, splitPlayersMax),
    );
  }

  @override
  List<Object?> get props => [
        categoriesPerGame,
        pointValues,
        questionsPerValue,
        freeGamesPerAccount,
        helpersPerTeam,
        availableHelpers,
        callFriendSeconds,
        questionWarnSeconds,
        scoreStep,
        allowNegativeScore,
        startingTeam,
        splitPlayersMin,
        splitPlayersMax,
      ];
}
