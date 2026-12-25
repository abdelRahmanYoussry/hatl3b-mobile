import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/wait_rules.dart';
import 'package:hatl3ab/core/widgets/feedback/app_banner.dart';
import 'package:hatl3ab/modules/home/home_page.dart';
import 'package:hatl3ab/modules/online_room/bloc/room_cubit.dart';
import 'package:hatl3ab/modules/online_room/models/room_game.dart';

import '../auth/account_test_kit.dart';
import 'room_cubit_test.dart' show FakeRoomRepo;
import 'room_test_kit.dart';

/// A player on a bad connection: the server's answers hang, with no error.
/// The screen says so, never stands still, and catches up by itself.
void main() {
  setUp(setUpAccountDi);

  const question = 'عاصمة مصر إيه؟';
  const lost = 'النت فصل عندك… بنحاول نرجّعك';
  const slow = 'النت ضعيف عندك… بنجيب آخر تحديث';

  RoomGame board() => makeGame(seats: asPlayer);
  RoomGame opened() => makeGame(seats: asPlayer, active: questionMap());

  /// Lets [time] pass, then the frames of what changed.
  Future<void> wait(WidgetTester tester, Duration time) async {
    await tester.pump(time);
    await tester.pump(const Duration(milliseconds: 500));
  }

  testWidgets('the owner opens a question and its fetch hangs: slow, then lost, then the question', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    screen.repo.gameGate = Completer<void>();
    await screen.change(tester, game: opened());
    expect(find.byType(AppBanner), findsNothing, reason: 'not slow yet');

    await wait(tester, WaitRules.showSlowAfter);
    expect(find.text(slow), findsOneWidget);
    expect(tester.takeException(), isNull);

    await wait(tester, WaitRules.fetchGiveUpAfter);
    expect(find.text(lost), findsOneWidget);
    expect(find.text(question), findsNothing);

    // The internet is back; the requests that hung never answer.
    screen.repo.gameGate = null;
    await wait(tester, WaitRules.fetchGiveUpAfter);
    await wait(tester, WaitRules.retryAfter);
    await settleRoom(tester);
    expect(find.text(question), findsOneWidget);
    expect(find.byType(AppBanner), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('it keeps trying while the connection stays bad', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    screen.repo.gameGate = Completer<void>();
    await screen.change(tester, game: opened());
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text(lost), findsOneWidget, reason: 'heartbeats that pass do not hide it: the screen is still old');
    screen.repo.gameGate = null;
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settleRoom(tester);
    expect(find.text(question), findsOneWidget);
    expect(find.text(lost), findsNothing);
  });

  testWidgets('a heartbeat that hangs says so too', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    final hold = screen.repo.hold = Completer<void>();
    for (var i = 0; i < 20 && find.text(lost).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text(lost), findsOneWidget);
    screen.repo.hold = null;
    hold.complete();
    await settleRoom(tester);
  });

  testWidgets('a signal that never came: the question still opens', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    screen.serve(game: opened());
    await settleRoom(tester);
    expect(find.text(question), findsNothing);
    for (var i = 0; i < 21; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await settleRoom(tester);
    expect(find.text(question), findsOneWidget);
  });

  testWidgets('leaving works without internet, and does not wait long', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    screen.repo
      ..hold = Completer<void>()
      ..gameGate = Completer<void>();
    await tester.tap(find.byTooltip('اخرج').first);
    await settleRoom(tester);
    await tester.tap(find.text('اخرج').last);
    await settleRoom(tester);
    await wait(tester, WaitRules.leaveGiveUpAfter);
    await settleRoom(tester);
    expect(find.byType(HomePage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a question without its picture yet is fetched again', (tester) async {
    final screen = RoomScreen(game: board());
    await screen.pump(tester);
    final game = opened();
    await screen.change(
      tester,
      game: RoomGame(
        receivedAt: game.receivedAt,
        room: game.room,
        game: game.game,
        categories: game.categories,
        cells: game.cells,
        active: game.active,
        mediaPending: true,
      ),
    );
    expect(find.text(question), findsOneWidget, reason: 'the text does not wait for the picture');
    final fetches = screen.repo.count('getRoomGame');
    screen.serve(game: game);
    await wait(tester, WaitRules.retryAfter);
    expect(screen.repo.count('getRoomGame'), fetches + 1);
    await wait(tester, WaitRules.retryAfter);
    expect(screen.repo.count('getRoomGame'), fetches + 1, reason: 'it came: no more');
  });

  testWidgets('joining a room that never answers gives up', (tester) async {
    final repo = FakeRoomRepo()..hold = Completer<void>();
    final cubit = RoomCubit(roomRepo: repo, currentUserId: () => 'u1');
    bool? joined;
    unawaited(cubit.join('482917').then((ok) => joined = ok));
    await tester.pump(WaitRules.giveUpAfter + const Duration(seconds: 1));
    expect(joined, isFalse);
    expect(cubit.state.action.failure, isNotNull);
    await cubit.close();
  });
}
