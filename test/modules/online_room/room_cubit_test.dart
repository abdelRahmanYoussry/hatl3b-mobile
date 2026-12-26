import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/online_room/bloc/room_cubit.dart';
import 'package:hatl3ab/modules/online_room/models/room.dart';
import 'package:hatl3ab/modules/online_room/models/room_game.dart';
import 'package:hatl3ab/modules/online_room/models/room_requests.dart';
import 'package:hatl3ab/modules/online_room/models/room_signal.dart';
import 'package:hatl3ab/modules/online_room/repo/room_repo.dart';

// ---------------------------------------------------------------- fixtures

/// Device time when payloads "arrive".
final deviceT0 = DateTime.utc(2026, 12, 8, 10);

Map<String, dynamic> roomJson({
  String status = 'lobby',
  bool owner = true,
  bool paused = false,
  String code = '482917',
  String? gameId,
  String? pausedReason,
  int? heartbeatSeconds,
}) => {
  'id': 'r1',
  'code': code,
  'status': status,
  'owner_id': owner ? 'u1' : 'u2',
  'is_owner': owner,
  'my_team': 'team1',
  'paused': paused,
  'paused_reason': pausedReason,
  'heartbeat_seconds': heartbeatSeconds,
  'name': 'سهرة',
  'team1_name': 'الأسود',
  'team2_name': 'النسور',
  'category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
  'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
  'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
  'game_id': gameId ?? (status == 'lobby' ? null : 'g1'),
  'members': [
    for (final (id, team) in const [('u1', 'team1'), ('u2', 'team1'), ('u3', 'team2')])
      {
        'user_id': id,
        'first_name': 'لاعب',
        'last_name': id,
        'team': team,
        'is_owner': id == (owner ? 'u1' : 'u2'),
        'connected': true,
      },
  ],
};

Room room({String status = 'lobby', bool owner = true, bool paused = false, String code = '482917'}) =>
    Room.fromJson(roomJson(status: status, owner: owner, paused: paused, code: code));

/// An open question on slot 2.
Map<String, dynamic> activeJson({
  int elapsed = 30,
  int? call,
  bool revealed = false,
  bool shown = true,
  bool callWaiting = false,
}) => {
  'slot': 2,
  'category_id': 'c0',
  'value': 400,
  'asking_team': 'team1',
  'answering_team': 'team1',
  'bounced_back': false,
  'elapsed_seconds': elapsed,
  'call_friend_seconds': call,
  'call_friend_waiting': callWaiting,
  'answer_shown': revealed && shown,
  'is_benched': false,
  'question': {'question_text': 'مين؟'},
  'reveal': revealed ? {'answer_text': 'القاهرة'} : null,
};

RoomGame game({
  Map<String, dynamic>? active,
  String status = 'playing',
  bool owner = true,
  bool paused = false,
  List<String> used = const [],
  String? pendingAmbush,
}) => RoomGame.fromJson({
  'room': roomJson(status: status, owner: owner, paused: paused),
  'game': {
    'id': 'g1',
    'team1_score': 0,
    'team2_score': 0,
    'turn': 'team1',
    'status': status == 'finished' ? 'finished' : 'active',
    'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
    'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
    'team1_used_helpers': used,
    'team2_used_helpers': <String>[],
    'pending_ambush': pendingAmbush,
    'winner': status == 'finished' ? 'draw' : null,
  },
  'categories': const [],
  'cells': [
    {'slot': 2, 'category_id': 'c0', 'value': 400, 'answered_by': null, 'closed': false},
  ],
  'active': active,
}, receivedAt: deviceT0);

// ---------------------------------------------------------------- fakes

final forbidden = BackendFailure(BackendError.forbidden);
final notFound = BackendFailure(BackendError.roomNotFound);

class FakeRoomRepo implements RoomRepo {
  final signals = StreamController<RoomSignal>.broadcast();
  final calls = <String>[];

  Either<Failure, Room> joinResult = Right(room());
  Either<Failure, Room> roomResult = Right(room());
  Either<Failure, Room> heartbeatResult = Right(room());
  Either<Failure, Unit> leaveResult = const Right(unit);
  Either<Failure, Room> startResult = Right(room(status: 'playing'));
  List<Room> myRooms = [];
  Either<Failure, String> offlineResult = const Right('g1');
  Either<Failure, RoomGame> gameResult = Right(game());
  Either<Failure, RoomGame> moveResult = Right(game());

