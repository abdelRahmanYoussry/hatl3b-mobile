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
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/supabase_online_games_repo.dart';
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
    cubit = RoomCubit(
      roomRepo: SupabaseRoomRepo(gateway: gateway),
      currentUserId: () => gateway.currentUserId,
    );
  }

  final String name;
  final SupabaseClient client;
  late final SupabaseAccountRepo account;
  late final SupabaseCatalogRepo catalog;
  late final RoomCubit cubit;

  Future<void> signUp(int stamp, int n) async {
    valueOf(
      await account.signUp(
        SignUpRequest(
          firstName: name,
          lastName: 'Cubit',
          email: 'cubit${n}_$stamp@example.com',
          password: 'cubitpass1',
          countryCode: '+20',
          phone: '13${stamp.toString().substring(6)}$n',
          birthDate: DateTime(1995, 3, 4),
          termsAccepted: true,
        ),
      ),
    );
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
  test(
    'two cubits follow one room over Realtime: lobby, play, the owner leaving and coming back, going offline',
    () async {
      final owner = Phone('Owner');
      final guest = Phone('Guest');
      final stamp = DateTime.now().millisecondsSinceEpoch;
      await owner.signUp(stamp, 0);
      await guest.signUp(stamp, 1);

      try {
        final settings = valueOf(await owner.catalog.getSettings());
        final categoryIds = [
          for (final section in valueOf(await owner.catalog.getSections()))
            ...section.categories.where((c) => c.mode != CategoryMode.acting).map((c) => c.id),
        ].take(settings.categoriesPerGame).toList();

        expect(await owner.cubit.create(CreateRoomRequest(categoryIds: categoryIds, name: 'Cubit night')), isTrue);
        final room = owner.cubit.state.currentRoom!;
        await owner.until('online', (s) => s.online);

        // The guest joins and picks the other team: the owner sees them live.
        expect(await owner.cubit.pickTeam(TeamSide.a), isTrue);
        expect(await guest.cubit.join(room.displayCode), isTrue);
        expect(guest.cubit.state.myTeam, isNull);
        expect(await guest.cubit.pickTeam(TeamSide.b), isTrue);
        await owner.until('the guest in team 2', (s) => s.currentRoom!.membersOf(TeamSide.b).length == 1);
        await owner.until('the guest in the lobby', (s) => s.currentRoom!.members.length == 2);
        expect(
          await owner.cubit.updateSetup(
            const UpdateRoomRequest(
              team1Name: 'Lions',
              team2Name: 'Eagles',
              team1Helpers: ['callFriend', 'ambush', 'twoAnswers'],
              team2Helpers: ['benchPlayer', 'bounceBack', 'callFriend'],
            ),
          ),
          isTrue,
        );
        expect(owner.cubit.state.currentRoom!.canStart, isTrue);
        await guest.until('the team names', (s) => s.currentRoom!.team2Name == 'Eagles');

        // The owner starts: the guest's cubit moves to the game by itself.
        expect(await owner.cubit.start(), isTrue);
        await guest.until('the game', (s) => s.isPlaying && s.game.data != null);
        expect(guest.cubit.state.canPickCell, isFalse, reason: 'only the owner plays');
        await owner.until('the board', (s) => s.canPickCell);

        // A cell opens for both; back to the board; and again.
        expect(await owner.cubit.pickCell(0), isTrue);
        await guest.until('the open question', (s) => s.active?.question != null);
        expect(await owner.cubit.backToBoard(), isTrue);
        await guest.until('the board again', (s) => s.active == null);
        expect(await owner.cubit.pickCell(0), isTrue);
        await guest.until('the timer', (s) => s.elapsedSeconds >= 2);

        // The owner leaves: the guest waits. The owner comes back: it goes on.
        expect(await owner.cubit.leave(), isTrue);
        await guest.until('the pause', (s) => s.isPaused);
        final stopped = guest.cubit.state.elapsedSeconds;
        await Future<void>.delayed(const Duration(seconds: 2));
        expect(guest.cubit.state.elapsedSeconds, stopped);
        expect(await owner.cubit.comeBack(room.id), isTrue);
        expect(owner.cubit.state.isPaused, isTrue, reason: 'until the owner presses «كمّل الجيم»');
        expect(await owner.cubit.resume(), isTrue);
        await guest.until('the game going on', (s) => !s.isPaused && s.active != null);
        expect(owner.cubit.state.canReveal, isTrue);

        // The owner reveals and judges: points and the turn move for both.
        expect(await owner.cubit.showAnswer(), isTrue);
        await guest.until('the answer', (s) => s.active?.answerShown ?? false);
        expect(await owner.cubit.judge(TeamSide.a), isTrue);
        await guest.until('the judged board', (s) => s.active == null && s.game.data!.game.turn == TeamSide.b);
        expect(guest.cubit.state.game.data!.game.team1Score, greaterThan(0));

        // «كمّلها أوفلاين»: the room is over, its game goes on as a normal one.
        final gameId = await owner.cubit.continueOffline();
        expect(gameId, isNotNull);
        expect(owner.cubit.state.left, isTrue);
        await guest.until('the room moved offline', (s) => s.currentRoom!.continuedOffline);
        final game = valueOf(
          await SupabaseOnlineGamesRepo(gateway: SupabaseClientGateway(owner.client)).getGame(gameId!),
        );
        expect(game.team1Score, greaterThan(0));
      } finally {
        for (final p in [owner, guest]) {
          await p.account.deleteAccount();
          await p.close();
        }
      }
    },
    skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json',
  );
}
