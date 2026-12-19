import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../game/models/online_game.dart';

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

  /// What players type to join, e.g. `HT-4821`. The Realtime channel is
  /// `room:<code>`. Empty when a game paused for days gave its code back; the
  /// owner gets a new one on return.
  final String code;
  final RoomStatus status;
  final String ownerId;

  /// The signed-in player owns the room: only their buttons work.
  final bool isOwner;

  /// The signed-in player's team, or `null` when not a member.
  final TeamSide? myTeam;

  /// The owner is away: the game waits for them, nobody takes over.
  final bool paused;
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

  /// Oldest first.
  final List<RoomMember> members;

  List<RoomMember> membersOf(TeamSide team) => [
    for (final m in members)
      if (m.team == team) m,
  ];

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

  /// The owner left the lobby: the room closed before any game.
  bool get isClosed => status == RoomStatus.finished && gameId == null;

  @override
  List<Object?> get props => [
    id,
    code,
    status,
    ownerId,
    isOwner,
    myTeam,
    paused,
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
      team: teamSideFromBackend(json['team']) ?? TeamSide.a,
      isOwner: validateBool(json['is_owner']),
      connected: validateBool(json['connected']),
      joinedAt: DateTime.tryParse(validateString(json['joined_at'])),
    );
  }

  final String userId;
  final String firstName;
  final String lastName;
  final TeamSide team;
  final bool isOwner;

  /// Sent a heartbeat in the last 30 seconds.
  final bool connected;
  final DateTime? joinedAt;

  String get displayName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [userId, firstName, lastName, team, isOwner, connected, joinedAt];
}