  /// When set, getRoom waits for it (to test calls folding into one).
  Completer<void>? gate;

  int count(String name) => calls.where((c) => c == name).length;

  /// When set, getRoomGame waits for it (a request that hangs).
  Completer<void>? gameGate;

  /// When set, every call but the fetches waits for it (a slow connection).
  Completer<void>? hold;

  Future<Either<Failure, T>> _call<T>(String name, Either<Failure, T> result) async {
    calls.add(name);
    if (hold case final wait? when name != 'getRoomGame') await wait.future;
    return result;
  }

  @override
  Future<Either<Failure, Room>> createRoom(CreateRoomRequest request) => _call('createRoom', joinResult);

  @override
  Future<Either<Failure, Room>> updateRoom(String roomId, UpdateRoomRequest request) =>
      _call('updateRoom:${request.team1Name}', roomResult);

  @override
  Future<Either<Failure, Room>> joinRoom(String code) => _call('joinRoom', joinResult);

  @override
  Future<Either<Failure, List<Room>>> getMyRooms() => _call('getMyRooms', Right(myRooms));

  @override
  Future<Either<Failure, Room>> heartbeat(String roomId) => _call('heartbeat', heartbeatResult);

  @override
  Future<Either<Failure, Room>> getRoom(String roomId) async {
    calls.add('getRoom');
    if (gate != null) await gate!.future;
    return roomResult;
  }

  @override
  Future<Either<Failure, Room>> setMemberTeam(String roomId, String userId, TeamSide team) =>
      _call('setMemberTeam:$userId:${team.name}', roomResult);

  @override
  Future<Either<Failure, Room>> pickTeam(String roomId, TeamSide team) => _call('pickTeam:${team.name}', roomResult);

  @override
  Future<Either<Failure, Room>> swapMembers(String roomId, String userId1, String userId2) =>
      _call('swapMembers:$userId1:$userId2', roomResult);

  @override
  Future<Either<Failure, Room>> shuffleTeams(String roomId) => _call('shuffleTeams', roomResult);

  @override
  Future<Either<Failure, Room>> resumeRoom(String roomId) => _call('resumeRoom', roomResult);

  @override
  Future<Either<Failure, String>> continueOffline(String roomId) => _call('continueOffline', offlineResult);

  @override
  Future<Either<Failure, Unit>> leaveRoom(String roomId) => _call('leaveRoom', leaveResult);

  @override
  Future<Either<Failure, Room>> startRoom(String roomId) => _call('startRoom', startResult);

  @override
  Future<Either<Failure, Room>> replayRoom(String roomId) => _call('replayRoom', Right(room(code: '111111')));

  @override
  Future<Either<Failure, RoomGame>> getRoomGame(String roomId) async {
    if (gameGate case final wait?) await wait.future;
    return _call('getRoomGame', gameResult);
  }

  @override
  Future<Either<Failure, RoomGame>> pickCell(String roomId, int slot) => _call('pickCell:$slot', moveResult);

  @override
  Future<Either<Failure, RoomGame>> returnToBoard(String roomId) => _call('returnToBoard', moveResult);

  @override
  Future<Either<Failure, RoomGame>> useHelper(String roomId, HelperId helper, {String? targetUserId}) =>
      _call('useHelper:${helper.name}:$targetUserId', moveResult);

  @override
  Future<Either<Failure, RoomGame>> endCallFriend(String roomId) => _call('endCallFriend', moveResult);

  @override
  Future<Either<Failure, RoomGame>> openCallFriend(String roomId, {bool open = true}) =>
      _call(open ? 'openCallFriend' : 'closeCallFriend', moveResult);

  @override
  Future<Either<Failure, RoomGame>> revealAnswer(String roomId, {bool shown = true}) =>
      _call('revealAnswer:$shown', moveResult);

  @override
  Future<Either<Failure, RoomGame>> judge(String roomId, TeamSide? winner) =>
      _call('judge:${winner?.name}', moveResult);

  @override
  Future<Either<Failure, RoomGame>> adjustScore(String roomId, TeamSide team, int steps) =>
      _call('adjustScore:${team.name}:$steps', moveResult);

