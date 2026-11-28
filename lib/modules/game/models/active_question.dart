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
    this.remainingSeconds,
    this.isTimerPaused = false,
    List<HelperId> activeHelpers = const [],
    this.callFriendRemainingSeconds,
    this.benchedPlayerName,
    this.isBouncedBack = false,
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
      remainingSeconds: json['remainingSeconds'] == null ? null : validateInt(json['remainingSeconds']),
      isTimerPaused: validateBool(json['isTimerPaused']),
      activeHelpers: helpersRaw
          .map((e) => HelperId.values.safeByName(e?.toString()))
          .whereType<HelperId>()
          .toList(),
      callFriendRemainingSeconds: json['callFriendRemainingSeconds'] == null
          ? null
          : validateInt(json['callFriendRemainingSeconds']),
      benchedPlayerName: validString(json['benchedPlayerName'])
          ? json['benchedPlayerName'].toString()
          : null,
      isBouncedBack: validateBool(json['isBouncedBack']),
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

  /// Remaining countdown seconds (`null` when the game has no timer limit).
  final int? remainingSeconds;

  /// Whether the main countdown is currently paused.
  final bool isTimerPaused;

  /// Helpers activated during this question.
  final List<HelperId> activeHelpers;

  /// Remaining seconds on the `callFriend` timer (`null` when panel is not open).
  final int? callFriendRemainingSeconds;

  /// Selected opposing player name for `benchPlayer` (`null` if none / generic banner).
  final String? benchedPlayerName;

  /// True when `bounceBack` has transferred this question to the other team.
  final bool isBouncedBack;

  bool get isTimeUp => remainingSeconds != null && remainingSeconds! <= 0;

  bool get isCallFriendActive => callFriendRemainingSeconds != null;

  ActiveQuestion copyWith({
    TeamSide? answeringTeam,
    int? remainingSeconds,
    bool clearRemainingSeconds = false,
    bool? isTimerPaused,
    List<HelperId>? activeHelpers,
    int? callFriendRemainingSeconds,
    bool clearCallFriend = false,
    String? benchedPlayerName,
    bool clearBenchedPlayerName = false,
    bool? isBouncedBack,
  }) {
    return ActiveQuestion(
      cellId: cellId,
      categoryId: categoryId,
      questionId: questionId,
      points: points,
      askingTeam: askingTeam,
      answeringTeam: answeringTeam ?? this.answeringTeam,
      remainingSeconds:
          clearRemainingSeconds ? null : (remainingSeconds ?? this.remainingSeconds),
      isTimerPaused: isTimerPaused ?? this.isTimerPaused,
      activeHelpers: activeHelpers ?? this.activeHelpers,
      callFriendRemainingSeconds:
          clearCallFriend ? null : (callFriendRemainingSeconds ?? this.callFriendRemainingSeconds),
      benchedPlayerName:
          clearBenchedPlayerName ? null : (benchedPlayerName ?? this.benchedPlayerName),
      isBouncedBack: isBouncedBack ?? this.isBouncedBack,
    );
  }

  Map<String, dynamic> toJson() => {
        'cellId': cellId,
        'categoryId': categoryId,
        'questionId': questionId,
        'points': points,
        'askingTeam': askingTeam.name,
        'answeringTeam': answeringTeam.name,
        'remainingSeconds': remainingSeconds,
        'isTimerPaused': isTimerPaused,
        'activeHelpers': activeHelpers.map((h) => h.name).toList(),
        'callFriendRemainingSeconds': callFriendRemainingSeconds,
        'benchedPlayerName': benchedPlayerName,
        'isBouncedBack': isBouncedBack,
      };

  @override
  List<Object?> get props => [
        cellId,
        categoryId,
        questionId,
        points,
        askingTeam,
        answeringTeam,
        remainingSeconds,
        isTimerPaused,
        activeHelpers,
        callFriendRemainingSeconds,
        benchedPlayerName,
        isBouncedBack,
      ];
}
