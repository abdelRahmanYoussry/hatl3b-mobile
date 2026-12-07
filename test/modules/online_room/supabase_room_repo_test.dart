import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/realtime_signal.dart';
import 'package:hatl3ab/modules/game/models/game_status.dart';
import 'package:hatl3ab/modules/online_room/models/room.dart';
import 'package:hatl3ab/modules/online_room/models/room_game.dart';
import 'package:hatl3ab/modules/online_room/models/room_requests.dart';
import 'package:hatl3ab/modules/online_room/models/room_signal.dart';
import 'package:hatl3ab/modules/online_room/repo/supabase_room_repo.dart';
import 'package:supabase/supabase.dart';

import '../../core/remote/fake_supabase_gateway.dart';

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

Map<String, dynamic> member(String id, String team, {bool captain = false, bool owner = false, bool connected = true}) =>
    {
      'user_id': id,
      'first_name': 'لاعب',
      'last_name': id,
      'team': team,
      'is_captain': captain,
      'is_owner': owner,
      'connected': connected,
      'joined_at': '2026-12-07T20:00:00Z',
    };

Map<String, dynamic> roomJson({String status = 'waiting', List<Map<String, dynamic>>? members}) => {
      'id': 'r1',
      'code': 'HT-4821',
      'status': status,
      'owner_id': 'u1',
      'is_owner': true,
      'my_team': 'team1',
      'reveal_seconds': 90,
      'name': 'سهرة',
      'team1_name': 'الأسود',
      'team2_name': 'النسور',
      'category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
      'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
      'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
      'game_id': status == 'waiting' ? null : 'g1',
      'started_at': status == 'waiting' ? null : '2026-12-07T20:05:00Z',
      'members': members ??
          [
            member('u1', 'team1', captain: true, owner: true),
            member('u2', 'team1'),
            member('u3', 'team2', captain: true, connected: false),
          ],
    };

Map<String, dynamic> gameJson({Map<String, dynamic>? active, String status = 'active', String? winner}) => {
      'server_now': '2026-12-07T20:10:00Z',
      'room': roomJson(status: 'playing'),
      'waiting_for': ['u3'],
      'game': {
        'id': 'g1',
        'name': 'سهرة',
        'team1_name': 'الأسود',
        'team2_name': 'النسور',
        'team1_score': 400,
        'team2_score': -200,
        'turn': 'team2',
        'status': status,
        'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
        'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
        'team1_used_helpers': ['ambush'],
        'team2_used_helpers': <String>[],
        'pending_ambush': null,
        'winner': winner,
      },
      'categories': [
        {'position': 0, 'id': 'c0', 'name_ar': 'تاريخ', 'name_franco': 'Tare5', 'image_path': 'sheet/c0.png', 'mode': 'standard'},
      ],
      'cells': [
        {'slot': 0, 'category_id': 'c0', 'value': 200, 'answered_by': 'team1', 'closed': true},
        {'slot': 1, 'category_id': 'c0', 'value': 200, 'answered_by': 'nobody', 'closed': true},
        {'slot': 2, 'category_id': 'c0', 'value': 400, 'answered_by': null, 'closed': false},
      ],
      'active': active,
    };

Map<String, dynamic> activeJson({bool benched = false, bool revealed = false, bool bounced = false}) => {
      'slot': 2,
      'category_id': 'c0',
      'value': 400,
      'asking_team': 'team2',
      'answering_team': bounced ? 'team1' : 'team2',
      'ambush_by': null,
      'bounced_back': bounced,
      'two_answers_team': 'team1',
      'benched_user_id': benched ? 'u1' : 'u9',
      'opened_at': '2026-12-07T20:09:30Z',
      'reveal_due_at': '2026-12-07T20:11:00Z',
      'call_friend_until': null,
      'revealed_at': revealed ? '2026-12-07T20:10:00Z' : null,
      'is_benched': benched,
      'question': benched
          ? null
          : {'question_text': 'مين؟', 'question_text_franco': 'Meen?', 'question_media_type': 'image', 'question_media_path': 'sheet/q.png'},
      'sent': {'team1': true, 'team2': revealed},
      'my_answers': ['القاهرة'],
      'reveal': revealed
          ? {
              'answer_text': 'القاهرة',
              'answer_text_franco': 'El Qahera',
              'answer_media_type': 'audio',
              'answer_media_path': 'sheet/a.mp3',
              'team1_answers': ['القاهرة', 'الجيزة'],
              'team2_answers': null,
            }
          : null,
    };