  @override
  Future<Either<Failure, RoomGame>> finishRoom(String roomId) => _call('finishRoom', moveResult);

  @override
  Stream<RoomSignal> watch(String code) {
    calls.add('watch:$code');
    return signals.stream;
  }
}

/// A timer the test fires by hand.
class FakeTimer implements Timer {
  FakeTimer(this.every, this.onTick);

  final Duration every;
  final void Function(Timer) onTick;
  bool cancelled = false;

  void fire() => onTick(this);

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

class Harness {
  Harness() {
    cubit = RoomCubit(
      roomRepo: repo,
      currentUserId: () => 'u1',
      periodic: (every, onTick) {
        final timer = FakeTimer(every, onTick);
        timers.add(timer);
        return timer;
      },
      now: () => now,
    );
  }

  final repo = FakeRoomRepo();
  final timers = <FakeTimer>[];
  DateTime now = deviceT0;
  late final RoomCubit cubit;

  RoomState get state => cubit.state;

  FakeTimer get heartbeat => timers.lastWhere((t) => t.every == const Duration(seconds: 10));
  FakeTimer get ticker => timers.lastWhere((t) => t.every == const Duration(seconds: 1));

  /// Lets queued futures and stream events run.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  Future<void> signal(RoomEvent event) async {
    repo.signals.add(RoomChanged(event));
    await settle();
    await settle();
  }

  /// The device clock, [seconds] after the payloads arrived, and one tick.
  void tickAt(int seconds) {
    now = deviceT0.add(Duration(seconds: seconds));
    ticker.fire();
  }

  /// Joins a room that is already playing [g].
  Future<void> joinPlaying(RoomGame g) async {
    repo.joinResult = Right(g.room);
    repo.roomResult = Right(g.room);
    repo.heartbeatResult = Right(g.room);
    repo.gameResult = Right(g);
    await cubit.join('482917');
  }
}

