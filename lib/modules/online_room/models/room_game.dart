import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../content/models/media_set.dart';
import '../../content/models/preview_question.dart';
import '../../game/models/game_status.dart';
import '../../game/models/online_game.dart';
import 'room.dart';

List<String> _strings(dynamic value) =>
    List.unmodifiable(value is List ? value.map((e) => validateString(e)).where((e) => e.isNotEmpty) : const []);

/// A room's game as `get_room_game` (and every play RPC) returns it, seen by
/// the signed-in player. The board carries no question text: only the open
/// question does, and its answers only after the reveal.
class RoomGame extends Equatable {
  const RoomGame({
    required this.receivedAt,
    required this.room,
    required this.game,
    required this.categories,
    required this.cells,
    required this.active,
    this.mediaPending = false,
  });

  /// [mediaUrls] maps media paths to signed URLs; [receivedAt] is the
  /// device time the payload arrived: the timers count on from there.
  factory RoomGame.fromJson(
    Map<String, dynamic> json, {
    String Function(String path)? categoryImageUrl,
    Map<String, String> mediaUrls = const {},
    DateTime? receivedAt,
    bool mediaPending = false,
  }) {
    final active = json['active'];
    return RoomGame(
      receivedAt: receivedAt ?? DateTime.now(),
      room: Room.fromJson(validateMap(json['room'])),
      game: RoomGameInfo.fromJson(validateMap(json['game'])),
      categories: List.unmodifiable(
        (json['categories'] is List ? json['categories'] as List : const []).map(
          (c) => OnlineGameCategory.fromJson(validateMap(c), imageUrl: categoryImageUrl),
        ),
      ),
      cells: List.unmodifiable(validateJsonList(json['cells'], RoomCell.fromJson)),
      active: active is Map ? RoomQuestion.fromJson(validateMap(active), mediaUrls: mediaUrls) : null,
      mediaPending: mediaPending,
    );
  }

  /// Device time this state arrived.
  final DateTime receivedAt;
  final Room room;
  final RoomGameInfo game;

  /// The 6 categories in board order.
  final List<OnlineGameCategory> categories;

  /// The 36 cells, by slot.
  final List<RoomCell> cells;

  /// The open question, or `null` on the board.
  final RoomQuestion? active;

  /// The links of the question's media did not arrive (a bad connection): it
  /// shows without them, and another fetch brings them.
  final bool mediaPending;

  @override
  List<Object?> get props => [receivedAt, room, game, categories, cells, active, mediaPending];
}

/// Who won a finished room game.
enum RoomWinner {
  team1,
  team2,
  draw;

  static RoomWinner? fromBackend(dynamic value) => switch (validateString(value)) {
    'team1' => team1,
    'team2' => team2,
    'draw' => draw,
    _ => null,
  };
}

/// Scores, turn and helpers of a room's game.
class RoomGameInfo extends Equatable {
  const RoomGameInfo({
    required this.id,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.team1Score,
    required this.team2Score,
    required this.turn,
    required this.status,
    required this.team1Helpers,
    required this.team2Helpers,
    required this.team1UsedHelpers,
    required this.team2UsedHelpers,
    required this.pendingAmbush,
    required this.winner,
  });

  factory RoomGameInfo.fromJson(Map<String, dynamic> json) {
    return RoomGameInfo(
      id: validateString(json['id']),
      name: validateString(json['name']),
      team1Name: validateString(json['team1_name']),
      team2Name: validateString(json['team2_name']),
      team1Score: validateInt(json['team1_score']),
      team2Score: validateInt(json['team2_score']),
      turn: teamSideFromBackend(json['turn']) ?? TeamSide.a,
      status: gameStatusFromBackend(json['status']),
      team1Helpers: _strings(json['team1_helpers']),
      team2Helpers: _strings(json['team2_helpers']),
      team1UsedHelpers: _strings(json['team1_used_helpers']),
      team2UsedHelpers: _strings(json['team2_used_helpers']),
      pendingAmbush: teamSideFromBackend(json['pending_ambush']),
      winner: RoomWinner.fromBackend(json['winner']),
    );
  }

  final String id;
  final String name;
  final String team1Name;
  final String team2Name;
  final int team1Score;
  final int team2Score;
  final TeamSide turn;
  final GameStatus status;
  final List<String> team1Helpers;
  final List<String> team2Helpers;
  final List<String> team1UsedHelpers;
  final List<String> team2UsedHelpers;

  List<String> usedHelpersOf(TeamSide team) => team == TeamSide.a ? team1UsedHelpers : team2UsedHelpers;

  /// Team that armed an ambush for its next question, or `null`.
  final TeamSide? pendingAmbush;

  /// Set once the game is finished.
  final RoomWinner? winner;

  int scoreOf(TeamSide team) => team == TeamSide.a ? team1Score : team2Score;

  /// Helpers [team] picked and has not used yet.
  List<String> helpersLeft(TeamSide team) {
    final picked = team == TeamSide.a ? team1Helpers : team2Helpers;
    final used = usedHelpersOf(team);
    return [
      for (final h in picked)
        if (!used.contains(h)) h,
    ];
  }

