// Runs RoomCubit against a LOCAL Supabase with the seed data: two players on
// two clients follow one room through live Realtime signals only.
// It creates (and deletes) real users, so never point it at the cloud.
//
//   flutter test test/integration --dart-define-from-file=env/local.json
@Tags(['supabase'])
library;

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/online_room/bloc/room_cubit.dart';
import 'package:hatl3ab/modules/online_room/models/room_requests.dart';
import 'package:hatl3ab/modules/online_room/repo/supabase_room_repo.dart';
import 'package:supabase/supabase.dart';

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost'));

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

class Phone {
  Phone(this.name)
      : client = SupabaseClient(
          SupabaseConfig.url,
          SupabaseConfig.publishableKey,
          authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
        ) {
    final gateway = SupabaseClientGateway(client);
    account = SupabaseAccountRepo(gateway: gateway);
    catalog = SupabaseCatalogRepo(gateway: gateway);
    cubit = RoomCubit(roomRepo: SupabaseRoomRepo(gateway: gateway), currentUserId: () => gateway.currentUserId);
  }

  final String name;
  final SupabaseClient client;
  late final SupabaseAccountRepo account;
  late final SupabaseCatalogRepo catalog;
  late final RoomCubit cubit;

  Future<void> signUp(int stamp, int n) async {
    valueOf(await account.signUp(SignUpRequest(
      firstName: name,
      lastName: 'Cubit',
      email: 'cubit${n}_$stamp@example.com',
      password: 'cubitpass1',
      countryCode: '+20',
      phone: '13${stamp.toString().substring(6)}$n',
      birthDate: DateTime(1995, 3, 4),
      termsAccepted: true,
    )));
  }

  /// Waits (up to 8 s) until the cubit's state matches [check], with no
  /// manual refresh: only live signals and timers may get it there.
  Future<void> until(String what, bool Function(RoomState s) check) async {
    final deadline = DateTime.now().add(const Duration(seconds: 8));
    while (!check(cubit.state)) {
      if (DateTime.now().isAfter(deadline)) throw StateError('$name never saw: $what');
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
  }

  Future<void> close() async {
    await cubit.close();
    await client.dispose();
  }
}

void main() {
  test('two cubits follow one room over Realtime: lobby, start, question, reveal, judge, finish', () async {
    final owner = Phone('Owner');
    final guest = Phone('Guest');
    final stamp = DateTime.now().millisecondsSinceEpoch;
    await owner.signUp(stamp, 0);
    await guest.signUp(stamp, 1);

    try {
      final settings = valueOf(await owner.catalog.getSettings());
      final categoryIds = [
        for (final section in valueOf(await owner.catalog.getSections())) ...section.categories.map((c) => c.id),
      ].take(settings.categoriesPerGame).toList();

      expect(
        await owner.cubit.create(CreateRoomRequest(
          categoryIds: categoryIds,
          name: 'Cubit night',
          team1Name: 'Lions',
          team2Name: 'Eagles',
          team1Helpers: const ['callFriend', 'ambush', 'twoAnswers'],
          team2Helpers: const ['benchPlayer', 'bounceBack', 'callFriend'],
          ownerTeam: TeamSide.a,
        )),
        isTrue,
      );
      final code = owner.cubit.state.currentRoom!.code;
      await owner.until('online', (s) => s.online);

      // The guest joins: the owner sees them through the live signal.
      expect(await guest.cubit.join(code, TeamSide.b), isTrue);
      await owner.until('the guest in the lobby', (s) => s.currentRoom!.members.length == 2);
      expect(owner.cubit.state.currentRoom!.canStart, isTrue);

      // The owner starts: the guest's cubit moves to the game by itself.
      expect(await owner.cubit.start(), isTrue);
      await guest.until('the game', (s) => s.isPlaying && s.game.data != null);
      expect(guest.cubit.state.canPickCell, isFalse, reason: 'team 2 waits; team 1 starts');
      await owner.until('the board', (s) => s.canPickCell);

      // Team 1 opens a cell: the guest sees the question and its countdown.
      expect(await owner.cubit.pickCell(0), isTrue);
      await guest.until('the open question', (s) => s.active?.question != null);
      expect(guest.cubit.state.revealIn, greaterThan(Duration.zero));
      expect(guest.cubit.state.canAnswer, isTrue);

      // Both teams answer, so the answer is revealed for everyone.
      expect(await owner.cubit.submitAnswer(['Lions answer']), isTrue);
      expect(await guest.cubit.submitAnswer(['Eagles answer']), isTrue);
      await owner.until('the reveal', (s) => s.canJudge);
      await guest.until('the reveal', (s) => s.active?.isRevealed ?? false);

      // The owner judges: points and the turn move for both.
      expect(await owner.cubit.judge(TeamSide.a), isTrue);
      await guest.until('the judged board', (s) => s.active == null && s.game.data!.game.turn == TeamSide.b);
      expect(guest.cubit.state.game.data!.game.team1Score, greaterThan(0));
      expect(guest.cubit.state.canPickCell, isTrue);

      expect(await owner.cubit.finish(), isTrue);
      await guest.until('the end', (s) => s.isFinished);
    } finally {
      for (final p in [owner, guest]) {
        await p.account.deleteAccount();
        await p.close();
      }
    }
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