void main() {
  late Harness h;

  setUp(() => h = Harness());
  tearDown(() => h.cubit.close());

  group('entering', () {
    test('join fetches the lobby, listens to the room and starts the timers', () async {
      expect(await h.cubit.join('482917'), isTrue);
      expect(h.repo.calls, ['joinRoom', 'watch:482917', 'getRoom']);
      expect(h.state.myUserId, 'u1');
      expect(h.state.isWaiting, isTrue);
      expect(h.state.action.success, isTrue);
      expect(h.timers.map((t) => t.every), containsAll([const Duration(seconds: 10), const Duration(seconds: 1)]));
    });

    test('a failed join shows the error and listens to nothing', () async {
      h.repo.joinResult = Left(BackendFailure(BackendError.roomEnded));
      expect(await h.cubit.join('482917'), isFalse);
      expect(h.state.action.failure, BackendFailure(BackendError.roomEnded));
      expect(h.repo.calls, ['joinRoom']);
      expect(h.timers, isEmpty);
    });

    test('create enters the new room the same way', () async {
      await h.cubit.create(const CreateRoomRequest(categoryIds: ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'], name: 'سهرة'));
      expect(h.repo.calls, ['createRoom', 'watch:482917', 'getRoom']);
      expect(h.state.amOwner, isTrue);
    });

    test('coming back to a running game is a heartbeat, then straight to the game', () async {
      h.repo.heartbeatResult = Right(room(status: 'playing'));
      await h.cubit.comeBack('r1');
      expect(h.repo.calls, ['heartbeat', 'watch:482917', 'getRoomGame']);
      expect(h.state.isPlaying, isTrue);
      expect(h.state.game.data, isNotNull);
    });
  });

  group('live signals', () {
    setUp(() async => h.cubit.join('482917'));

    test('every change refetches the state', () async {
      await h.signal(RoomEvent.joined);
      expect(h.repo.count('getRoom'), 2);
    });

    test('online refetches (events sent while offline are lost); offline only marks it', () async {
      h.repo.signals.add(const RoomOffline());
      await h.settle();
      expect(h.state.online, isFalse);
      expect(h.repo.count('getRoom'), 1);

      h.repo.signals.add(const RoomOnline());
      await h.settle();
      expect(h.state.online, isTrue);
      expect(h.repo.count('getRoom'), 2);
    });

    test('signals during a fetch fold into one more fetch', () async {
      h.repo.gate = Completer<void>();
      unawaited(h.cubit.refresh());
      await h.settle();
      for (var i = 0; i < 5; i++) {
        h.repo.signals.add(const RoomChanged(RoomEvent.members));
      }
      await h.settle();
      h.repo.gate!.complete();
      await h.settle();
      await h.settle();
      expect(h.repo.count('getRoom'), 3, reason: 'the join, the gated one and one more for the 5 signals');
    });

    test('the lobby turning into a game fetches the game', () async {
      h.repo.roomResult = Right(room(status: 'playing'));
      await h.signal(RoomEvent.started);
      expect(h.repo.count('getRoomGame'), 1);
      expect(h.state.isPlaying, isTrue);
    });

    test('the owner closing the lobby ends the room, with no game to fetch', () async {
      h.repo.roomResult = Right(Room.fromJson({...roomJson(status: 'finished'), 'game_id': null}));
      await h.signal(RoomEvent.closed);
      expect(h.state.currentRoom!.isClosed, isTrue);
      expect(h.repo.count('getRoomGame'), 0);
    });

    test('a removed player is out, and stops listening', () async {
      h.repo.roomResult = Left(notFound);
      await h.signal(RoomEvent.members);
      expect(h.state.removed, isTrue);
      expect(h.timers.every((t) => t.cancelled), isTrue);
      expect(h.repo.signals.hasListener, isFalse);
    });
  });

  group('heartbeat', () {
    setUp(() async => h.cubit.join('482917'));

    test('is sent on every beat and refreshes the members', () async {
      h.heartbeat.fire();
      await h.settle();
      expect(h.repo.count('heartbeat'), 1);
    });

    test('notices a start whose signal was missed', () async {
      h.repo.heartbeatResult = Right(room(status: 'playing'));
      h.heartbeat.fire();
      await h.settle();
      await h.settle();
      expect(h.repo.count('getRoomGame'), 1);
      expect(h.state.game.data, isNotNull);
    });

    test('a failed beat keeps the room as it was, and says the internet is gone', () async {
      h.repo.heartbeatResult = const Left(NetworkFailure());
      final before = h.state;
      h.heartbeat.fire();
      await h.settle();
      expect(h.state.currentRoom, before.currentRoom);
      expect(h.state.connectionLost, isTrue);
    });

    test('a refused beat is not a lost connection', () async {
      h.repo.heartbeatResult = Left(forbidden);
      h.heartbeat.fire();
      await h.settle();
      expect(h.state.connectionLost, isFalse);
    });

    test('back online: catches up with what the owner did meanwhile', () async {
      await h.joinPlaying(game(owner: false));
      h.repo.heartbeatResult = const Left(NetworkFailure());
      h.heartbeat.fire();
      await h.settle();
      expect(h.state.connectionLost, isTrue);

      final fetched = h.repo.count('getRoomGame');
      h.repo.heartbeatResult = Right(room(status: 'playing', owner: false));
      h.repo.gameResult = Right(game(owner: false, active: activeJson()));
      h.heartbeat.fire();
      await h.settle();
      await h.settle();
      expect(h.state.connectionLost, isFalse);
      expect(h.repo.count('getRoomGame'), greaterThan(fetched));
      expect(h.state.active, isNotNull, reason: 'the question the owner opened');
    });

    test('the channel dropping checks the internet with a beat', () async {
      final beats = h.repo.count('heartbeat');
      h.repo.signals.add(const RoomOffline());
      await h.settle();
      expect(h.repo.count('heartbeat'), beats + 1);
    });

    test('follows the beat the room asks for', () async {
      h.repo.heartbeatResult = Right(Room.fromJson(roomJson(heartbeatSeconds: 5)));
      h.heartbeat.fire();
      await h.settle();
      expect(h.timers.last.every, const Duration(seconds: 5));
      expect(h.timers.where((t) => t.every == const Duration(seconds: 10)).every((t) => t.cancelled), isTrue);
    });

    test('notices that this player was removed', () async {
      h.repo.heartbeatResult = Left(notFound);
      h.heartbeat.fire();
      await h.settle();
      expect(h.state.removed, isTrue);
    });
  });

  group('without internet', () {
    test('the owner cannot play, and the timer waits', () async {
      await h.joinPlaying(game(active: activeJson(elapsed: 30)));
      expect(h.state.canReveal, isTrue);
      h.repo.heartbeatResult = const Left(NetworkFailure());
      h.heartbeat.fire();
      await h.settle();
      expect(h.state.canReveal, isFalse);
      h.tickAt(10);
      expect(h.state.elapsedSeconds, 30);
    });

    test('a move that cannot reach the server says so too', () async {
      await h.joinPlaying(game(active: activeJson()));
      h.repo.moveResult = const Left(NetworkFailure());
      expect(await h.cubit.showAnswer(), isFalse);
      expect(h.state.connectionLost, isTrue);
    });
  });

  group('who may do what', () {
    test('the owner on the board: cells and the ambush', () async {
      await h.joinPlaying(game());
      expect(h.state.canPickCell, isTrue);
      expect(h.state.canUse(HelperId.ambush), isTrue);
      expect(h.state.canUse(HelperId.twoAnswers), isFalse, reason: 'no open question');
      expect(h.state.canUse(HelperId.benchPlayer), isFalse, reason: 'no open question');
      expect(h.state.canReveal, isFalse);
      expect(h.state.canJudge, isFalse);
    });

    test('«على جنب» is for the other team, until the question bounces', () async {
      await h.joinPlaying(game(active: activeJson()));
      expect(h.state.canUse(HelperId.benchPlayer), isTrue, reason: 'team 2 took it, on the question of team 1');
      await h.joinPlaying(game(active: {...activeJson(), 'bounced_back': true}));
      expect(h.state.canUse(HelperId.benchPlayer), isFalse);
    });

    test('an armed or used ambush is not offered again', () async {
      await h.joinPlaying(game(used: ['ambush'], pendingAmbush: 'team1'));
      expect(h.state.canUse(HelperId.ambush), isFalse);
    });

    test('an open question: helpers, reveal and back to the board; then only judging', () async {
      await h.joinPlaying(game(active: activeJson()));
      expect(h.state.canPickCell, isFalse);
      expect(h.state.canUse(HelperId.twoAnswers), isTrue);
      expect(h.state.canUse(HelperId.ambush), isFalse);
      expect(h.state.canReveal, isTrue);
      expect(h.state.canReturnToBoard, isTrue);
      expect(h.state.canJudge, isFalse);

      h.repo.gameResult = Right(game(active: activeJson(revealed: true)));
      await h.cubit.refresh();
      expect(h.state.canUse(HelperId.twoAnswers), isFalse);
      expect(h.state.canReturnToBoard, isFalse);
      expect(h.state.canJudge, isTrue);
    });

    test('the other players only watch', () async {
      for (final g in [
        game(owner: false),
        game(owner: false, active: activeJson()),
        game(owner: false, active: activeJson(revealed: true)),
        game(owner: false, status: 'finished'),
      ]) {
        await h.joinPlaying(g);
        final s = h.state;
        expect([
          s.canPickCell,
          s.canReveal,
          s.canReturnToBoard,
          s.canJudge,
          s.canReplay,
          ...HelperId.values.map(s.canUse),
        ], everyElement(isFalse));
      }
    });
  });

  group('timers', () {
    test('the question counts up from the server\'s number', () async {
      await h.joinPlaying(game(active: activeJson(elapsed: 30)));
      expect(h.state.elapsedSeconds, 30);
      h.tickAt(25);
      expect(h.state.elapsedSeconds, 55);
    });

    test('a friend call counts down first, then the question goes on', () async {
      await h.joinPlaying(game(active: activeJson(elapsed: 30, call: 40)));
      expect((h.state.elapsedSeconds, h.state.callFriendSeconds), (30, 40));
      h.tickAt(15);
      expect((h.state.elapsedSeconds, h.state.callFriendSeconds), (30, 25));
      h.tickAt(45);
      expect((h.state.elapsedSeconds, h.state.callFriendSeconds), (35, 0));
    });

    test('a call that starts is never seen as over, not even for one state', () async {
      await h.joinPlaying(game(active: activeJson(elapsed: 30)));
      final seen = <(bool, int)>[];
      final sub = h.cubit.stream.listen((s) => seen.add((s.active?.callFriendSeconds == 40, s.callFriendSeconds)));
      h.repo.moveResult = Right(game(active: activeJson(elapsed: 30, call: 40)));
      await h.cubit.useHelper(HelperId.callFriend);
      await pumpEventQueue();
      await sub.cancel();
      expect(seen.where((s) => s.$1), isNotEmpty);
      expect(seen.where((s) => s.$1).map((s) => s.$2), everyElement(40));
    });

    test('stand still after the reveal, and are gone on the board', () async {
      await h.joinPlaying(game(active: activeJson(elapsed: 30, revealed: true)));
      h.tickAt(10);
      expect(h.state.elapsedSeconds, 30);
      h.repo.gameResult = Right(game());
      await h.signal(RoomEvent.judged);
      expect(h.state.elapsedSeconds, 0);
    });
  });

  group('the owner is away', () {
    test('the game pauses, the timer stands still, and both go on when they are back', () async {
      await h.joinPlaying(game(owner: false, active: activeJson(elapsed: 30)));
      h.tickAt(10);
      expect(h.state.elapsedSeconds, 40);

      h.repo.gameResult = Right(game(owner: false, paused: true, active: activeJson(elapsed: 38)));
      await h.signal(RoomEvent.paused);
      expect(h.state.isPaused, isTrue);
      expect(h.state.isPlaying, isTrue, reason: 'the room stays open');
      h.tickAt(300);
      expect(h.state.elapsedSeconds, 38);

      h.now = deviceT0;
      h.repo.gameResult = Right(game(owner: false, active: activeJson(elapsed: 38)));
      await h.signal(RoomEvent.resumed);
      expect(h.state.isPaused, isFalse);
      h.tickAt(2);
      expect(h.state.elapsedSeconds, 40);
    });

    test('a pause seen only in the heartbeat fetches the game too', () async {
      await h.joinPlaying(game(owner: false, active: activeJson()));
      h.repo.heartbeatResult = Right(room(status: 'playing', owner: false, paused: true));
      h.repo.gameResult = Right(game(owner: false, paused: true, active: activeJson()));
      h.heartbeat.fire();
      await h.settle();
      await h.settle();
      expect(h.state.isPaused, isTrue);
      expect(h.repo.count('getRoomGame'), 2);
    });

    test('the owner coming back plays only after «كمّل الجيم»', () async {
      await h.joinPlaying(game(paused: true, active: activeJson()));
      expect(h.state.canReveal, isFalse);
      expect(h.state.canReturnToBoard, isFalse);
      expect(h.state.canUse(HelperId.twoAnswers), isFalse);

      h.repo.roomResult = Right(room(status: 'playing'));
      h.repo.gameResult = Right(game(active: activeJson()));
      expect(await h.cubit.resume(), isTrue);
      await h.settle();
      expect(h.repo.calls, contains('resumeRoom'));
      expect(h.state.isPaused, isFalse);
      expect(h.state.canReveal, isTrue);
    });

    test('«كمّلها أوفلاين» gives the game to open and leaves the room', () async {
      await h.joinPlaying(game(paused: true));
      expect(await h.cubit.continueOffline(), 'g1');
      expect(h.state.left, isTrue);
      expect(h.timers.every((t) => t.cancelled), isTrue);
    });

    test('a failed «كمّلها أوفلاين» stays in the room', () async {
      await h.joinPlaying(game(paused: true));
      h.repo.offlineResult = const Left(NetworkFailure());
      expect(await h.cubit.continueOffline(), isNull);
      expect(h.state.left, isFalse);
      expect(h.state.action.failure, isNotNull);
    });

    test('a new room code moves to its channel', () async {
      await h.joinPlaying(game(owner: false));
      h.repo.heartbeatResult = Right(room(status: 'playing', owner: false, code: ''));
      h.heartbeat.fire();
      await h.settle();
      expect(h.repo.calls.where((c) => c.startsWith('watch')), ['watch:482917'], reason: 'no code, no new channel');
      h.repo.heartbeatResult = Right(room(status: 'playing', owner: false, code: '900000'));
      h.heartbeat.fire();
      await h.settle();
      expect(h.repo.calls, contains('watch:900000'));
    });
  });

  group('moves', () {
    setUp(() async {
      await h.joinPlaying(game());
      h.repo.calls.clear();
    });

    test('a move applies the game the server returns', () async {
      h.repo.moveResult = Right(game(active: activeJson()));
      expect(await h.cubit.pickCell(2), isTrue);
      expect(h.repo.calls, ['pickCell:2']);
      expect(h.state.active?.slot, 2);
      expect(h.state.action.success, isTrue);
    });

    test('a refused move keeps the game and shows the error', () async {
      final before = h.state.game;
      h.repo.moveResult = Left(forbidden);
      expect(await h.cubit.showAnswer(), isFalse);
      expect(h.state.action.failure, forbidden);
      expect(h.state.game, before);
    });

    test('each move calls its RPC', () async {
      await h.cubit.useHelper(HelperId.benchPlayer, targetUserId: 'u3');
      await h.cubit.openCallFriend();
      await h.cubit.openCallFriend(open: false);
      await h.cubit.endCallFriend();
      await h.cubit.backToBoard();
      await h.cubit.showAnswer();
      await h.cubit.backToQuestion();
      await h.cubit.judge(null);
      await h.cubit.judge(TeamSide.b);
      await h.cubit.adjustScore(TeamSide.a, -1);
      await h.cubit.finish();
      await h.cubit.updateSetup(const UpdateRoomRequest(team1Name: 'الأسود'));
      await h.cubit.moveMember('u2', TeamSide.b);
      await h.cubit.pickTeam(TeamSide.b);
      await h.cubit.swap('u2', 'u3');
      await h.cubit.shuffle();
      expect(h.repo.calls, [
        'useHelper:benchPlayer:u3',
        'openCallFriend',
        'closeCallFriend',
        'endCallFriend',
        'returnToBoard',
        'revealAnswer:true',
        'revealAnswer:false',
        'judge:null',
        'judge:b',
        'adjustScore:a:-1',
        'finishRoom',
        'updateRoom:الأسود',
        'setMemberTeam:u2:b',
        'pickTeam:b',
        'swapMembers:u2:u3',
        'shuffleTeams',
      ]);
    });

    test('starting fetches the game', () async {
      await h.cubit.start();
      await h.settle();
      expect(h.repo.calls.last, 'getRoomGame');
    });
  });

  group('play again', () {
    test('the owner goes back to the lobby: the old game is cleared, a new code is followed', () async {
      await h.joinPlaying(game(status: 'finished'));
      expect(h.state.isFinished, isTrue);
      expect(h.state.canReplay, isTrue);
      expect(await h.cubit.replay(), isTrue);
      expect(h.state.isWaiting, isTrue);
      expect(h.state.game.data, isNull);
      expect(h.repo.calls.last, 'watch:111111');
    });

    test('the players follow, from the finished screen', () async {
      await h.joinPlaying(game(status: 'finished', owner: false));
      h.repo.roomResult = Right(room(owner: false));
      await h.signal(RoomEvent.replay);
      expect(h.state.isWaiting, isTrue);
      expect(h.state.game.data, isNull);
    });

    test('a player who missed the end finds the lobby too', () async {
      await h.joinPlaying(game(owner: false));
      h.repo.gameResult = Left(notFound);
      h.repo.roomResult = Right(room(owner: false));
      await h.cubit.refresh();
      expect(h.state.isWaiting, isTrue);
      expect(h.state.removed, isFalse);
    });
  });

  group('leaving', () {
    test('stops listening and the timers', () async {
      await h.cubit.join('482917');
      expect(await h.cubit.leave(), isTrue);
      expect(h.state.left, isTrue);
      expect(h.timers.every((t) => t.cancelled), isTrue);
      expect(h.repo.signals.hasListener, isFalse);
    });

    test('a failed leave stays in the room and keeps its heartbeat', () async {
      await h.cubit.join('482917');
      h.repo.leaveResult = const Left(NetworkFailure());
      expect(await h.cubit.leave(), isFalse);
      expect(h.state.left, isFalse);
      expect(h.heartbeat.isActive, isTrue);
    });

    test('closing the cubit stops everything too', () async {
      await h.cubit.join('482917');
      await h.cubit.close();
      expect(h.timers.every((t) => t.cancelled), isTrue);
      expect(h.repo.signals.hasListener, isFalse);
    });
  });
}
