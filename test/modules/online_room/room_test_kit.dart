// Shared setup for the online-room screen tests: a whole room and its game as
// the server sends them, and the room's page on a fake repo.
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/modules/online_room/bloc/room_cubit.dart';
import 'package:hatl3ab/modules/online_room/models/room.dart';
import 'package:hatl3ab/modules/online_room/models/room_game.dart';
import 'package:hatl3ab/modules/online_room/models/room_signal.dart';
import 'package:hatl3ab/modules/online_room/room_page.dart';

import '../home/home_test_kit.dart' show pumpScreen;
import 'room_cubit_test.dart' show FakeRoomRepo;

/// `u1` is this phone's player. The owner is أحمد (`u1` when [owner]).
typedef Seat = (String id, String name, String? team, bool connected);

const ownerSeat = ('u1', 'أحمد', 'team1', true);

/// Two in each team, one away.
const twoTeams = <Seat>[
  ownerSeat,
  ('u2', 'سارة', 'team1', true),
  ('u3', 'يوسف', 'team2', true),
  ('u4', 'نور', 'team2', false),
];

/// أحمد runs the room and this phone is يوسف's.
const asPlayer = <Seat>[('u9', 'أحمد', 'team1', true), ('u2', 'سارة', 'team1', true), ('u1', 'يوسف', 'team2', true)];

Map<String, dynamic> roomMap({
  String status = 'waiting',
  List<Seat> seats = twoTeams,
  bool paused = false,
  bool offline = false,
  bool named = true,
  bool closed = false,
  String? pausedReason,
}) {
  final ownerId = seats.firstWhere((s) => s.$2 == 'أحمد').$1;
  return {
    'id': 'r1',
    'code': '482917',
    'status': closed || offline ? 'finished' : status,
    'owner_id': ownerId,
    'is_owner': ownerId == 'u1',
    'my_team': seats.where((s) => s.$1 == 'u1').firstOrNull?.$3,
    'paused': paused,
    'paused_reason': paused ? pausedReason : null,
    'continued_offline': offline,
    'name': 'سهرة',
    'team1_name': named ? 'الأسود' : null,
    'team2_name': named ? 'النسور' : null,
    'category_ids': ['c0', 'c1', 'c2', 'c3', 'c4', 'c5'],
    'team1_helpers': named ? ['callFriend', 'ambush', 'twoAnswers'] : <String>[],
    'team2_helpers': named ? ['benchPlayer', 'bounceBack', 'callFriend'] : <String>[],
    'game_id': status == 'waiting' || closed ? null : 'g1',
    'members': [
      for (final (id, name, team, connected) in seats)
        {
          'user_id': id,
          'first_name': name,
          'last_name': 'علي',
          'team': team,
          'is_owner': id == ownerId,
          'connected': connected,
        },
    ],
  };
}

Room makeRoom({
  String status = 'waiting',
  List<Seat> seats = twoTeams,
  bool paused = false,
  bool offline = false,
  bool named = true,
  bool closed = false,
}) => Room.fromJson(
  roomMap(status: status, seats: seats, paused: paused, offline: offline, named: named, closed: closed),
);

/// A question open on slot 6 (the second category's first one).
Map<String, dynamic> questionMap({
  bool revealed = false,
  int? call,
  bool callWaiting = false,
  bool benched = false,
  String? benchedId,
  bool bounced = false,
  String? twoAnswers,
  String? ambushBy,
  int slot = 6,
}) => {
  'slot': slot,
  'category_id': 'c1',
  'value': 200,
  'asking_team': 'team1',
  'answering_team': 'team1',
  'bounced_back': bounced,
  'two_answers_team': twoAnswers,
  'ambush_by': ambushBy,
  'elapsed_seconds': 25,
  'call_friend_seconds': call,
  'call_friend_waiting': callWaiting,
  'answer_shown': revealed,
  'is_benched': benched,
  'benched_user_id': benchedId,
  'question': benched ? null : {'question_text': 'عاصمة مصر إيه؟'},
  'reveal': revealed ? {'answer_text': 'القاهرة'} : null,
};

/// The whole game: 36 cells, the first 6 already played.
RoomGame makeGame({
  List<Seat> seats = twoTeams,
  bool paused = false,
  String? pausedReason,
  bool finished = false,
  String turn = 'team1',
  Map<String, dynamic>? active,
  List<String> used1 = const ['ambush'],
  List<String> used2 = const [],
  String? pendingAmbush,
}) => RoomGame.fromJson({
  'room': roomMap(status: finished ? 'finished' : 'playing', seats: seats, paused: paused, pausedReason: pausedReason),
  'game': {
    'id': 'g1',
    'name': 'سهرة',
    'team1_name': 'الأسود',
    'team2_name': 'النسور',
    'team1_score': 1200,
    'team2_score': 800,
    'turn': turn,
    'status': finished ? 'finished' : 'active',
    'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'],
    'team2_helpers': ['benchPlayer', 'bounceBack', 'callFriend'],
    'team1_used_helpers': used1,
    'team2_used_helpers': used2,
    'pending_ambush': pendingAmbush,
    'winner': finished ? 'team1' : null,
  },
  'categories': [
    for (final (i, name) in ['كورة', 'جغرافيا', 'أفلام', 'أغاني', 'تاريخ', 'أكل'].indexed)
      {'id': 'c$i', 'name_ar': name, 'name_franco': 'Cat $i', 'mode': 'standard'},
  ],
  'cells': [
    for (var slot = 0; slot < 36; slot++)
      {
        'slot': slot,
        'category_id': 'c${slot ~/ 6}',
        'value': const [200, 200, 400, 400, 600, 600][slot % 6],
        'answered_by': slot < 6 ? 'team1' : null,
        'closed': slot < 6,
      },
  ],
  'active': active,
}, receivedAt: DateTime.now());

/// The room's page on this phone, and what the server answers it.
class RoomScreen {
  RoomScreen({Room? room, RoomGame? game}) {
    serve(room: room ?? game?.room, game: game);
  }

  final repo = FakeRoomRepo();
  late final RoomCubit cubit = RoomCubit(roomRepo: repo, currentUserId: () => 'u1');

  /// What every fetch answers from now on.
  void serve({Room? room, RoomGame? game}) {
    if (room != null) {
      repo.joinResult = Right(room);
      repo.roomResult = Right(room);
      repo.heartbeatResult = Right(room);
    }
    if (game != null) {
      repo.gameResult = Right(game);
      repo.moveResult = Right(game);
    }
  }

  Future<void> pump(WidgetTester tester, {Locale locale = const Locale('ar'), bool joined = false}) async {
    if (!di.isRegistered<GameConfig>()) di.registerSingleton<GameConfig>(GameConfig());
    await cubit.join('482917');
    await pumpScreen(
      tester,
      BlocProvider<RoomCubit>(
        create: (_) => cubit,
        child: RoomPage(joined: joined),
      ),
      locale: locale,
      homeRoute: true,
    );
    await settleRoom(tester);
  }

  /// Something changed on the server: the live signal, then the new state.
  Future<void> change(WidgetTester tester, {Room? room, RoomGame? game}) async {
    serve(room: room ?? game?.room, game: game);
    repo.signals.add(const RoomChanged(RoomEvent.members));
    await settleRoom(tester);
  }
}

/// Lets the fetches end and the popups finish opening or closing.
Future<void> settleRoom(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}
