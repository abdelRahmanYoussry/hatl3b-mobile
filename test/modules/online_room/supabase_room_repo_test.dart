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

Map<String, dynamic> member(String id, String team, {bool owner = false, bool connected = true}) => {
  'user_id': id,
  'first_name': 'لاعب',
  'last_name': id,
  'team': team,
  'is_owner': owner,
  'connected': connected,
  'joined_at': '2026-12-07T20:00:00Z',
};

Map<String, dynamic> roomJson({String status = 'waiting', List<Map<String, dynamic>>? members}) => {
  'id': 'r1',
  'code': '482917',
  'status': status,
  'owner_id': 'u1',
  'is_owner': true,
  'my_team': 'team1',
  'paused': false,
  'name': 'سهرة',
  'team1_name': 'الأسود',
  'team2_name': 'النسور',
  'category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
  'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
  'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
  'game_id': status == 'waiting' ? null : 'g1',
  'started_at': status == 'waiting' ? null : '2026-12-07T20:05:00Z',
  'members':
      members ?? [member('u1', 'team1', owner: true), member('u2', 'team1'), member('u3', 'team2', connected: false)],
};

Map<String, dynamic> gameJson({Map<String, dynamic>? active, String status = 'active', String? winner}) => {
  'room': roomJson(status: 'playing'),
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
    {
      'position': 0,
      'id': 'c0',
      'name_ar': 'تاريخ',
      'name_franco': 'Tare5',
      'image_path': 'sheet/c0.png',
      'mode': 'standard',
    },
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
  'elapsed_seconds': 30,
  'call_friend_seconds': 20,
  'answer_shown': revealed,
  'is_benched': benched,
  'question': benched
      ? null
      : {
          'question_text': 'مين؟',
          'question_text_franco': 'Meen?',
          'question_media_type': 'image',
          'question_media_path': 'sheet/q.png',
        },
  'reveal': revealed
      ? {
          'answer_text': 'القاهرة',
          'answer_text_franco': 'El Qahera',
          'answer_media_type': 'audio',
          'answer_media_path': 'sheet/a.mp3',
        }
      : null,
};