void main() {
  late FakeSupabaseGateway gateway;
  late SupabaseRoomRepo repo;
  // The device clock is 2 seconds behind the server.
  final deviceNow = DateTime.utc(2026, 12, 7, 20, 9, 58);

  setUp(() {
    gateway = FakeSupabaseGateway()..userId = 'u1';
    repo = SupabaseRoomRepo(gateway: gateway, clock: () => deviceNow);
  });

  group('lobby', () {
    test('createRoom sends the request and parses the room', () async {
      gateway.rpcResults['create_room'] = roomJson();
      final room = valueOf(await repo.createRoom(const CreateRoomRequest(
        categoryIds: ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
        name: ' سهرة ',
        team1Name: 'الأسود',
        team2Name: 'النسور',
        team1Helpers: ['callFriend', 'ambush', 'twoAnswers'],
        team2Helpers: ['benchPlayer', 'bounceBack', 'callFriend'],
        ownerTeam: TeamSide.b,
      )));

      expect(gateway.lastRpcParams, {
        'p_category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
        'p_name': 'سهرة',
        'p_team1_name': 'الأسود',
        'p_team2_name': 'النسور',
        'p_team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
        'p_team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
        'p_team': 'team2',
      });
      expect(room.code, 'HT-4821');
      expect(room.status, RoomStatus.waiting);
      expect(room.isOwner, isTrue);
      expect(room.myTeam, TeamSide.a);
      expect(room.revealSeconds, 90);
      expect(room.gameId, isNull);
      expect(room.members.map((m) => m.userId), ['u1', 'u2', 'u3']);
      expect(room.captainOf(TeamSide.b)?.userId, 'u3');
      expect(room.member('u3')?.connected, isFalse);
      expect(room.member('u2')?.displayName, 'لاعب u2');
      expect(room.canStart, isTrue);
    });

    test('canStart needs a player in each team, the owner and the lobby', () {
      final oneTeam = Room.fromJson(roomJson(members: [member('u1', 'team1', captain: true, owner: true)]));
      expect(oneTeam.canStart, isFalse);
      expect(Room.fromJson(roomJson(status: 'playing')).canStart, isFalse);
      expect(Room.fromJson({...roomJson(), 'is_owner': false}).canStart, isFalse);
    });

    test('joinRoom normalizes the code', () async {
      gateway.rpcResults['join_room'] = roomJson();
      await repo.joinRoom(' ht-4821 ', TeamSide.b);
      expect(gateway.lastRpcParams, {'p_code': 'HT-4821', 'p_team': 'team2'});
    });

    test('lobby calls send the right params', () async {
      for (final name in ['room_heartbeat', 'get_room', 'set_member_team', 'set_captain', 'start_room']) {
        gateway.rpcResults[name] = roomJson();
      }
      await repo.heartbeat('r1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
      await repo.setMemberTeam('r1', 'u2', TeamSide.b);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_user_id': 'u2', 'p_team': 'team2'});
      await repo.setCaptain('r1', 'u2');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_user_id': 'u2'});
      expect(valueOf(await repo.leaveRoom('r1')), unit);
      await repo.startRoom('r1');
      expect(gateway.calls, [
        'rpc:room_heartbeat',
        'rpc:set_member_team',
        'rpc:set_captain',
        'rpc:leave_room',
        'rpc:start_room',
      ]);
    });

    test('room errors keep their meaning', () async {
      gateway.nextError = const PostgrestException(message: 'team_full', code: 'P0001');
      expect(errorOf(await repo.joinRoom('HT-1', TeamSide.a)), BackendError.teamFull);
      gateway.nextError = const PostgrestException(message: 'room_teams_incomplete', code: 'P0001');
      expect(errorOf(await repo.startRoom('r1')), BackendError.roomTeamsIncomplete);
    });
  });

  group('play', () {
    test('the board: scores, turn, helpers, cells, waiting players, no open question', () async {
      gateway.rpcResults['get_room_game'] = gameJson();
      final game = valueOf(await repo.getRoomGame('r1'));

      expect(game.game.team1Score, 400);
      expect(game.game.scoreOf(TeamSide.b), -200);
      expect(game.game.turn, TeamSide.b);
      expect(game.game.status, GameStatus.inProgress);
      expect(game.game.helpersLeft(TeamSide.a), ['callFriend', 'twoAnswers']);
      expect(game.game.winner, isNull);
      expect(game.categories.single.name.pick(franco: true), 'Tare5');
      expect(game.categories.single.imageUrl, 'https://storage.test/public/category-images/sheet/c0.png');
      expect([for (final c in game.cells) (c.isClosed, c.awardedTo)], [
        (true, TeamSide.a),
        (true, null),
        (false, null),
      ]);
      expect(game.waitingMembers.map((m) => m.userId), ['u3']);
      expect(game.active, isNull);
      expect(gateway.calls, ['rpc:get_room_game'], reason: 'nothing to sign on the board');
    });

    test('the open question: text, media, timers on the server clock', () async {
      gateway.rpcResults['pick_cell'] = gameJson(active: activeJson());
      gateway.storageObjects.add('question-media/sheet/q.png');

      final game = valueOf(await repo.pickCell('r1', 2));
      final q = game.active!;

      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_slot': 2});
      expect(q.question?.text, 'مين؟');
      expect(q.question?.textFor(franco: true), 'Meen?');
      expect(q.question?.image, 'https://storage.test/signed/question-media/sheet/q.png?ttl=3600');
      expect(q.askingTeam, TeamSide.b);
      expect(q.sentBy(TeamSide.a), isTrue);
      expect(q.myAnswers, ['القاهرة']);
      expect(q.answersAllowed(TeamSide.a), 2);
      expect(q.answersAllowed(TeamSide.b), 1);
      expect(q.canAnswer(TeamSide.a), isFalse, reason: 'team 1 already sent');
      expect(q.canAnswer(TeamSide.b), isTrue);
      expect(q.isRevealed, isFalse);

      expect(game.clockOffset, const Duration(seconds: 2));
      expect(q.revealIn(game.serverTime(deviceNow)), const Duration(minutes: 1));
      expect(q.revealIn(DateTime.utc(2026, 12, 7, 20, 12)), Duration.zero);
      expect(q.callFriendLeft(game.serverTime(deviceNow)), Duration.zero);
    });

    test('media is signed once per path', () async {
      gateway.rpcResults['get_room_game'] = gameJson(active: activeJson());
      gateway.storageObjects.add('question-media/sheet/q.png');
      await repo.getRoomGame('r1');
      await repo.getRoomGame('r1');
      expect(gateway.calls.where((c) => c.startsWith('sign:')), ['sign:question-media']);
    });

    test('a refused path is asked again on the next state', () async {
      gateway.rpcResults['get_room_game'] = gameJson(active: activeJson());
      final first = valueOf(await repo.getRoomGame('r1'));
      expect(first.active?.question?.image, isNull, reason: 'not readable yet');
      gateway.storageObjects.add('question-media/sheet/q.png');
      final second = valueOf(await repo.getRoomGame('r1'));
      expect(second.active?.question?.image, isNotNull);
    });

    test('the benched player gets no question', () async {
      gateway.rpcResults['get_room_game'] = gameJson(active: activeJson(benched: true));
      final q = valueOf(await repo.getRoomGame('r1')).active!;
      expect(q.isBenched, isTrue);
      expect(q.question, isNull);
      expect(q.canAnswer(TeamSide.b), isFalse);
    });

    test('after bouncing back only the other team may answer', () {
      final q = RoomQuestion.fromJson(activeJson(bounced: true));
      expect(q.answeringTeam, TeamSide.a);
      expect(q.canAnswer(TeamSide.b), isFalse);
    });

    test('the reveal: the right answer with its media and both teams\' answers', () async {
      gateway.rpcResults['submit_answer'] = gameJson(active: activeJson(revealed: true));
      gateway.storageObjects.addAll(['question-media/sheet/q.png', 'question-media/sheet/a.mp3']);

      final q = valueOf(await repo.submitAnswer('r1', [' القاهرة ', 'الجيزة'])).active!;

      expect(gateway.lastRpcParams, {
        'p_room_id': 'r1',
        'p_answers': ['القاهرة', 'الجيزة'],
      });
      expect(q.isRevealed, isTrue);
      expect(q.reveal?.answer.text, 'القاهرة');
      expect(q.reveal?.answer.textFor(franco: true), 'El Qahera');
      expect(q.reveal?.answer.audio, 'https://storage.test/signed/question-media/sheet/a.mp3?ttl=3600');
      expect(q.reveal?.answersOf(TeamSide.a), ['القاهرة', 'الجيزة']);
      expect(q.reveal?.answersOf(TeamSide.b), isNull);
      expect(q.canAnswer(TeamSide.b), isFalse);
    });

    test('helpers, judge, score and finish send the right params', () async {
      for (final name in ['use_room_helper', 'reveal_if_due', 'judge', 'adjust_room_score', 'finish_room']) {
        gateway.rpcResults[name] = gameJson(status: 'finished', winner: 'team1');
      }
      await repo.useHelper('r1', HelperId.benchPlayer, targetUserId: 'u2');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_helper': 'benchPlayer', 'p_target_user': 'u2'});
      await repo.useHelper('r1', HelperId.callFriend);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_helper': 'callFriend', 'p_target_user': null});
      await repo.revealIfDue('r1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
      await repo.judge('r1', TeamSide.b);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_answered_by': 'team2'});
      await repo.judge('r1', null);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_answered_by': 'nobody'});
      await repo.adjustScore('r1', TeamSide.a, -1);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_team': 'team1', 'p_steps': -1});
      final game = valueOf(await repo.finishRoom('r1'));
      expect(game.game.status, GameStatus.finished);
      expect(game.game.winner, RoomWinner.team1);
    });

    test('play errors keep their meaning', () async {
      for (final error in [
        BackendError.roomWaiting,
        BackendError.questionOpen,
        BackendError.cellClosed,
        BackendError.answersClosed,
        BackendError.answerAlreadySent,
        BackendError.notRevealed,
        BackendError.invalidVerdict,
      ]) {
        gateway.nextError = PostgrestException(message: error.code, code: 'P0001');
        expect(errorOf(await repo.pickCell('r1', 0)), error);
      }
    });
  });

  group('watch', () {
    test('listens on room:<code> and turns channel signals into room signals', () async {
      final signals = <RoomSignal>[];
      final sub = repo.watch('HT-4821').listen(signals.add);

      expect(gateway.channelEvents, {'room:HT-4821': 'room_changed'});
      final channel = gateway.channels['room:HT-4821']!;
      channel
        ..add(const RealtimeSubscribed())
        ..add(const RealtimeBroadcast({'room_id': 'r1', 'event': 'question'}))
        ..add(const RealtimeBroadcast({'room_id': 'r1', 'event': 'something_new'}))
        ..add(const RealtimeDisconnected());
      await pumpEventQueue();

      expect(signals, [
        isA<RoomOnline>(),
        const RoomChanged(RoomEvent.question),
        const RoomChanged(RoomEvent.other),
        isA<RoomOffline>(),
      ]);

      await sub.cancel();
      expect(gateway.channels, isEmpty, reason: 'cancelling leaves the channel');
    });

    test('every server event name is known', () {
      const serverEvents = [
        'joined', 'members', 'started', 'question', 'helper', 'answered', 'revealed', 'judged', 'score', 'finished',
      ];
      for (final name in serverEvents) {
        expect(RoomEvent.fromName(name), isNot(RoomEvent.other), reason: name);
      }
      expect(RoomEvent.fromName('other'), RoomEvent.other);
    });
  });
}