  @override
  List<Object?> get props => [
    id,
    name,
    team1Name,
    team2Name,
    team1Score,
    team2Score,
    turn,
    status,
    team1Helpers,
    team2Helpers,
    team1UsedHelpers,
    team2UsedHelpers,
    pendingAmbush,
    winner,
  ];
}

/// A board cell of a room's game (no text).
class RoomCell extends Equatable {
  const RoomCell({
    required this.slot,
    required this.categoryId,
    required this.points,
    required this.isClosed,
    required this.awardedTo,
  });

  factory RoomCell.fromJson(Map<String, dynamic> json) {
    return RoomCell(
      slot: validateInt(json['slot']),
      categoryId: validateString(json['category_id']),
      points: validateInt(json['value']),
      isClosed: validateBool(json['closed']),
      awardedTo: teamSideFromBackend(json['answered_by']),
    );
  }

  final int slot;
  final String categoryId;
  final int points;

  /// Judged. Closed with no team = nobody got the points.
  final bool isClosed;
  final TeamSide? awardedTo;

  @override
  List<Object?> get props => [slot, categoryId, points, isClosed, awardedTo];
}

/// The open question of a room.
class RoomQuestion extends Equatable {
  const RoomQuestion({
    required this.slot,
    required this.categoryId,
    required this.points,
    required this.askingTeam,
    required this.answeringTeam,
    required this.ambushBy,
    required this.bouncedBack,
    required this.twoAnswersTeam,
    required this.benchedUserId,
    required this.elapsedSeconds,
    required this.callFriendSeconds,
    this.callFriendWaiting = false,
    required this.answerShown,
    required this.isBenched,
    required this.question,
    required this.answer,
  });

  factory RoomQuestion.fromJson(Map<String, dynamic> json, {Map<String, String> mediaUrls = const {}}) {
    final question = json['question'];
    final reveal = json['reveal'];
    return RoomQuestion(
      slot: validateInt(json['slot']),
      categoryId: validateString(json['category_id']),
      points: validateInt(json['value']),
      askingTeam: teamSideFromBackend(json['asking_team']) ?? TeamSide.a,
      answeringTeam: teamSideFromBackend(json['answering_team']) ?? TeamSide.a,
      ambushBy: teamSideFromBackend(json['ambush_by']),
      bouncedBack: validateBool(json['bounced_back']),
      twoAnswersTeam: teamSideFromBackend(json['two_answers_team']),
      benchedUserId: validString(json['benched_user_id']) ? validateString(json['benched_user_id']) : null,
      elapsedSeconds: validateInt(json['elapsed_seconds']),
      callFriendSeconds: validateInt(json['call_friend_seconds']),
      callFriendWaiting: validateBool(json['call_friend_waiting']),
      answerShown: validateBool(json['answer_shown']),
      isBenched: validateBool(json['is_benched']),
      question: question is Map ? mediaSetFromBackend(validateMap(question), 'question', mediaUrls) : null,
      answer: reveal is Map ? mediaSetFromBackend(validateMap(reveal), 'answer', mediaUrls) : null,
    );
  }

  final int slot;
  final String categoryId;
  final int points;

  /// The team whose turn it is.
  final TeamSide askingTeam;

  /// After "bounce back" the other team; otherwise [askingTeam].
  final TeamSide answeringTeam;
  final TeamSide? ambushBy;
  final bool bouncedBack;
  final TeamSide? twoAnswersTeam;
  final String? benchedUserId;

  /// The question timer when this state arrived, counting up from 0. It stops
  /// during a friend call, at the reveal and while the room is paused.
  final int elapsedSeconds;

  /// Left of the running friend call when this state arrived; 0 = none.
  final int callFriendSeconds;

  /// The owner opened the «كلّم صاحبك» card and has not pressed «ابدأ» yet.
  final bool callFriendWaiting;

  /// Once revealed, what every phone shows: the answer, or the question again.
  final bool answerShown;

  /// The signed-in player is benched: no [question] for them.
  final bool isBenched;

  /// The question text and media; `null` for the benched player.
  final MediaSet? question;

  /// The right answer, only after the reveal.
  final MediaSet? answer;

  bool get isRevealed => answer != null;

  /// Both timers [since] this state arrived: the friend call runs out first,
  /// then the question timer goes on.
  ({int elapsed, int callFriend}) timersAfter(Duration since) {
    final passed = since.isNegative ? 0 : since.inSeconds;
    final afterCall = passed - callFriendSeconds;
    return (elapsed: elapsedSeconds + (afterCall > 0 ? afterCall : 0), callFriend: afterCall < 0 ? -afterCall : 0);
  }

  @override
  List<Object?> get props => [
    slot,
    categoryId,
    points,
    askingTeam,
    answeringTeam,
    ambushBy,
    bouncedBack,
    twoAnswersTeam,
    benchedUserId,
    elapsedSeconds,
    callFriendSeconds,
    callFriendWaiting,
    answerShown,
    isBenched,
    question,
    answer,
  ];
}
