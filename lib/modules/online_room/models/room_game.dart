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

List<String>? _answers(dynamic value) => value is List ? _strings(value) : null;

DateTime? _time(dynamic value) => DateTime.tryParse(validateString(value));

/// A room's game as `get_room_game` (and every play RPC) returns it, seen by
/// the signed-in player. The board carries no question text: only the open
/// question does, and its answers only after the reveal.
class RoomGame extends Equatable {
  const RoomGame({
    required this.serverNow,
    required this.clockOffset,
    required this.room,
    required this.waitingFor,
    required this.game,
    required this.categories,
    required this.cells,
    required this.active,
  });

  /// [mediaUrls] maps media paths to signed URLs; [receivedAt] is the
  /// device time the payload arrived (for [clockOffset]).
  factory RoomGame.fromJson(
    Map<String, dynamic> json, {
    String Function(String path)? categoryImageUrl,
    Map<String, String> mediaUrls = const {},
    DateTime? receivedAt,
  }) {
    final serverNow = _time(json['server_now']) ?? DateTime.now().toUtc();
    final active = json['active'];
    return RoomGame(
      serverNow: serverNow,
      clockOffset: serverNow.difference(receivedAt ?? DateTime.now()),
      room: Room.fromJson(validateMap(json['room'])),
      waitingFor: _strings(json['waiting_for']),
      game: RoomGameInfo.fromJson(validateMap(json['game'])),
      categories: List.unmodifiable(
        (json['categories'] is List ? json['categories'] as List : const [])
            .map((c) => OnlineGameCategory.fromJson(validateMap(c), imageUrl: categoryImageUrl)),
      ),
      cells: List.unmodifiable(validateJsonList(json['cells'], RoomCell.fromJson)),
      active: active is Map ? RoomQuestion.fromJson(validateMap(active), mediaUrls: mediaUrls) : null,
    );
  }

  final DateTime serverNow;

  /// Server clock minus device clock: timers count against [serverTime].
  final Duration clockOffset;
  final Room room;

  /// Players who dropped less than 2 minutes ago. While anyone is listed, no
  /// new cell can be opened (`room_waiting`).
  final List<String> waitingFor;
  final RoomGameInfo game;

  /// The 6 categories in board order.
  final List<OnlineGameCategory> categories;

  /// The 36 cells, by slot.
  final List<RoomCell> cells;

  /// The open question, or `null` on the board.
  final RoomQuestion? active;

  /// The server's time now, from the device clock.
  DateTime serverTime([DateTime? deviceNow]) => (deviceNow ?? DateTime.now()).add(clockOffset);

  List<RoomMember> get waitingMembers => [
        for (final id in waitingFor)
          if (room.member(id) case final member?) member,
      ];

  @override
  List<Object?> get props => [serverNow, clockOffset, room, waitingFor, game, categories, cells, active];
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

  /// Team that armed an ambush for its next question, or `null`.
  final TeamSide? pendingAmbush;

  /// Set once the game is finished.
  final RoomWinner? winner;

  int scoreOf(TeamSide team) => team == TeamSide.a ? team1Score : team2Score;

  /// Helpers [team] picked and has not used yet.
  List<String> helpersLeft(TeamSide team) {
    final picked = team == TeamSide.a ? team1Helpers : team2Helpers;
    final used = team == TeamSide.a ? team1UsedHelpers : team2UsedHelpers;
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
    required this.openedAt,
    required this.revealDueAt,
    required this.callFriendUntil,
    required this.revealedAt,
    required this.isBenched,
    required this.question,
    required this.team1Sent,
    required this.team2Sent,
    required this.myAnswers,
    required this.reveal,
  });

  factory RoomQuestion.fromJson(Map<String, dynamic> json, {Map<String, String> mediaUrls = const {}}) {
    final question = json['question'];
    final reveal = json['reveal'];
    final sent = validateMap(json['sent']);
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
      openedAt: _time(json['opened_at']),
      revealDueAt: _time(json['reveal_due_at']),
      callFriendUntil: _time(json['call_friend_until']),
      revealedAt: _time(json['revealed_at']),
      isBenched: validateBool(json['is_benched']),
      question: question is Map ? mediaSetFromBackend(validateMap(question), 'question', mediaUrls) : null,
      team1Sent: validateBool(sent['team1']),
      team2Sent: validateBool(sent['team2']),
      myAnswers: _answers(json['my_answers']),
      reveal: reveal is Map ? RoomReveal.fromJson(validateMap(reveal), mediaUrls: mediaUrls) : null,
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
  final DateTime? openedAt;

  /// The answer is revealed at this server time even if a team did not send.
  final DateTime? revealDueAt;

  /// The "call a friend" countdown ends at this server time.
  final DateTime? callFriendUntil;
  final DateTime? revealedAt;

  /// The signed-in player is benched: no [question] for them.
  final bool isBenched;

  /// The question text and media; `null` for the benched player.
  final MediaSet? question;
  final bool team1Sent;
  final bool team2Sent;

  /// What the signed-in player's team sent, or `null`.
  final List<String>? myAnswers;

  /// The right answer and both teams' answers, after the reveal.
  final RoomReveal? reveal;

  bool get isRevealed => reveal != null;

  bool sentBy(TeamSide team) => team == TeamSide.a ? team1Sent : team2Sent;

  /// How many answers [team] may send (2 with "two answers").
  int answersAllowed(TeamSide team) => twoAnswersTeam == team ? 2 : 1;

  /// Whether [team] may still send an answer (ignores the reveal timer).
  bool canAnswer(TeamSide team) =>
      !isRevealed && !isBenched && !sentBy(team) && (!bouncedBack || team == answeringTeam);

  /// Time left before the reveal, never negative.
  Duration revealIn(DateTime serverTime) => _left(revealDueAt, serverTime);

  /// Time left on "call a friend", never negative.
  Duration callFriendLeft(DateTime serverTime) => _left(callFriendUntil, serverTime);

  static Duration _left(DateTime? until, DateTime now) {
    if (until == null) return Duration.zero;
    final left = until.difference(now);
    return left.isNegative ? Duration.zero : left;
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
        openedAt,
        revealDueAt,
        callFriendUntil,
        revealedAt,
        isBenched,
        question,
        team1Sent,
        team2Sent,
        myAnswers,
        reveal,
      ];
}

/// What everyone sees after the reveal.
class RoomReveal extends Equatable {
  const RoomReveal({required this.answer, required this.team1Answers, required this.team2Answers});

  factory RoomReveal.fromJson(Map<String, dynamic> json, {Map<String, String> mediaUrls = const {}}) {
    return RoomReveal(
      answer: mediaSetFromBackend(json, 'answer', mediaUrls),
      team1Answers: _answers(json['team1_answers']),
      team2Answers: _answers(json['team2_answers']),
    );
  }

  final MediaSet answer;

  /// `null` when the team sent nothing.
  final List<String>? team1Answers;
  final List<String>? team2Answers;

  List<String>? answersOf(TeamSide team) => team == TeamSide.a ? team1Answers : team2Answers;

  @override
  List<Object?> get props => [answer, team1Answers, team2Answers];
}
