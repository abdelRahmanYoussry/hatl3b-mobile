// Runs SupabaseRoomRepo against a LOCAL Supabase with the seed data, with
// three real players on three clients and live Realtime channels.
// It creates (and deletes) real users, so never point it at the cloud.
//
//   flutter test test/integration --dart-define-from-file=env/local.json
@Tags(['supabase'])
library;

import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/game/models/game_status.dart';
import 'package:hatl3ab/modules/online_room/models/room.dart';
import 'package:hatl3ab/modules/online_room/models/room_requests.dart';
import 'package:hatl3ab/modules/online_room/models/room_signal.dart';
import 'package:hatl3ab/modules/online_room/repo/supabase_room_repo.dart';
import 'package:supabase/supabase.dart';

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost'));

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

/// One phone: its own client, account, repo and live signals.
class Player {
  Player(this.name)
    : client = SupabaseClient(
        SupabaseConfig.url,
        SupabaseConfig.publishableKey,
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
      ) {
    final gateway = SupabaseClientGateway(client);
    account = SupabaseAccountRepo(gateway: gateway);
    catalog = SupabaseCatalogRepo(gateway: gateway);
    rooms = SupabaseRoomRepo(gateway: gateway);
  }

  final String name;
  final SupabaseClient client;
  late final SupabaseAccountRepo account;
  late final SupabaseCatalogRepo catalog;
  late final SupabaseRoomRepo rooms;
  final List<RoomSignal> signals = [];
  StreamSubscription<RoomSignal>? _sub;

  String get id => client.auth.currentUser!.id;

  Future<void> signUp(int stamp, int n) async {
    valueOf(
      await account.signUp(
        SignUpRequest(
          firstName: name,
          lastName: 'Room',
          email: 'room${n}_$stamp@example.com',
          password: 'roompass1',
          countryCode: '+20',
          phone: '12${stamp.toString().substring(6)}$n',
          birthDate: DateTime(1995, 3, 4),
          termsAccepted: true,
        ),
      ),
    );
  }

  /// Starts listening and waits until the channel is joined.
  Future<void> watch(String code) async {
    _sub = rooms.watch(code).listen(signals.add);
    await waitFor(const RoomOnline());
  }

