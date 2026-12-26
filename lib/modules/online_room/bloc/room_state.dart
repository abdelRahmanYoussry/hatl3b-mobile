import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/safe_utils.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../game/models/pending_move.dart';
import '../models/room.dart';
import '../models/room_game.dart';

/// State of one online room, from the lobby to the end of its game.
class RoomState extends Equatable {
  const RoomState({
    this.myUserId,
    this.room = const GenericDataState<Room>(),
    this.game = const GenericDataState<RoomGame>(),
    this.action = const GenericState(),
    this.pending,
    this.online = false,
    this.connectionLost = false,
    this.slow = false,
    this.left = false,
    this.removed = false,
    this.elapsedSeconds = 0,
    this.callFriendSeconds = 0,
    this.categoryImages = const {},
  });

  /// The signed-in player.
  final String? myUserId;

  /// The latest room (lobby RPCs, heartbeat and every game payload).
  final GenericDataState<Room> room;

  /// The room's game, once the owner started it.
  final GenericDataState<RoomGame> game;

  /// The last move this player made (create, join, start, pick...).
  /// Its failure is what the screen shows.
  final GenericState action;

  /// The move waiting for the server; the others wait for it.
  final PendingMove? pending;

  /// Listening to the room's live channel.
  final bool online;

  /// This phone cannot reach the server (a heartbeat or a move failed for the
  /// network): the screens say so, the timers and the owner's moves wait.
  final bool connectionLost;

  /// Catching up with the room is taking long: the screens say so, as what
  /// they show may be old.
  final bool slow;

  /// This player left the room.
  final bool left;

  /// This player is not in the room anymore (left from another phone), or
  /// the room is gone.
  final bool removed;

  /// The open question's timer (counts up) and the friend call's countdown.
  final int elapsedSeconds;
  final int callFriendSeconds;

  /// Picture by category id, for the lobby ('' = none).
  final Map<String, String> categoryImages;

  bool waitsFor(MoveKind kind, [Object? on]) => pending == PendingMove(kind, on);

  Room? get currentRoom => room.data ?? game.data?.room;

  RoomStatus? get status => currentRoom?.status;

  bool get isWaiting => status == RoomStatus.waiting;

  bool get isPlaying => status == RoomStatus.playing;

  bool get isFinished => status == RoomStatus.finished;

  /// The owner is away, or back but has not pressed «كمّل الجيم» yet.
  bool get isPaused => !isFinished && (currentRoom?.paused ?? false);

  TeamSide? get myTeam => currentRoom?.myTeam;

  /// Only the owner's buttons work; the others watch the same screens.
  bool get amOwner => currentRoom?.isOwner ?? false;

  RoomMember? get me {
    final id = myUserId;
    return id == null ? null : currentRoom?.member(id);
  }

  RoomQuestion? get active => game.data?.active;

  /// The owner, in a loaded running game that is not paused.
  bool get _canPlay => isPlaying && amOwner && game.data != null && !isPaused && !connectionLost;

  /// On the board.
  bool get canPickCell => _canPlay && active == null;

  /// «الإجابة» and «رجوع للوحة»: until the answer was revealed.
  bool get canReveal => _canPlay && active != null && !active!.isRevealed;

  bool get canReturnToBoard => canReveal;

  /// «مين ياخد النقط؟», after the reveal.
  bool get canJudge => _canPlay && (active?.isRevealed ?? false);

  /// [helper] can be used now, by [HelperId.userOn] this turn.
  bool canUse(HelperId helper) {
    if (!_canPlay) return false;
    final info = game.data!.game;
    if (!info.helpersLeft(helper.userOn(info.turn)).contains(helper.name)) return false;
    if (helper == HelperId.benchPlayer && (active?.bouncedBack ?? false)) return false;
    return helper.isUsedOnBoard ? active == null && info.pendingAmbush == null : canReveal;
  }

  /// The helper used since [before] in the same game that still counts now,
  /// and its team; `null` when there is none. One used and over while this
  /// phone was away is not news.
  ({TeamSide team, HelperId helper})? helperUsedSince(RoomState before) {
    final was = before.game.data?.game;
    final now = game.data?.game;
    if (was == null || now == null || was.id != now.id) return null;
    for (final team in TeamSide.values) {
      for (final name in now.usedHelpersOf(team)) {
        if (was.usedHelpersOf(team).contains(name)) continue;
        final helper = HelperId.values.safeByName(name);
        if (helper != null && _counts(helper, team)) return (team: team, helper: helper);
      }
    }
    return null;
  }

  /// [team]'s [helper] is at work: on the open question, or armed for the next.
  bool _counts(HelperId helper, TeamSide team) {
    final q = active;
    if (helper == HelperId.ambush && game.data!.game.pendingAmbush == team) return true;
    if (q == null || q.isRevealed) return false;
    return switch (helper) {
      HelperId.callFriend => q.callFriendSeconds > 0,
      HelperId.ambush => q.ambushBy == team,
      HelperId.twoAnswers => q.twoAnswersTeam == team,
      HelperId.benchPlayer => q.benchedUserId != null,
      HelperId.bounceBack => q.bouncedBack,
    };
  }

  /// «العب تاني».
  bool get canReplay => isFinished && amOwner && game.data != null;

  RoomState copyWith({
    String? myUserId,
    GenericDataState<Room>? room,
    GenericDataState<RoomGame>? game,
    GenericState? action,
    PendingMove? Function()? pending,
    bool? online,
    bool? connectionLost,
    bool? slow,
    bool? left,
    bool? removed,
    int? elapsedSeconds,
    int? callFriendSeconds,
    Map<String, String>? categoryImages,
  }) {
    return RoomState(
      myUserId: myUserId ?? this.myUserId,
      room: room ?? this.room,
      game: game ?? this.game,
      action: action ?? this.action,
      pending: pending == null ? this.pending : pending(),
      online: online ?? this.online,
      connectionLost: connectionLost ?? this.connectionLost,
      slow: slow ?? this.slow,
      left: left ?? this.left,
      removed: removed ?? this.removed,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      callFriendSeconds: callFriendSeconds ?? this.callFriendSeconds,
      categoryImages: categoryImages ?? this.categoryImages,
    );
  }

  @override
  List<Object?> get props => [
    myUserId,
    room,
    game,
    action,
    pending,
    online,
    connectionLost,
    slow,
    left,
    removed,
    elapsedSeconds,
    callFriendSeconds,
    categoryImages,
  ];
}
