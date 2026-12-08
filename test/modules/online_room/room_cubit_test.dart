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

/// Device time when payloads "arrive", and the server time they carry.
final deviceT0 = DateTime.utc(2026, 12, 8, 10);
final serverT0 = DateTime.utc(2026, 12, 8, 10, 0, 5); // server 5s ahead

Map<String, dynamic> memberJson(String id, String team, {bool captain = false, bool owner = false}) => {
      'user_id': id,
      'first_name': 'لاعب',
      'last_name': id,
      'team': team,
      'is_captain': captain,
      'is_owner': owner,
      'connected': true,
      'joined_at': '2026-12-08T09:55:00Z',
    };

Room room({String status = 'waiting', bool owner = true}) => Room.fromJson({
      'id': 'r1',
      'code': 'HT-4821',
      'status': status,
      'owner_id': 'u1',
      'is_owner': owner,
      'my_team': 'team1',
      'reveal_seconds': 90,
      'name': 'سهرة',
      'team1_name': 'الأسود',
      'team2_name': 'النسور',
      'category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
      'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
      'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
      'game_id': status == 'waiting' ? null : 'g1',
      'started_at': status == 'waiting' ? null : '2026-12-08T09:58:00Z',
      'members': [
        memberJson('u1', 'team1', captain: true, owner: true),
        memberJson('u2', 'team1'),
        memberJson('u3', 'team2', captain: true),
      ],
    });

/// An open question on slot 2, revealed due [dueIn] after the server time.
Map<String, dynamic> activeJson({Duration dueIn = const Duration(seconds: 60), bool revealed = false}) => {
      'slot': 2,
      'category_id': 'c0',
      'value': 400,
      'asking_team': 'team1',
      'answering_team': 'team1',
      'ambush_by': null,
      'bounced_back': false,
      'two_answers_team': null,
      'benched_user_id': null,
      'opened_at': serverT0.subtract(const Duration(seconds: 30)).toIso8601String(),
      'reveal_due_at': serverT0.add(dueIn).toIso8601String(),
      'call_friend_until': null,
      'revealed_at': revealed ? serverT0.toIso8601String() : null,
      'is_benched': false,
      'question': {'question_text': 'مين؟'},
      'sent': {'team1': revealed, 'team2': revealed},
      'my_answers': revealed ? ['القاهرة'] : null,
      'reveal': revealed ? {'answer_text': 'القاهرة', 'team1_answers': ['القاهرة'], 'team2_answers': null} : null,
    };

RoomGame game({
  Map<String, dynamic>? active,
  String turn = 'team1',
  List<String> waitingFor = const [],
  String status = 'playing',
}) =>
    RoomGame.fromJson(
      {
        'server_now': serverT0.toIso8601String(),
        'room': {
          ...{
            'id': 'r1',
            'code': 'HT-4821',
            'status': status,
            'owner_id': 'u1',
            'is_owner': true,
            'my_team': 'team1',
            'reveal_seconds': 90,
            'game_id': 'g1',
            'members': [
              memberJson('u1', 'team1', captain: true, owner: true),
              memberJson('u2', 'team1'),
              memberJson('u3', 'team2', captain: true),
            ],
          },
        },
        'waiting_for': waitingFor,
        'game': {
          'id': 'g1',
          'team1_score': 0,
          'team2_score': 0,
          'turn': turn,
          'status': status == 'finished' ? 'finished' : 'active',
          'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
          'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
          'team1_used_helpers': <String>[],
          'team2_used_helpers': <String>[],
        },
        'categories': const [],
        'cells': [
          {'slot': 2, 'category_id': 'c0', 'value': 400, 'answered_by': null, 'closed': false},
        ],
        'active': active,
      },
      receivedAt: deviceT0,
    );

// ---------------------------------------------------------------- fakes

final forbidden = BackendFailure(BackendError.forbidden);

class FakeRoomRepo implements RoomRepo {
  final signals = StreamController<RoomSignal>.broadcast();
  final calls = <String>[];

  Either<Failure, Room> joinResult = Right(room());
  Either<Failure, Room> roomResult = Right(room());
  Either<Failure, Room> heartbeatResult = Right(room());
  Either<Failure, RoomGame> gameResult = Right(game());
  Either<Failure, RoomGame> moveResult = Right(game());
  Either<Failure, RoomGame> revealResult = Right(game(active: activeJson(revealed: true)));

