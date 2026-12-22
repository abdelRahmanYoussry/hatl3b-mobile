import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/wait_rules.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/widgets/loading/app_loader.dart';
import 'package:hatl3ab/modules/game/models/pending_move.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';

import '../home/home_test_kit.dart';
import 'room_test_kit.dart';

/// Every button that waits for the server: one tap counts, and the spinner
/// shows only when the answer is slow.
void main() {
  setUp(() async {
    await setUpScreenDi();
    di.registerFactory<HomeCubit>(() => homeCubit(cards: homeCards()));
  });

  final spinner = find.byType(CircularProgressIndicator);

  /// Holds the server's answers; the result lets them go.
  void Function() slow(RoomScreen screen) {
    final hold = screen.repo.hold = Completer<void>();
    return () {
      screen.repo.hold = null;
      hold.complete();
    };
  }

  /// The frame that starts the wait, then long enough for the spinner.
  Future<void> waitSlow(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('«قسّملي»: a fast answer shows no spinner', (tester) async {
    final screen = RoomScreen(room: makeRoom());
    await screen.pump(tester);
    final answer = slow(screen);
    await tester.tap(find.text('قسّملي'));
    await tester.pump(WaitRules.showLoadingAfter ~/ 2);
    expect(spinner, findsNothing);
    answer();
    await settleRoom(tester);
    expect(spinner, findsNothing);
    expect(screen.cubit.state.pending, isNull);
  });

  testWidgets('«قسّملي»: a slow one shows it in the same place, and taps count once', (tester) async {
    final screen = RoomScreen(room: makeRoom());
    await screen.pump(tester);
    final answer = slow(screen);
    final size = tester.getSize(find.widgetWithText(GestureDetector, 'قسّملي').first);
    for (var i = 0; i < 4; i++) {
      await tester.tap(find.text('قسّملي'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(screen.repo.count('shuffleTeams'), 1);
    expect(spinner, findsOneWidget);
    expect(tester.getSize(find.widgetWithText(GestureDetector, 'قسّملي').first), size);
    expect(tester.takeException(), isNull);

    answer();
    await settleRoom(tester);
    expect(spinner, findsNothing);
    await tester.tap(find.text('قسّملي'));
    await settleRoom(tester);
    expect(screen.repo.count('shuffleTeams'), 2);
  });

  testWidgets('the board: one cell at a time', (tester) async {
    final screen = RoomScreen(game: makeGame());
    await screen.pump(tester);
    final answer = slow(screen);
    await tester.tap(find.text('200').last);
    await waitSlow(tester);
    expect(spinner, findsOneWidget);
    await tester.tap(find.text('600').last);
    await waitSlow(tester);
    expect(screen.repo.calls.where((c) => c.startsWith('pickCell')), hasLength(1));
    expect(spinner, findsOneWidget);
    expect(tester.takeException(), isNull);
    answer();
    await settleRoom(tester);
  });

  testWidgets('«الإجابة»: no answer at all gives up, and it works again', (tester) async {
    final screen = RoomScreen(game: makeGame(active: questionMap()));
    await screen.pump(tester);
    screen.repo.hold = Completer<void>();
    await tester.tap(find.text('الإجابة'));
    await waitSlow(tester);
    expect(screen.cubit.state.waitsFor(MoveKind.reveal), isTrue);
    expect(spinner, findsOneWidget);
    await tester.pump(WaitRules.giveUpAfter);
    expect(screen.cubit.state.pending, isNull);
    expect(screen.cubit.state.connectionLost, isTrue);

    screen.repo.hold = null;
    await screen.cubit.sendHeartbeat();
    await settleRoom(tester);
    await tester.tap(find.text('الإجابة'));
    await settleRoom(tester);
    expect(screen.repo.calls.where((c) => c.startsWith('revealAnswer')), hasLength(2));
  });

  testWidgets('leaving: the whole page waits with the loader', (tester) async {
    final screen = RoomScreen(game: makeGame(seats: asPlayer));
    await screen.pump(tester);
    final answer = slow(screen);
    await tester.tap(find.byTooltip('اخرج').first);
    await settleRoom(tester);
    await tester.tap(find.text('اخرج').last);
    await settleRoom(tester);
    expect(screen.repo.count('leaveRoom'), 1);
    expect(find.byType(AppLoader), findsOneWidget);
    expect(tester.takeException(), isNull);
    answer();
    await settleRoom(tester);
    expect(find.byType(AppLoader), findsNothing);
  });
}
