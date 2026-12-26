import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';

/// State of the currently open question, persisted so a game can resume mid-question.
class ActiveQuestion extends Equatable {
  ActiveQuestion({
    required this.cellId,
    required this.categoryId,
    required this.questionId,
    required this.points,
    required this.askingTeam,
    required this.answeringTeam,
    this.elapsedSeconds = 0,
    this.isTimerPaused = false,
    List<HelperId> activeHelpers = const [],
    this.callFriendRemainingSeconds,
    this.benchedTeam,
    this.benchedPlayerName,
    this.isBouncedBack = false,
    this.ambushBy,
    this.answerRevealed = false,
  }) : activeHelpers = List.unmodifiable(activeHelpers);

  factory ActiveQuestion.fromJson(Map<String, dynamic> json) {
    final askingTeam = TeamSide.values.safeByName(validateString(json['askingTeam'])) ?? TeamSide.a;
    final answeringTeam =
        TeamSide.values.safeByName(validateString(json['answeringTeam'])) ?? askingTeam;
    final helpersRaw = json['activeHelpers'] is List ? json['activeHelpers'] as List : const [];
    return ActiveQuestion(
      cellId: validateString(json['cellId']),
      categoryId: validateString(json['categoryId']),
      questionId: validateString(json['questionId']),
      points: validateInt(json['points']),
      askingTeam: askingTeam,
      answeringTeam: answeringTeam,
      elapsedSeconds: validateInt(json['elapsedSeconds']),
      isTimerPaused: validateBool(json['isTimerPaused']),
      activeHelpers: helpersRaw
          .map((e) => HelperId.values.safeByName(e?.toString()))
          .whereType<HelperId>()
          .toList(),
      callFriendRemainingSeconds: json['callFriendRemainingSeconds'] == null
          ? null
          : validateInt(json['callFriendRemainingSeconds']),
      benchedTeam: TeamSide.values.safeByName(validString(json['benchedTeam']) ? json['benchedTeam'].toString() : null),
      benchedPlayerName: validString(json['benchedPlayerName'])
          ? json['benchedPlayerName'].toString()
          : null,
      isBouncedBack: validateBool(json['isBouncedBack']),
      ambushBy: TeamSide.values.safeByName(validString(json['ambushBy']) ? json['ambushBy'].toString() : null),
      answerRevealed: validateBool(json['answerRevealed']),
    );
  }

  final String cellId;
  final String categoryId;
  final String questionId;
  final int points;

  /// Team whose turn it was when the question was opened.
  final TeamSide askingTeam;

  /// Team currently being judged on the answer screen (flips on `bounceBack`).
  final TeamSide answeringTeam;

  /// Seconds on the question timer, counting up from 00:00 (spec v0.3, 3.4).
  /// It never closes the question; the host decides.
  final int elapsedSeconds;

  /// Whether the question timer is paused (e.g. during `callFriend`).
  final bool isTimerPaused;

  /// Helpers activated during this question.
  final List<HelperId> activeHelpers;

  /// Remaining seconds on the `callFriend` timer (`null` when panel is not open).
  final int? callFriendRemainingSeconds;

  /// The team `benchPlayer` took a player from. `null` in a game saved before
  /// 2026-12-26, when it was the team not asking.
  final TeamSide? benchedTeam;

  /// The team that used `benchPlayer` on this question.
  TeamSide get benchedBy => benchedTeam?.other ?? askingTeam;

  /// Selected opposing player name for `benchPlayer` (`null` if none / generic banner).
  final String? benchedPlayerName;

  /// True when `bounceBack` has transferred this question to the other team.
  final bool isBouncedBack;

  /// Team that armed `ambush` for this question: if it gets the points, the
  /// other team loses the same points.
  final TeamSide? ambushBy;

  /// «الإجابة» was pressed at least once: the question can no longer go back
  /// to the board unanswered.
  final bool answerRevealed;

  bool get isCallFriendActive => callFriendRemainingSeconds != null;

  ActiveQuestion copyWith({
    TeamSide? answeringTeam,
    int? elapsedSeconds,
    bool? isTimerPaused,
    List<HelperId>? activeHelpers,
    int? callFriendRemainingSeconds,
    bool clearCallFriend = false,
    TeamSide? benchedTeam,
    String? benchedPlayerName,
    bool clearBenchedPlayerName = false,
    bool? isBouncedBack,
    bool? answerRevealed,
  }) {
    return ActiveQuestion(
      cellId: cellId,
      categoryId: categoryId,
      questionId: questionId,
      points: points,
      askingTeam: askingTeam,
      answeringTeam: answeringTeam ?? this.answeringTeam,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isTimerPaused: isTimerPaused ?? this.isTimerPaused,
      activeHelpers: activeHelpers ?? this.activeHelpers,
      callFriendRemainingSeconds:
          clearCallFriend ? null : (callFriendRemainingSeconds ?? this.callFriendRemainingSeconds),
      benchedTeam: benchedTeam ?? this.benchedTeam,
      benchedPlayerName:
          clearBenchedPlayerName ? null : (benchedPlayerName ?? this.benchedPlayerName),
      isBouncedBack: isBouncedBack ?? this.isBouncedBack,
      ambushBy: ambushBy,
      answerRevealed: answerRevealed ?? this.answerRevealed,
    );
  }

  Map<String, dynamic> toJson() => {
        'cellId': cellId,
        'categoryId': categoryId,
        'questionId': questionId,
        'points': points,
        'askingTeam': askingTeam.name,
        'answeringTeam': answeringTeam.name,
        'elapsedSeconds': elapsedSeconds,
        'isTimerPaused': isTimerPaused,
        'activeHelpers': activeHelpers.map((h) => h.name).toList(),
        'callFriendRemainingSeconds': callFriendRemainingSeconds,
        'benchedTeam': benchedTeam?.name,
        'benchedPlayerName': benchedPlayerName,
        'isBouncedBack': isBouncedBack,
        'ambushBy': ambushBy?.name,
        'answerRevealed': answerRevealed,
      };

  @override
  List<Object?> get props => [
        cellId,
        categoryId,
        questionId,
        points,
        askingTeam,
        answeringTeam,
        elapsedSeconds,
        isTimerPaused,
        activeHelpers,
        callFriendRemainingSeconds,
        benchedPlayerName,
        isBouncedBack,
        ambushBy,
        answerRevealed,
      ];
}
