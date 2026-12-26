import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../game/models/online_game.dart';

/// Why a game waits for its owner (backend `paused_reason`).
enum PauseReason {
  /// The owner pressed leave.
  left,

  /// The owner's phone stopped answering (no internet, the app closed).
  away;

  static PauseReason? fromBackend(dynamic value) => switch (validateString(value)) {
    'left' => left,
    'away' => away,
    _ => null,
  };
}

/// Backend `room_status`.
enum RoomStatus {
  waiting,
  playing,
  finished;

  static RoomStatus fromBackend(dynamic value) => switch (validateString(value)) {
    'playing' => playing,
    'finished' => finished,
    _ => waiting,
  };
}

List<String> _strings(dynamic value) =>
    List.unmodifiable(value is List ? value.map((e) => validateString(e)).where((e) => e.isNotEmpty) : const []);

/// An online room as `get_room` (and the lobby RPCs) return it, seen by the
/// signed-in player.
class Room extends Equatable {
  const Room({
    required this.id,
    required this.code,
    required this.status,
    required this.ownerId,
    required this.isOwner,
    required this.myTeam,
    required this.paused,
    this.pausedReason,
    this.heartbeatSeconds = 0,
    required this.continuedOffline,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.categoryIds,
    required this.team1Helpers,
    required this.team2Helpers,
    required this.gameId,
    required this.startedAt,
    required this.members,
  });

  factory Room.fromJson(Map<String, dynamic> json) {
    return Room(
      id: validateString(json['id']),
      code: validateString(json['code']),
      status: RoomStatus.fromBackend(json['status']),
      ownerId: validateString(json['owner_id']),
      isOwner: validateBool(json['is_owner']),
      myTeam: teamSideFromBackend(json['my_team']),
      paused: validateBool(json['paused']),
      pausedReason: PauseReason.fromBackend(json['paused_reason']),
      heartbeatSeconds: validateInt(json['heartbeat_seconds']),
      continuedOffline: validateBool(json['continued_offline']),
      name: validateString(json['name']),
      team1Name: validateString(json['team1_name']),
      team2Name: validateString(json['team2_name']),
      categoryIds: _strings(json['category_ids']),
      team1Helpers: _strings(json['team1_helpers']),
      team2Helpers: _strings(json['team2_helpers']),
      gameId: validString(json['game_id']) ? validateString(json['game_id']) : null,
      startedAt: DateTime.tryParse(validateString(json['started_at'])),
      members: List.unmodifiable(validateJsonList(json['members'], RoomMember.fromJson)),
    );
  }

  final String id;

  /// The 6 digits players type to join. The Realtime channel is
  /// `room:<code>`. Empty when a game paused for days gave its code back; the
  /// owner gets a new one on return.
  final String code;

  /// The code as the screens show it: `482 917`. The space is a no-break one:
  /// around a normal space the halves swap places in an Arabic sentence.
  String get displayCode => code.length == codeLength ? '${code.substring(0, 3)}\u00A0${code.substring(3)}' : code;

  static const int codeLength = 6;

  /// Seats of each team.
  static const int teamSeats = 6;

  final RoomStatus status;
  final String ownerId;

  /// The signed-in player owns the room: only their buttons work.
  final bool isOwner;

  /// The signed-in player's team, or `null` until they pick one.
  final TeamSide? myTeam;

  /// The owner is (or was) away: the game waits until they press «كمّل الجيم».
  final bool paused;

  /// Why, while [paused]; `null` from a server without it (read as away).
  final PauseReason? pausedReason;

  /// How often this phone says "I'm here" (`online_heartbeat_seconds`); 0
  /// from a server without it.
  final int heartbeatSeconds;

  /// The owner took the game to their own phone: this room is over.
  final bool continuedOffline;
  final String name;

  /// Empty until the owner names the teams in the lobby (like the helpers).
  final String team1Name;
  final String team2Name;
  final List<String> categoryIds;
  final List<String> team1Helpers;
  final List<String> team2Helpers;

  /// Set once the owner starts the room.
  final String? gameId;
  final DateTime? startedAt;

  /// In seat order.
  final List<RoomMember> members;

  List<RoomMember> membersOf(TeamSide team) => [
    for (final m in members)
      if (m.team == team) m,
  ];

  /// Who has not picked a team yet.
  List<RoomMember> get unseated => [
    for (final m in members)
      if (m.team == null) m,
  ];

  /// The other team has one player only: nobody of it can sit out, so [team]
  /// cannot take «اقعد على جنب». An empty team may still fill up.
  bool isBenchBlocked(TeamSide team) => membersOf(team.other).length == 1;

  bool isFull(TeamSide team) => membersOf(team).length >= teamSeats;

  String teamName(TeamSide team) => team == TeamSide.a ? team1Name : team2Name;

  List<String> helpersOf(TeamSide team) => team == TeamSide.a ? team1Helpers : team2Helpers;

  RoomMember? get owner => member(ownerId);

  RoomMember? member(String userId) {
    for (final m in members) {
      if (m.userId == userId) return m;
    }
    return null;
  }

  /// The owner may start once each team has a player, a name and helpers.
  bool get canStart =>
      isOwner &&
      status == RoomStatus.waiting &&
      membersOf(TeamSide.a).isNotEmpty &&
      membersOf(TeamSide.b).isNotEmpty &&
      team1Name.isNotEmpty &&
      team2Name.isNotEmpty &&
      team1Helpers.isNotEmpty &&
      team2Helpers.isNotEmpty;

  /// A paused game may go on once each team has a connected player (the owner
  /// is one of them).
  bool get canResume => isOwner && paused && teamsOffline.isEmpty;

  /// The teams nobody is connected in.
  List<TeamSide> get teamsOffline => [
    for (final team in TeamSide.values)
      if (!membersOf(team).any((m) => m.connected)) team,
  ];

  /// The owner left the lobby: the room closed before any game.
  bool get isClosed => status == RoomStatus.finished && gameId == null && !continuedOffline;

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    ownerId,
    isOwner,
    myTeam,
    paused,
    pausedReason,
    heartbeatSeconds,
    continuedOffline,
    name,
    team1Name,
    team2Name,
    categoryIds,
    team1Helpers,
    team2Helpers,
    gameId,
    startedAt,
    members,
  ];
}

/// A player in a [Room].
class RoomMember extends Equatable {
  const RoomMember({
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.team,
    required this.isOwner,
    required this.connected,
    required this.joinedAt,
  });

  factory RoomMember.fromJson(Map<String, dynamic> json) {
    return RoomMember(
      userId: validateString(json['user_id']),
      firstName: validateString(json['first_name']),
      lastName: validateString(json['last_name']),
      team: teamSideFromBackend(json['team']),
      isOwner: validateBool(json['is_owner']),
      connected: validateBool(json['connected']),
      joinedAt: DateTime.tryParse(validateString(json['joined_at'])),
    );
  }

  final String userId;
  final String firstName;
  final String lastName;

  /// `null` until the player picks one.
  final TeamSide? team;
  final bool isOwner;

  /// Sent a heartbeat within the server's `online_presence_seconds`.
  final bool connected;
  final DateTime? joinedAt;

  String get displayName => '$firstName $lastName'.trim();

  /// The letter in the avatar.
  String get initial => firstName.isEmpty ? '' : String.fromCharCode(firstName.runes.first);

  @override
  List<Object?> get props => [userId, firstName, lastName, team, isOwner, connected, joinedAt];
}