void main() {
  late FakeSupabaseGateway gateway;
  late SupabaseRoomRepo repo;
  final deviceNow = DateTime.utc(2026, 12, 7, 20, 9, 58);

  setUp(() {
    gateway = FakeSupabaseGateway()..userId = 'u1';
    repo = SupabaseRoomRepo(gateway: gateway, clock: () => deviceNow);
  });

  group('lobby', () {
    test('createRoom sends the request and parses the room', () async {
      gateway.rpcResults['create_room'] = roomJson();
      final room = valueOf(
        await repo.createRoom(
          const CreateRoomRequest(categoryIds: ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'], name: ' سهرة '),
        ),
      );

      expect(gateway.lastRpcParams, {
        'p_category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
        'p_name': 'سهرة',
      });
      expect(room.code, '482917');
      expect(room.status, RoomStatus.waiting);
      expect(room.isOwner, isTrue);
      expect(room.myTeam, TeamSide.a);
      expect(room.paused, isFalse);
      expect(room.gameId, isNull);
      expect(room.members.map((m) => m.userId), ['u1', 'u2', 'u3']);
      expect(room.member('u3')?.connected, isFalse);
      expect(room.member('u2')?.displayName, 'لاعب u2');
      expect(room.canStart, isTrue);
    });

    test('updateRoom sends only what changed', () async {
      gateway.rpcResults['update_room'] = roomJson();
      await repo.updateRoom('r1', const UpdateRoomRequest(team1Name: ' الأسود ', team2Helpers: ['benchPlayer']));
      expect(gateway.lastRpcParams, {
        'p_room_id': 'r1',
        'p_team1_name': 'الأسود',
        'p_team2_name': null,
        'p_team1_helpers': null,
        'p_team2_helpers': ['benchPlayer'],
        'p_name': null,
        'p_category_ids': null,
      });
    });

    test('getMyRooms lists the rooms to come back to', () async {
      gateway.rpcResults['get_my_rooms'] = [roomJson(status: 'playing'), roomJson()];
      final rooms = valueOf(await repo.getMyRooms());
      expect(rooms.map((r) => r.status), [RoomStatus.playing, RoomStatus.waiting]);
    });

    test('canStart needs a player, a name and helpers in each team, the owner and the lobby', () {
      expect(Room.fromJson({...roomJson(), 'team2_name': null}).canStart, isFalse);
      expect(Room.fromJson({...roomJson(), 'team1_helpers': null}).canStart, isFalse);
      final oneTeam = Room.fromJson(roomJson(members: [member('u1', 'team1', owner: true)]));
      expect(oneTeam.canStart, isFalse);
      expect(Room.fromJson(roomJson(status: 'playing')).canStart, isFalse);
      expect(Room.fromJson({...roomJson(), 'is_owner': false}).canStart, isFalse);
    });

    test('joinRoom takes the code with spaces and Arabic digits', () async {
      gateway.rpcResults['join_room'] = roomJson();
      await repo.joinRoom(' ٤٨٢ 917 ');
      expect(gateway.lastRpcParams, {'p_code': '482917'});
    });

    test('lobby calls send the right params', () async {
      for (final name in [
        'room_heartbeat',
        'get_room',
        'set_member_team',
        'pick_team',
        'swap_members',
        'shuffle_teams',
        'resume_room',
        'start_room',
        'replay_room',
      ]) {
        gateway.rpcResults[name] = roomJson();
      }
      await repo.heartbeat('r1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
      await repo.setMemberTeam('r1', 'u2', TeamSide.b);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_user_id': 'u2', 'p_team': 'team2'});
      await repo.pickTeam('r1', TeamSide.a);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_team': 'team1'});
      await repo.swapMembers('r1', 'u2', 'u3');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_user1': 'u2', 'p_user2': 'u3'});
      await repo.shuffleTeams('r1');
      await repo.resumeRoom('r1');
      expect(valueOf(await repo.leaveRoom('r1')), unit);
      await repo.startRoom('r1');
      await repo.replayRoom('r1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
      expect(gateway.calls, [
        'rpc:room_heartbeat',
        'rpc:set_member_team',
        'rpc:pick_team',
        'rpc:swap_members',
        'rpc:shuffle_teams',
        'rpc:resume_room',
        'rpc:leave_room',
        'rpc:start_room',
        'rpc:replay_room',
      ]);
    });

    test('continueOffline returns the game to open', () async {
      gateway.rpcResults['continue_offline'] = {
        'game': {'id': 'g1'},
      };
      expect(valueOf(await repo.continueOffline('r1')), 'g1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
    });

    test('room errors keep their meaning', () async {
      gateway.nextError = const PostgrestException(message: 'room_ended', code: 'P0001');
      expect(errorOf(await repo.joinRoom('123456')), BackendError.roomEnded);
      gateway.nextError = const PostgrestException(message: 'room_teams_incomplete', code: 'P0001');
      expect(errorOf(await repo.startRoom('r1')), BackendError.roomTeamsIncomplete);
    });
  });

  group('play', () {
    test('the board: scores, turn, helpers, cells, no open question', () async {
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
      expect(
        [for (final c in game.cells) (c.isClosed, c.awardedTo)],
        [(true, TeamSide.a), (true, null), (false, null)],
      );
      expect(game.active, isNull);
      expect(gateway.calls, ['rpc:get_room_game'], reason: 'nothing to sign on the board');
    });

    test('the open question: text, media and timers', () async {
      gateway.rpcResults['pick_cell'] = gameJson(active: activeJson());
      gateway.storageObjects.add('question-media/sheet/q.png');

      final game = valueOf(await repo.pickCell('r1', 2));
      final q = game.active!;

      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_slot': 2});
      expect(q.question?.text, 'مين؟');
      expect(q.question?.textFor(franco: true), 'Meen?');
      expect(q.question?.image, 'https://storage.test/signed/question-media/sheet/q.png?ttl=3600');
      expect(q.askingTeam, TeamSide.b);
      expect(q.twoAnswersTeam, TeamSide.a);
      expect(q.isRevealed, isFalse);

      expect(game.receivedAt, deviceNow);
      expect(q.timersAfter(Duration.zero), (elapsed: 30, callFriend: 20));
      expect(q.timersAfter(const Duration(seconds: 5)), (elapsed: 30, callFriend: 15));
      expect(q.timersAfter(const Duration(seconds: 26)), (elapsed: 36, callFriend: 0));
      expect(q.timersAfter(const Duration(seconds: -3)), (elapsed: 30, callFriend: 20), reason: 'the clock moved back');
    });

    test('media is signed once per path', () async {
      gateway.rpcResults['get_room_game'] = gameJson(active: activeJson());
      gateway.storageObjects.add('question-media/sheet/q.png');
      await repo.getRoomGame('r1');
      await repo.getRoomGame('r1');
      expect(gateway.calls.where((c) => c.startsWith('sign:')), ['sign:question-media']);
    });

    test('the links fail: the question comes without its picture, and says so', () async {
      gateway.rpcResults['get_room_game'] = gameJson(active: activeJson());
      gateway.storageObjects.add('question-media/sheet/q.png');
      gateway.signError = Exception('SocketException');
      final first = valueOf(await repo.getRoomGame('r1'));
      expect(first.active?.question?.text, 'مين؟');
      expect(first.mediaPending, isTrue);
      gateway.signError = null;
      final second = valueOf(await repo.getRoomGame('r1'));
      expect(second.active?.question?.image, contains('q.png'));
      expect(second.mediaPending, isFalse);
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
    });

    test('bouncing back passes the question to the other team', () {
      final q = RoomQuestion.fromJson(activeJson(bounced: true));
      expect(q.bouncedBack, isTrue);
      expect(q.answeringTeam, TeamSide.a);
    });

    test('the reveal: the right answer with its media, then back to the question', () async {
      gateway.rpcResults['reveal_answer'] = gameJson(active: activeJson(revealed: true));
      gateway.storageObjects.addAll(['question-media/sheet/q.png', 'question-media/sheet/a.mp3']);

      final q = valueOf(await repo.revealAnswer('r1')).active!;

      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_shown': true});
      expect(q.isRevealed, isTrue);
      expect(q.answerShown, isTrue);
      expect(q.answer?.text, 'القاهرة');
      expect(q.answer?.textFor(franco: true), 'El Qahera');
      expect(q.answer?.audio, 'https://storage.test/signed/question-media/sheet/a.mp3?ttl=3600');

      await repo.revealAnswer('r1', shown: false);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_shown': false});
    });

    test('helpers, judge, score and finish send the right params', () async {
      for (final name in [
        'use_room_helper',
        'end_call_friend',
        'return_to_board',
        'judge',
        'adjust_room_score',
        'finish_room',
      ]) {
        gateway.rpcResults[name] = gameJson(status: 'finished', winner: 'team1');
      }
      await repo.useHelper('r1', HelperId.benchPlayer, targetUserId: 'u2');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_helper': 'benchPlayer', 'p_target_user': 'u2'});
      await repo.useHelper('r1', HelperId.callFriend);
      expect(gateway.lastRpcParams, {'p_room_id': 'r1', 'p_helper': 'callFriend', 'p_target_user': null});
      await repo.endCallFriend('r1');
      expect(gateway.lastRpcParams, {'p_room_id': 'r1'});
      await repo.returnToBoard('r1');
      expect(gateway.calls.last, 'rpc:return_to_board');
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
        BackendError.actingNotOnline,
        BackendError.roomNotFinished,
        BackendError.questionOpen,
        BackendError.cellClosed,
        BackendError.answersClosed,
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
      final sub = repo.watch('482917').listen(signals.add);

      expect(gateway.channelEvents, {'room:482917': 'room_changed'});
      final channel = gateway.channels['room:482917']!;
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
        'joined',
        'members',
        'setup',
        'started',
        'closed',
        'question',
        'helper',
        'board',
        'revealed',
        'judged',
        'score',
        'paused',
        'resumed',
        'finished',
        'replay',
      ];
      for (final name in serverEvents) {
        expect(RoomEvent.fromName(name), isNot(RoomEvent.other), reason: name);
      }
      expect(RoomEvent.fromName('other'), RoomEvent.other);
    });
  });
}