  /// When set, getRoom waits for it (to test calls folding into one).
  Completer<void>? gate;

  int count(String name) => calls.where((c) => c == name).length;

  @override
  Future<Either<Failure, Room>> createRoom(CreateRoomRequest request) async {
    calls.add('createRoom');
    return joinResult;
  }

  @override
  Future<Either<Failure, Room>> joinRoom(String code, TeamSide team) async {
    calls.add('joinRoom');
    return joinResult;
  }

  @override
  Future<Either<Failure, Room>> heartbeat(String roomId) async {
    calls.add('heartbeat');
    return heartbeatResult;
  }

  @override
  Future<Either<Failure, Room>> getRoom(String roomId) async {
    calls.add('getRoom');
    if (gate != null) await gate!.future;
    return roomResult;
  }

  @override
  Future<Either<Failure, Room>> setMemberTeam(String roomId, String userId, TeamSide team) async {
    calls.add('setMemberTeam');
    return roomResult;
  }

  @override
  Future<Either<Failure, Room>> setCaptain(String roomId, String userId) async {
    calls.add('setCaptain');
    return roomResult;
  }

  @override
  Future<Either<Failure, Unit>> leaveRoom(String roomId) async {
    calls.add('leaveRoom');
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Room>> startRoom(String roomId) async {
    calls.add('startRoom');
    return Right(room(status: 'playing'));
  }

  @override
  Future<Either<Failure, RoomGame>> getRoomGame(String roomId) async {
    calls.add('getRoomGame');
    return gameResult;
  }

  @override
  Future<Either<Failure, RoomGame>> pickCell(String roomId, int slot) async {
    calls.add('pickCell:$slot');
    return moveResult;
  }

  @override
  Future<Either<Failure, RoomGame>> useHelper(String roomId, HelperId helper, {String? targetUserId}) async {
    calls.add('useHelper:${helper.name}:$targetUserId');
    return moveResult;
  }

  @override
  Future<Either<Failure, RoomGame>> submitAnswer(String roomId, List<String> answers) async {
    calls.add('submitAnswer:${answers.join('|')}');
    return moveResult;
  }

  @override
  Future<Either<Failure, RoomGame>> revealIfDue(String roomId) async {
    calls.add('revealIfDue');
    return revealResult;
  }

  @override
  Future<Either<Failure, RoomGame>> judge(String roomId, TeamSide? winner) async {
    calls.add('judge:${winner?.name}');
    return moveResult;
  }

  @override
  Future<Either<Failure, RoomGame>> adjustScore(String roomId, TeamSide team, int steps) async {
    calls.add('adjustScore:${team.name}:$steps');
    return moveResult;
  }

  @override
  Future<Either<Failure, RoomGame>> finishRoom(String roomId) async {
    calls.add('finishRoom');
    return moveResult;
  }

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

  FakeTimer get heartbeat => timers.firstWhere((t) => t.every == const Duration(seconds: 10));
  FakeTimer get ticker => timers.firstWhere((t) => t.every == const Duration(seconds: 1));

  /// Lets queued futures and stream events run.
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  /// Joins a room that is already playing [g].
  Future<void> joinPlaying(RoomGame g) async {
    repo.roomResult = Right(room(status: 'playing'));
    repo.gameResult = Right(g);
    await cubit.join('HT-4821', TeamSide.a);
  }
}

void main() {
  late Harness h;

  setUp(() => h = Harness());
  tearDown(() => h.cubit.close());

  group('entering', () {
    test('join fetches the lobby, listens to the room and starts the timers', () async {
      expect(await h.cubit.join('ht-4821', TeamSide.a), isTrue);

      expect(h.repo.calls, ['joinRoom', 'watch:HT-4821', 'getRoom']);
      expect(h.cubit.state.myUserId, 'u1');
      expect(h.cubit.state.isWaiting, isTrue);
      expect(h.cubit.state.action.success, isTrue);
      expect(h.timers.map((t) => t.every), containsAll([const Duration(seconds: 10), const Duration(seconds: 1)]));
    });

    test('a failed join shows the error and listens to nothing', () async {
      h.repo.joinResult = Left(BackendFailure(BackendError.roomFull));

      expect(await h.cubit.join('HT-4821', TeamSide.b), isFalse);

      expect(h.cubit.state.action.failure, BackendFailure(BackendError.roomFull));
      expect(h.repo.calls, ['joinRoom']);
      expect(h.timers, isEmpty);
    });

    test('create enters the new room the same way', () async {
      await h.cubit.create(const CreateRoomRequest(
        categoryIds: ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
        name: 'سهرة',
        team1Name: 'الأسود',
        team2Name: 'النسور',
        team1Helpers: ['callFriend', 'ambush', 'twoAnswers'],
        team2Helpers: ['benchPlayer', 'bounceBack', 'callFriend'],
        ownerTeam: TeamSide.a,
      ));
      expect(h.repo.calls, ['createRoom', 'watch:HT-4821', 'getRoom']);
      expect(h.cubit.state.amOwner, isTrue);
    });

    test('a room already playing goes straight to its game', () async {
      await h.joinPlaying(game());
      expect(h.repo.calls, ['joinRoom', 'watch:HT-4821', 'getRoom', 'getRoomGame']);
      expect(h.cubit.state.isPlaying, isTrue);
      expect(h.cubit.state.game.data, isNotNull);
    });
  });

  group('live signals', () {
    setUp(() async => h.cubit.join('HT-4821', TeamSide.a));

    test('every change refetches the state', () async {
      h.repo.signals.add(const RoomChanged(RoomEvent.joined));
      await h.settle();
      expect(h.repo.count('getRoom'), 2);
    });

    test('online refetches (events sent while offline are lost); offline only marks it', () async {
      h.repo.signals.add(const RoomOffline());
      await h.settle();
      expect(h.cubit.state.online, isFalse);
      expect(h.repo.count('getRoom'), 1);

      h.repo.signals.add(const RoomOnline());
      await h.settle();
      expect(h.cubit.state.online, isTrue);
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
      h.repo.signals.add(const RoomChanged(RoomEvent.started));
      await h.settle();
      await h.settle();
      expect(h.repo.count('getRoomGame'), 1);
      expect(h.cubit.state.isPlaying, isTrue);
    });
  });

  group('heartbeat', () {
    setUp(() async => h.cubit.join('HT-4821', TeamSide.a));

    test('is sent on every beat and refreshes the members', () async {
      h.heartbeat.fire();
      await h.settle();
      expect(h.repo.count('heartbeat'), 1);
    });

    test('notices a start whose signal was missed', () async {
      h.repo.heartbeatResult = Right(room(status: 'playing'));
      h.repo.roomResult = Right(room(status: 'playing'));
      h.heartbeat.fire();
      await h.settle();
      await h.settle();
      expect(h.repo.count('getRoomGame'), 1);
      expect(h.cubit.state.game.data, isNotNull);
    });

    test('a failed beat keeps the room as it was', () async {
      h.repo.heartbeatResult = const Left(NetworkFailure());
      final before = h.cubit.state;
      h.heartbeat.fire();
      await h.settle();
      expect(h.cubit.state, before);
    });
  });

  group('who may do what', () {
    test('my captain on my turn may pick a cell', () async {
      await h.joinPlaying(game());
      final s = h.cubit.state;
      expect(s.amCaptain, isTrue);
      expect(s.isMyTurn, isTrue);
      expect(s.canPickCell, isTrue);
      expect(s.canUseHelper, isFalse, reason: 'no open question');
      expect(s.canJudge, isFalse);
    });

    test('nobody picks while a player is reconnecting', () async {
      await h.joinPlaying(game(waitingFor: ['u3']));
      expect(h.cubit.state.canPickCell, isFalse);
    });

    test('not on the other team\'s turn', () async {
      await h.joinPlaying(game(turn: 'team2'));
      expect(h.cubit.state.canPickCell, isFalse);
    });

    test('an open question: helpers and answers, then judging after the reveal', () async {
      await h.joinPlaying(game(active: activeJson()));
      expect(h.cubit.state.canUseHelper, isTrue);
      expect(h.cubit.state.canAnswer, isTrue);
      expect(h.cubit.state.canJudge, isFalse);

      h.repo.gameResult = Right(game(active: activeJson(revealed: true)));
      await h.cubit.refresh();
      expect(h.cubit.state.canAnswer, isFalse);
      expect(h.cubit.state.canUseHelper, isFalse);
      expect(h.cubit.state.canJudge, isTrue);
    });
  });

  group('countdowns and the reveal', () {
    test('count from the server clock', () async {
      await h.joinPlaying(game(active: activeJson(dueIn: const Duration(seconds: 60))));
      expect(h.cubit.state.revealIn, const Duration(seconds: 60));

      h.now = deviceT0.add(const Duration(seconds: 25));
      h.ticker.fire();
      expect(h.cubit.state.revealIn, const Duration(seconds: 35));
      expect(h.repo.count('revealIfDue'), 0);
    });

    test('at zero the server is asked to reveal, once', () async {
      await h.joinPlaying(game(active: activeJson(dueIn: const Duration(seconds: 10))));
      h.repo.revealResult = const Left(NetworkFailure());
      h.repo.calls.clear();

      h.now = deviceT0.add(const Duration(seconds: 11));
      h.ticker.fire();
      expect(h.cubit.state.revealIn, Duration.zero);
      await h.settle();
      expect(h.repo.count('revealIfDue'), 1);

      // It failed, so the next tick asks again; once it works, the question is revealed.
      h.repo.revealResult = Right(game(active: activeJson(revealed: true)));
      h.ticker.fire();
      await h.settle();
      h.ticker.fire();
      await h.settle();
      expect(h.repo.count('revealIfDue'), 2);
      expect(h.cubit.state.active?.isRevealed, isTrue);
    });

    test('no question, no countdown', () async {
      await h.joinPlaying(game());
      h.ticker.fire();
      expect(h.cubit.state.revealIn, Duration.zero);
      expect(h.repo.count('revealIfDue'), 0);
    });
  });

  group('moves', () {
    setUp(() async => h.joinPlaying(game()));

    test('a move applies the game the server returns', () async {
      h.repo.moveResult = Right(game(active: activeJson()));
      expect(await h.cubit.pickCell(2), isTrue);
      expect(h.repo.calls.last, 'pickCell:2');
      expect(h.cubit.state.active?.slot, 2);
      expect(h.cubit.state.action.success, isTrue);
    });

    test('a refused move keeps the game and shows the error', () async {
      final before = h.cubit.state.game;
      h.repo.moveResult = Left(forbidden);
      expect(await h.cubit.submitAnswer(['القاهرة']), isFalse);
      expect(h.cubit.state.action.failure, forbidden);
      expect(h.cubit.state.game, before);
    });

    test('each move calls its RPC', () async {
      await h.cubit.useHelper(HelperId.benchPlayer, targetUserId: 'u3');
      await h.cubit.submitAnswer(['أ', 'ب']);
      await h.cubit.judge(null);
      await h.cubit.judge(TeamSide.b);
      await h.cubit.adjustScore(TeamSide.a, -1);
      await h.cubit.finish();
      await h.cubit.moveMember('u2', TeamSide.b);
      await h.cubit.makeCaptain('u2');
      expect(
        h.repo.calls.skip(4),
        [
          'useHelper:benchPlayer:u3',
          'submitAnswer:أ|ب',
          'judge:null',
          'judge:b',
          'adjustScore:a:-1',
          'finishRoom',
          'setMemberTeam',
          'setCaptain',
        ],
      );
    });

    test('starting fetches the game', () async {
      await h.cubit.start();
      await h.settle();
      expect(h.repo.calls.last, 'getRoomGame');
    });
  });

  group('leaving', () {
    test('stops listening and the timers', () async {
      await h.cubit.join('HT-4821', TeamSide.a);
      expect(await h.cubit.leave(), isTrue);
      expect(h.cubit.state.left, isTrue);
      expect(h.timers.every((t) => t.cancelled), isTrue);
      expect(h.repo.signals.hasListener, isFalse);
    });

    test('closing the cubit stops everything too', () async {
      await h.cubit.join('HT-4821', TeamSide.a);
      await h.cubit.close();
      expect(h.timers.every((t) => t.cancelled), isTrue);
      expect(h.repo.signals.hasListener, isFalse);
    });
  });
}