  /// Waits for [signal] after the [from]-th signal received.
  Future<void> waitFor(RoomSignal signal, {int from = 0}) async {
    final deadline = DateTime.now().add(const Duration(seconds: 8));
    bool matches(RoomSignal s) => signal is RoomOnline ? s is RoomOnline : s == signal;
    while (!signals.skip(from).any(matches)) {
      if (DateTime.now().isAfter(deadline)) {
        throw TimeoutException('$name never got $signal (got $signals)');
      }
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> close() async {
    await _sub?.cancel();
    await client.dispose();
  }
}

/// Runs [action] and waits until every player hears [event].
Future<void> expectEvent(List<Player> players, RoomEvent event, Future<void> Function() action) async {
  final marks = [for (final p in players) p.signals.length];
  await action();
  for (var i = 0; i < players.length; i++) {
    await players[i].waitFor(RoomChanged(event), from: marks[i]);
  }
}

void main() {
  test('a room over Realtime: lobby, owner-only moves, reveal, judge, bench, finish, a removed player', () async {
    final owner = Player('Owner'); // team 1, pays with the free game
    final guest = Player('Guest'); // team 2
    final mate = Player('Mate'); // team 1
    final players = [owner, guest, mate];
    final stamp = DateTime.now().millisecondsSinceEpoch;
    for (var i = 0; i < players.length; i++) {
      await players[i].signUp(stamp, i);
    }

    try {
      final settings = valueOf(await owner.catalog.getSettings());
      final categoryIds = [
        for (final section in valueOf(await owner.catalog.getSections()))
          ...section.categories.where((c) => c.mode != CategoryMode.acting).map((c) => c.id),
      ].take(settings.categoriesPerGame).toList();

      // ---------- lobby ----------
      final room = valueOf(
        await owner.rooms.createRoom(CreateRoomRequest(categoryIds: categoryIds, name: 'Room night')),
      );
      expect(room.status, RoomStatus.waiting);
      expect(room.canStart, isFalse);
      await owner.watch(room.code);

      expect(errorOf(await owner.rooms.startRoom(room.id)), BackendError.roomTeamsIncomplete);

      await expectEvent([owner], RoomEvent.joined, () async {
        valueOf(await guest.rooms.joinRoom(room.code.toLowerCase()));
      });
      await guest.watch(room.code);
      await expectEvent([owner, guest], RoomEvent.joined, () async {
        valueOf(await mate.rooms.joinRoom(room.code));
      });
      await mate.watch(room.code);

      await expectEvent(players, RoomEvent.setup, () async {
        valueOf(
          await owner.rooms.updateRoom(
            room.id,
            const UpdateRoomRequest(
              team1Name: 'Lions',
              team2Name: 'Eagles',
              team1Helpers: ['callFriend', 'ambush', 'twoAnswers'],
              team2Helpers: ['benchPlayer', 'bounceBack', 'callFriend'],
            ),
          ),
        );
      });
      final lobby = valueOf(await owner.rooms.heartbeat(room.id));
      expect(lobby.canStart, isTrue);
      expect(lobby.membersOf(TeamSide.b).single.userId, guest.id);
      expect(lobby.member(mate.id)?.team, TeamSide.a);
      expect(valueOf(await guest.rooms.getMyRooms()).single.id, room.id);
      expect(lobby.members.every((m) => m.connected), isTrue);

      await expectEvent(players, RoomEvent.started, () async {
        expect(valueOf(await owner.rooms.startRoom(room.id)).status, RoomStatus.playing);
      });

      // ---------- question 1: the owner opens, reveals and judges ----------
      var board = valueOf(await mate.rooms.getRoomGame(room.id));
      expect(board.cells, hasLength(36));
      expect(board.active, isNull);
      expect(board.game.turn, TeamSide.a);
      expect(errorOf(await mate.rooms.pickCell(room.id, 0)), BackendError.forbidden, reason: 'not the owner');

      await expectEvent(players, RoomEvent.question, () async {
        valueOf(await owner.rooms.pickCell(room.id, 0));
      });
      final seen = valueOf(await guest.rooms.getRoomGame(room.id)).active!;
      expect(seen.question?.text, isNotEmpty);
      expect(seen.answer, isNull);
      expect(errorOf(await owner.rooms.judge(room.id, TeamSide.a)), BackendError.notRevealed);

      await expectEvent(players, RoomEvent.board, () async {
        valueOf(await owner.rooms.returnToBoard(room.id));
      });
      valueOf(await owner.rooms.pickCell(room.id, 0));
      await expectEvent(players, RoomEvent.revealed, () async {
        valueOf(await owner.rooms.revealAnswer(room.id));
      });
      expect(errorOf(await owner.rooms.returnToBoard(room.id)), BackendError.answersClosed);
      final revealed = valueOf(await mate.rooms.getRoomGame(room.id)).active!;
      expect(revealed.answer?.text, isNotEmpty);

      await expectEvent(players, RoomEvent.judged, () async {
        board = valueOf(await owner.rooms.judge(room.id, TeamSide.a));
      });
      expect(board.game.team1Score, board.cells.first.points);
      expect(board.cells.first.awardedTo, TeamSide.a);
      expect(board.game.turn, TeamSide.b);

      // ---------- question 2: team 2 benches the mate ----------
      await expectEvent(players, RoomEvent.question, () async {
        valueOf(await owner.rooms.pickCell(room.id, 1));
      });
      await expectEvent(players, RoomEvent.helper, () async {
        valueOf(await owner.rooms.useHelper(room.id, HelperId.benchPlayer, targetUserId: mate.id));
      });
      final benched = valueOf(await mate.rooms.getRoomGame(room.id)).active!;
      expect(benched.isBenched, isTrue);
      expect(benched.question, isNull);
      expect(valueOf(await owner.rooms.getRoomGame(room.id)).active?.question, isNotNull);

      // ---------- a removed player cannot come back ----------
      valueOf(await owner.rooms.kickMember(room.id, mate.id));
      expect(errorOf(await mate.rooms.joinRoom(room.code)), BackendError.roomKicked);
      expect(errorOf(await mate.rooms.getRoom(room.id)), BackendError.roomNotFound);

      // ---------- finish ----------
      await expectEvent([owner, guest], RoomEvent.finished, () async {
        valueOf(await owner.rooms.finishRoom(room.id));
      });
      final end = valueOf(await guest.rooms.getRoomGame(room.id));
      expect(end.game.status, GameStatus.finished);
      expect(end.game.winner, isNotNull);
    } finally {
      for (final p in players) {
        await p.account.deleteAccount();
        await p.close();
      }
    }
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
