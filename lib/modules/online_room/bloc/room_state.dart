import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/states/generic_state.dart';
import '../models/room.dart';
import '../models/room_game.dart';

/// State of one online room, from the lobby to the end of its game.
class RoomState extends Equatable {
  const RoomState({
    this.myUserId,
    this.room = const GenericDataState<Room>(),
    this.game = const GenericDataState<RoomGame>(),
    this.action = const GenericState(),
    this.online = false,
    this.left = false,
    this.revealIn = Duration.zero,
    this.callFriendLeft = Duration.zero,
  });

  /// The signed-in player.
  final String? myUserId;

  /// The latest room (lobby RPCs, heartbeat and every game payload).
  final GenericDataState<Room> room;

  /// The room's game, once the owner started it.
  final GenericDataState<RoomGame> game;

  /// The last move this player made (create, join, start, pick, answer...).
  /// Its failure is what the screen shows.
  final GenericState action;

  /// Listening to the room's live channel.
  final bool online;

  /// This player left the room.
  final bool left;

  /// Countdowns of the open question, from the server clock (ticks every second).
  final Duration revealIn;
  final Duration callFriendLeft;

  Room? get currentRoom => room.data ?? game.data?.room;

  RoomStatus? get status => currentRoom?.status;

  bool get isWaiting => status == RoomStatus.waiting;

  bool get isPlaying => status == RoomStatus.playing;

  bool get isFinished => status == RoomStatus.finished || game.data?.game.winner != null;

  TeamSide? get myTeam => currentRoom?.myTeam;

  bool get amOwner => currentRoom?.isOwner ?? false;

  RoomMember? get me {
    final id = myUserId;
    return id == null ? null : currentRoom?.member(id);
  }

  bool get amCaptain => me?.isCaptain ?? false;

  RoomQuestion? get active => game.data?.active;

  /// It is my team's turn on the board.
  bool get isMyTurn => myTeam != null && game.data?.game.turn == myTeam;

  /// Captain of the team whose turn it is, on the board, nobody reconnecting.
  bool get canPickCell =>
      isPlaying && amCaptain && isMyTurn && game.data != null && active == null && game.data!.waitingFor.isEmpty;

  /// Captain of the team whose turn it is, while the question is open.
  bool get canUseHelper => isPlaying && amCaptain && isMyTurn && active != null && !active!.isRevealed;

  /// Any player of a team that may still send (the first send is final).
  bool get canAnswer {
    final team = myTeam;
    final question = active;
    return isPlaying && team != null && question != null && question.canAnswer(team);
  }

  /// The owner judges after the reveal.
  bool get canJudge => isPlaying && amOwner && (active?.isRevealed ?? false);

  RoomState copyWith({
    String? myUserId,
    GenericDataState<Room>? room,
    GenericDataState<RoomGame>? game,
    GenericState? action,
    bool? online,
    bool? left,
    Duration? revealIn,
    Duration? callFriendLeft,
  }) {
    return RoomState(
      myUserId: myUserId ?? this.myUserId,
      room: room ?? this.room,
      game: game ?? this.game,
      action: action ?? this.action,
      online: online ?? this.online,
      left: left ?? this.left,
      revealIn: revealIn ?? this.revealIn,
      callFriendLeft: callFriendLeft ?? this.callFriendLeft,
    );
  }

  @override
  List<Object?> get props => [myUserId, room, game, action, online, left, revealIn, callFriendLeft];
}
