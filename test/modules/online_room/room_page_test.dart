import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/core/widgets/feedback/app_snack_bar.dart';
import 'package:hatl3ab/core/widgets/icons/icon_3d.dart';
import 'package:hatl3ab/modules/create_game/widgets/new_game/teams_step.dart';
import 'package:hatl3ab/modules/game/widgets/helper_reveal.dart';
import 'package:hatl3ab/modules/game/widgets/player_seat.dart';
import 'package:hatl3ab/modules/game/widgets/result_view.dart';
import 'package:hatl3ab/modules/home/home_page.dart';
import 'package:hatl3ab/modules/online_room/models/room_game.dart';
import 'package:hatl3ab/modules/online_room/widgets/lobby_view.dart';
import 'package:hatl3ab/modules/online_room/widgets/room_code.dart';
import 'package:hatl3ab/modules/online_room/widgets/room_scaffold.dart';
import 'package:hatl3ab/modules/online_room/widgets/room_summary_view.dart';

import '../auth/account_test_kit.dart';
import 'room_test_kit.dart';

AppButton button(WidgetTester tester, String label) =>
    tester.widget<AppButton>(find.ancestor(of: find.text(label), matching: find.byType(AppButton)).first);

Finder seat(String name) => find.byWidgetPredicate((w) => w is PlayerSeat && w.name == name);

Finder freeSeats(TeamSide team) => find.byWidgetPredicate((w) => w is PlayerSeat && w.name == null && w.team == team);

void main() {
  setUp(setUpAccountDi);

  group('the lobby', () {
    testWidgets('the owner: names and helpers are ready, and the page has the code and the teams', (tester) async {
      final screen = RoomScreen(room: makeRoom(named: false));
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('غرفة الانتظار'), findsOneWidget);
      expect(find.text('482\u00A0917'), findsOneWidget);
      expect(find.byType(PlayerSeat), findsNWidgets(12));
      expect(screen.repo.calls, contains('updateRoom:الفريق الأول'), reason: 'the server needs names to start');
      expect(button(tester, 'ابدأ اللعب').onPressed, isNotNull);
    });

    testWidgets('a tap moves a player; the toast takes it back', (tester) async {
      final screen = RoomScreen(room: makeRoom());
      await screen.pump(tester);
      await tester.tap(seat('سارة'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('setMemberTeam:u2:b'));
      await tester.tap(find.text('رجّعه'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('setMemberTeam:u2:a'));
    });

    testWidgets('full teams: one player of each, and they swap', (tester) async {
      final seats = <Seat>[
        ownerSeat,
        for (var i = 2; i <= 6; i++) ('u$i', 'أول$i', 'team1', true),
        for (var i = 7; i <= 12; i++) ('u$i', 'تاني$i', 'team2', true),
      ];
      final screen = RoomScreen(room: makeRoom(seats: seats));
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.textContaining('الفرق كاملة'), findsOneWidget);
      await tester.tap(seat('أول2'));
      await settleRoom(tester);
      expect(find.textContaining('يبدّل مع أول2'), findsOneWidget);
      await tester.tap(seat('تاني7'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('swapMembers:u2:u7'));
    });

    testWidgets('a team with nobody: cannot start yet; «قسّملي» splits', (tester) async {
      final screen = RoomScreen(room: makeRoom(seats: const [ownerSeat, ('u2', 'سارة', null, true)]));
      await screen.pump(tester);
      expect(find.text('لسه ما اختارش فريق'), findsOneWidget);
      expect(button(tester, 'ابدأ اللعب').onPressed, isNull);
      await tester.tap(find.text('قسّملي'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('shuffleTeams'));
    });

    group('«اقعد على جنب» against a team of one', () {
      // الأسود has one player; النسور took the helper (the kit's setup).
      const oneInTeam1 = <Seat>[ownerSeat, ('u3', 'يوسف', 'team2', true), ('u4', 'نور', 'team2', true)];
      Finder bench(TeamSide team) =>
          find.byWidgetPredicate((w) => w is HelperPickTile && w.helper == HelperId.benchPlayer && w.team == team);
      HelperPickTile tile(WidgetTester tester, TeamSide team) => tester.widget<HelperPickTile>(bench(team));

      testWidgets('already picked: it stays, faded, and the start waits', (tester) async {
        final screen = RoomScreen(room: makeRoom(seats: oneInTeam1));
        await screen.pump(tester);
        expect(tile(tester, TeamSide.b).selected, isTrue);
        expect(tile(tester, TeamSide.b).faded, isTrue);
        expect(tile(tester, TeamSide.a).faded, isFalse, reason: 'the other team has two');
        expect(button(tester, 'ابدأ اللعب').onPressed, isNull);
        expect(find.textContaining('محتاجة لاعبين اتنين في الأسود'), findsOneWidget);
        // Another player: all by itself.
        await screen.change(tester, room: makeRoom(seats: const [...oneInTeam1, ('u2', 'سارة', 'team1', true)]));
        expect(tile(tester, TeamSide.b).faded, isFalse);
        expect(button(tester, 'ابدأ اللعب').onPressed, isNotNull);
        expect(tester.takeException(), isNull);
      });

      testWidgets('taken off, it cannot be picked again and says why', (tester) async {
        final screen = RoomScreen(room: makeRoom(seats: oneInTeam1));
        await screen.pump(tester);
        await tester.tap(bench(TeamSide.b));
        await settleRoom(tester);
        expect(tile(tester, TeamSide.b).selected, isFalse);
        await tester.tap(bench(TeamSide.b));
        await settleRoom(tester);
        expect(tile(tester, TeamSide.b).selected, isFalse);
        expect(find.textContaining('الأسود فيه لاعب واحد بس'), findsOneWidget);
      });
    });

    testWidgets('no games left: the owner is told, nobody starts', (tester) async {
      final screen = RoomScreen(room: makeRoom());
      await screen.pump(tester);
      screen.repo.startResult = Left(BackendFailure(BackendError.roomTeamsIncomplete));
      await tester.tap(find.text('ابدأ اللعب'));
      await settleRoom(tester);
      expect(find.byType(LobbyView), findsOneWidget);
      expect(screen.cubit.state.action.failure, isNotNull);
    });

    testWidgets('a player: picks a free seat, and only the owner starts', (tester) async {
      final screen = RoomScreen(
        room: makeRoom(seats: const [('u9', 'أحمد', 'team1', true), ('u1', 'يوسف', null, true)]),
      );
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('مستنيين أحمد يبدأ'), findsOneWidget);
      expect(find.text('يوسف (انت)'), findsOneWidget);
      expect(find.text('قسّملي'), findsNothing);
      await tester.tap(seat('أحمد'));
      await tester.tap(freeSeats(TeamSide.b).first);
      await settleRoom(tester);
      expect(screen.repo.calls, contains('pickTeam:b'));
      expect(screen.repo.calls.where((c) => c.startsWith('setMemberTeam')), isEmpty);
    });

    testWidgets('the owner closing it: a question first; the players are told', (tester) async {
      final screen = RoomScreen(room: makeRoom(seats: asPlayer));
      await screen.pump(tester);
      await screen.change(tester, room: makeRoom(seats: asPlayer, closed: true));
      expect(find.text('الأوضة اتقفلت'), findsOneWidget);
      expect(find.textContaining('أحمد (صاحب الأوضة)'), findsOneWidget);
      await tester.tap(find.text('الرئيسية'));
      await settleRoom(tester);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('back for the owner: «تقفل الأوضة؟»', (tester) async {
      final screen = RoomScreen(room: makeRoom());
      await screen.pump(tester);
      await tester.tap(find.byTooltip('رجوع'));
      await settleRoom(tester);
      expect(find.text('تقفل الأوضة؟'), findsOneWidget);
      await tester.tap(find.text('اقفلها'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('leaveRoom'));
      expect(find.byType(HomePage), findsOneWidget);
    });
  });

  group('the game', () {
    testWidgets('starting moves every phone to the board, with the call reminder', (tester) async {
      final screen = RoomScreen(room: makeRoom(seats: asPlayer));
      await screen.pump(tester);
      await screen.change(tester, game: makeGame(seats: asPlayer));
      expect(find.text('يلا بينا!'), findsOneWidget);
      await tester.tap(find.text('تمام، إحنا في مكالمة'));
      await settleRoom(tester);
      expect(find.text('يلا بينا!'), findsNothing);
      expect(find.text('جغرافيا'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the owner opens a cell, reveals and gives the points', (tester) async {
      final screen = RoomScreen(game: makeGame());
      await screen.pump(tester);
      screen.serve(game: makeGame(active: questionMap()));
      await tester.tap(find.text('200').at(2));
      await settleRoom(tester);
      expect(screen.repo.calls.any((c) => c.startsWith('pickCell:')), isTrue);
      expect(find.text('عاصمة مصر إيه؟'), findsOneWidget);

      screen.serve(game: makeGame(active: questionMap(revealed: true)));
      await tester.tap(find.text('الإجابة'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('revealAnswer:true'));
      expect(find.text('القاهرة'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a player sees the same screens with nothing to press', (tester) async {
      final screen = RoomScreen(game: makeGame(seats: asPlayer));
      await screen.pump(tester);
      await tester.tap(find.text('200').at(2), warnIfMissed: false);
      await settleRoom(tester);
      expect(screen.repo.calls.where((c) => c.startsWith('pickCell')), isEmpty);

      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      expect(find.text('عاصمة مصر إيه؟'), findsOneWidget);
      expect(find.text('أحمد هيكشف الإجابة'), findsOneWidget);
      expect(find.text('الإجابة'), findsNothing);
      expect(find.text('رجوع للوحة'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final (who, seats) in [('the owner', twoTeams), ('a player', asPlayer)]) {
      testWidgets('the code between the teams on the board: $who copies it with a tap', (tester) async {
        final copied = <Object?>[];
        final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text']);
          return null;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));

        final screen = RoomScreen(game: makeGame(seats: seats));
        await screen.pump(tester);
        expect(find.text('كود الأوضة'), findsOneWidget);
        expect(find.text('482\u00A0917'), findsOneWidget);
        expect(find.text('VS'), findsNothing);
        // The whole box, not only its text.
        await tester.tapAt(tester.getRect(find.byType(RoomCodeBox)).centerLeft + const Offset(4, 0));
        await tester.pump(const Duration(milliseconds: 500));
        expect(copied, ['482917']);
        expect(find.text('اتنسخ الكود'), findsOneWidget);
        await settleRoom(tester);

        // The question and its answer keep the star and «VS».
        for (final revealed in [false, true]) {
          await screen.change(
            tester,
            game: makeGame(
              seats: seats,
              active: questionMap(revealed: revealed),
            ),
          );
          expect(find.byType(RoomCodeBox), findsNothing);
          expect(find.text('VS'), findsOneWidget);
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('the benched player does not see the question', (tester) async {
      final screen = RoomScreen(
        game: makeGame(
          seats: asPlayer,
          active: questionMap(benched: true, benchedId: 'u1'),
        ),
      );
      await screen.pump(tester);
      expect(find.textContaining('يوسف، اقعد على جنب'), findsOneWidget);
      expect(find.text('عاصمة مصر إيه؟'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('«كلّم صاحبك» opens on every phone and closes when it ends', (tester) async {
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      await screen.pump(tester);
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap(call: 60)),
      );
      expect(find.byType(CallFriendCard), findsOneWidget);
      expect(tester.takeException(), isNull);
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      expect(find.byType(CallFriendCard), findsNothing);
      expect(screen.repo.calls, isNot(contains('endCallFriend')));
    });

    testWidgets('the players see «كلّم صاحبك» as soon as the owner opens it', (tester) async {
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      await screen.pump(tester);
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap(callWaiting: true)),
      );
      expect(find.byType(CallFriendCard), findsOneWidget);
      expect(find.text('مستنيين «ابدأ» من أحمد'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // The owner closed it without calling.
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      expect(find.byType(CallFriendCard), findsNothing);
    });

    testWidgets('«كلّم صاحبك» stays open through «ابدأ» and counts down', (tester) async {
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, active: questionMap(callWaiting: true)),
      );
      await screen.pump(tester);
      expect(find.byType(CallFriendCard), findsOneWidget);
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap(call: 60)),
      );
      expect(find.byType(CallFriendCard), findsOneWidget);
      expect(find.textContaining('مستنيين «ابدأ»'), findsNothing);
    });

    testWidgets('the owner presses «ابدأ»: the card stays and the call goes on', (tester) async {
      final screen = RoomScreen(game: makeGame(active: questionMap()));
      await screen.pump(tester);
      screen.serve(game: makeGame(active: questionMap(callWaiting: true)));
      await tester.tap(find.text('كلّم صاحبك'));
      await settleRoom(tester);
      screen.serve(game: makeGame(active: questionMap(call: 60)));
      await tester.tap(find.text('ابدأ'));
      await settleRoom(tester);
      expect(find.byType(CallFriendCard), findsOneWidget);
      expect(screen.repo.calls, isNot(contains('endCallFriend')));
    });

    group('a helper the owner used', () {
      final cases = <String, RoomGame Function({required List<Seat> seats})>{
        'إجابتين': ({required seats}) => makeGame(
          seats: seats,
          used1: ['ambush', 'twoAnswers'],
          active: questionMap(twoAnswers: 'team1'),
        ),
        'اقعد على جنب': ({required seats}) => makeGame(
          seats: seats,
          used2: ['benchPlayer'],
          active: questionMap(benchedId: 'u2'),
        ),
        'ردّها عليهم': ({required seats}) =>
            makeGame(seats: seats, used2: ['bounceBack'], active: questionMap(bounced: true)),
      };
      cases.forEach((name, after) {
        testWidgets('«$name» drops its card on a player, once', (tester) async {
          final screen = RoomScreen(
            game: makeGame(seats: asPlayer, active: questionMap()),
          );
          await screen.pump(tester);
          expect(find.byType(HelperRevealCard), findsNothing);
          await screen.change(tester, game: after(seats: asPlayer));
          expect(find.byType(HelperRevealCard), findsOneWidget);
          expect(find.descendant(of: find.byType(HelperRevealCard), matching: find.text(name)), findsOneWidget);
          expect(find.text('استخدمها'), findsNothing, reason: 'nothing for a player to press');
          await tester.pump(HelperRevealCard.stay);
          await settleRoom(tester);
          expect(find.byType(HelperRevealCard), findsNothing, reason: 'goes away by itself');
          await screen.change(tester, game: after(seats: asPlayer));
          expect(find.byType(HelperRevealCard), findsNothing, reason: 'the same state again');
          expect(tester.takeException(), isNull);
        });
      });

      testWidgets('the ambush, on the board', (tester) async {
        final screen = RoomScreen(
          game: makeGame(seats: asPlayer, used1: const []),
        );
        await screen.pump(tester);
        await screen.change(
          tester,
          game: makeGame(seats: asPlayer, pendingAmbush: 'team1'),
        );
        expect(find.byType(HelperRevealCard), findsOneWidget);
        expect(find.descendant(of: find.byType(HelperRevealCard), matching: find.text('الأسود')), findsOneWidget);
      });

      testWidgets('the owner does not get a second card', (tester) async {
        final screen = RoomScreen(game: makeGame(active: questionMap()));
        await screen.pump(tester);
        await screen.change(tester, game: cases['إجابتين']!(seats: twoTeams));
        expect(find.byType(HelperRevealCard), findsNothing);
      });

      testWidgets('who comes in after it does not see it', (tester) async {
        final screen = RoomScreen(game: cases['إجابتين']!(seats: asPlayer));
        await screen.pump(tester, joined: true);
        expect(find.byType(HelperRevealCard), findsNothing);
      });

      testWidgets('used and over while this phone was away: no card', (tester) async {
        final screen = RoomScreen(
          game: makeGame(seats: asPlayer, active: questionMap()),
        );
        await screen.pump(tester);
        await screen.change(
          tester,
          game: makeGame(seats: asPlayer, used1: ['ambush', 'twoAnswers'], active: questionMap(slot: 7)),
        );
        expect(find.byType(HelperRevealCard), findsNothing);
      });

      testWidgets('a second one takes the place of the first', (tester) async {
        final screen = RoomScreen(
          game: makeGame(seats: asPlayer, active: questionMap()),
        );
        await screen.pump(tester);
        await screen.change(tester, game: cases['إجابتين']!(seats: asPlayer));
        await screen.change(
          tester,
          game: makeGame(
            seats: asPlayer,
            used1: ['ambush', 'twoAnswers'],
            used2: ['bounceBack'],
            active: questionMap(twoAnswers: 'team1', bounced: true),
          ),
        );
        expect(find.byType(HelperRevealCard), findsOneWidget);
        expect(find.descendant(of: find.byType(HelperRevealCard), matching: find.text('ردّها عليهم')), findsOneWidget);
      });

      testWidgets('the answer closes it', (tester) async {
        final screen = RoomScreen(
          game: makeGame(seats: asPlayer, active: questionMap()),
        );
        await screen.pump(tester);
        await screen.change(tester, game: cases['إجابتين']!(seats: asPlayer));
        await screen.change(
          tester,
          game: makeGame(
            seats: asPlayer,
            used1: ['ambush', 'twoAnswers'],
            active: questionMap(twoAnswers: 'team1', revealed: true),
          ),
        );
        expect(find.byType(HelperRevealCard), findsNothing);
        expect(find.text('القاهرة'), findsOneWidget);
      });

      testWidgets('its end leaves the friend call over it open', (tester) async {
        final screen = RoomScreen(
          game: makeGame(seats: asPlayer, active: questionMap()),
        );
        await screen.pump(tester);
        await screen.change(tester, game: cases['إجابتين']!(seats: asPlayer));
        await screen.change(
          tester,
          game: makeGame(
            seats: asPlayer,
            used1: ['ambush', 'twoAnswers'],
            active: questionMap(twoAnswers: 'team1', callWaiting: true),
          ),
        );
        expect(find.byType(CallFriendCard), findsOneWidget);
        await tester.pump(HelperRevealCard.stay);
        await settleRoom(tester);
        expect(find.byType(HelperRevealCard, skipOffstage: false), findsNothing);
        expect(find.byType(CallFriendCard), findsOneWidget);
      });
    });

    testWidgets('«يلا بينا!» left open closes with the first question', (tester) async {
      final screen = RoomScreen(room: makeRoom(seats: asPlayer));
      await screen.pump(tester);
      await screen.change(tester, game: makeGame(seats: asPlayer));
      expect(find.text('يلا بينا!'), findsOneWidget);
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      expect(find.text('يلا بينا!'), findsNothing);
      expect(find.text('عاصمة مصر إيه؟'), findsOneWidget);
    });

    testWidgets("nothing of the owner's looks tappable on a player's phone", (tester) async {
      double opacityOf(Finder icon) => tester
          .widgetList<Opacity>(find.ancestor(of: icon, matching: find.byType(Opacity)))
          .fold(1.0, (all, o) => all * o.opacity);
      Finder icon(Icon3d i) => find.byWidgetPredicate((w) => w is Icon3D && w.icon == i);

      // On the board: − / + and «أنهي الجيم» faded, no ring on the ambush.
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, turn: 'team1'),
      );
      await screen.pump(tester);
      for (final i in [Icon3d.plus, Icon3d.minus, Icon3d.plusOrange, Icon3d.minusOrange, Icon3d.close]) {
        expect(opacityOf(icon(i)), lessThan(.5), reason: '$i');
      }
      expect(opacityOf(icon(Icon3d.exit)), 1, reason: 'leaving always works');

      // On the question: the helpers too.
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      for (final label in ['كلّم صاحبك', 'إجابتين']) {
        expect(opacityOf(find.text(label)), lessThan(.5), reason: label);
      }
      final before = screen.repo.calls.length;
      await tester.tap(find.text('كلّم صاحبك'), warnIfMissed: false);
      await tester.tap(icon(Icon3d.plus), warnIfMissed: false);
      await tester.pump();
      expect(screen.repo.calls.length, before);
    });

    testWidgets("the players see the owner's points buttons dimmed", (tester) async {
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, active: questionMap(revealed: true)),
      );
      await screen.pump(tester);
      for (final label in ['الأسود', 'النسور']) {
        final button = tester.widget<AppButton>(find.widgetWithText(AppButton, label));
        expect(button.onPressed, isNull, reason: label);
      }
    });

    testWidgets('the owner cannot bench the only player of a team', (tester) async {
      const seats = <Seat>[ownerSeat, ('u3', 'يوسف', 'team2', true), ('u4', 'نور', 'team2', true)];
      final screen = RoomScreen(
        game: makeGame(seats: seats, active: questionMap()),
      );
      await screen.pump(tester);
      await tester.tap(find.text('اقعد على جنب'));
      await tester.pump();
      expect(find.text('مينفعش: الأسود فيه لاعب واحد بس'), findsOneWidget);
      expect(tester.widget<AppToast>(find.byType(AppToast)).tone, ToastTone.warning);
      expect(screen.repo.calls.where((c) => c.startsWith('useHelper')), isEmpty);
      await settleRoom(tester);
    });

    testWidgets('the owner sits out a player of the asking team, for the other one', (tester) async {
      final screen = RoomScreen(game: makeGame(active: questionMap()));
      await screen.pump(tester);
      await tester.tap(find.text('اقعد على جنب'));
      await settleRoom(tester);
      expect(seat('سارة'), findsOneWidget, reason: 'الأسود, whose question it is');
      expect(seat('يوسف'), findsNothing);
      await tester.tap(seat('سارة'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('useHelper:benchPlayer:u2'));
      expect(tester.takeException(), isNull);
      await tester.pump(HelperRevealCard.stay);
      await settleRoom(tester);
    });

    testWidgets('no internet on this phone: the banner, gone once back', (tester) async {
      final screen = RoomScreen(
        game: makeGame(seats: asPlayer, active: questionMap()),
      );
      await screen.pump(tester);
      final room = screen.repo.heartbeatResult;
      screen.repo.heartbeatResult = const Left(NetworkFailure());
      await screen.cubit.sendHeartbeat();
      await settleRoom(tester);
      expect(find.text('النت فصل عندك… بنحاول نرجّعك'), findsOneWidget);
      expect(tester.takeException(), isNull);
      screen.repo.heartbeatResult = room;
      await screen.cubit.sendHeartbeat();
      await settleRoom(tester);
      expect(find.text('النت فصل عندك… بنحاول نرجّعك'), findsNothing);
    });

    testWidgets('the end: only the owner plays again', (tester) async {
      final player = RoomScreen(game: makeGame(seats: asPlayer, finished: true));
      await player.pump(tester);
      expect(find.byType(ResultView), findsOneWidget);
      expect(find.text('العب تاني'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('«العب تاني» goes back to the lobby', (tester) async {
      final screen = RoomScreen(game: makeGame(finished: true));
      await screen.pump(tester);
      await tester.tap(find.text('العب تاني'));
      screen.serve(room: makeRoom());
      await settleRoom(tester);
      expect(screen.repo.calls, contains('replayRoom'));
      expect(find.byType(LobbyView), findsOneWidget);
    });
  });

  group('the owner away and back', () {
    testWidgets('the players wait, and go on by themselves', (tester) async {
      final screen = RoomScreen(game: makeGame(seats: asPlayer));
      await screen.pump(tester);
      await screen.change(tester, game: makeGame(seats: asPlayer, paused: true));
      expect(find.text('الجيم واقف'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await screen.change(tester, game: makeGame(seats: asPlayer));
      expect(find.text('الجيم واقف'), findsNothing);
      expect(find.text('جغرافيا'), findsOneWidget);
    });

    // The players' side, with the owner's phone away.
    const ownerAway = <Seat>[
      ('u9', 'أحمد', 'team1', false),
      ('u2', 'سارة', 'team1', true),
      ('u1', 'يوسف', 'team2', true),
    ];

    testWidgets('the owner pressed leave: the players are told so, then that they are back', (tester) async {
      final screen = RoomScreen(game: makeGame(seats: asPlayer));
      await screen.pump(tester);
      await screen.change(
        tester,
        game: makeGame(seats: ownerAway, paused: true, pausedReason: 'left'),
      );
      expect(find.textContaining('خرج من الأوضة'), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Back in the room, before «كمّل الجيم»; then out again.
      await screen.change(
        tester,
        game: makeGame(seats: asPlayer, paused: true, pausedReason: 'left'),
      );
      expect(find.textContaining('أحمد رجع الأوضة'), findsOneWidget);
      expect(find.textContaining('خرج من الأوضة'), findsNothing);
      expect(find.text('الجيم واقف'), findsOneWidget);
      await screen.change(
        tester,
        game: makeGame(seats: ownerAway, paused: true, pausedReason: 'left'),
      );
      expect(find.textContaining('خرج من الأوضة'), findsOneWidget);
      expect(find.textContaining('رجع الأوضة'), findsNothing);

      await screen.change(tester, game: makeGame(seats: asPlayer));
      expect(find.text('الجيم واقف'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('«رجعت!»: the summary, then «كمّل الجيم»', (tester) async {
      final screen = RoomScreen(game: makeGame(paused: true));
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('رجعت!'), findsOneWidget);
      expect(find.textContaining('سؤال 7 من 36'), findsOneWidget);
      expect(find.text('قافل: نور'), findsOneWidget);
      expect(find.text('1/2 متصلين'), findsOneWidget);

      screen.serve(
        room: makeRoom(status: 'playing'),
        game: makeGame(),
      );
      await tester.tap(find.text('كمّل الجيم'));
      await settleRoom(tester);
      expect(screen.repo.calls, contains('resumeRoom'));
      expect(find.byType(RoomSummaryView), findsNothing);
    });

    testWidgets('nobody connected in a team: no going on, but offline works', (tester) async {
      final screen = RoomScreen(game: makeGame(paused: true, seats: const [ownerSeat, ('u4', 'نور', 'team2', false)]));
      await screen.pump(tester);
      expect(find.textContaining('محدش متصل في النسور'), findsOneWidget);
      expect(button(tester, 'كمّل الجيم').onPressed, isNull);
      expect(button(tester, 'كمّلها أوفلاين').onPressed, isNotNull);
    });

    testWidgets('«رجعت!»: someone here without a seat is named to the owner', (tester) async {
      final screen = RoomScreen(game: makeGame(paused: true, seats: const [ownerSeat, ('u4', 'نور', null, true)]));
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('لسه ما اختارش فريق'), findsOneWidget);
      expect(find.widgetWithText(PlayerChip, 'نور'), findsOneWidget);
      expect(find.textContaining('محدش متصل'), findsNothing);
      expect(button(tester, 'كمّل الجيم').onPressed, isNull);
    });

    testWidgets('«رجعت!»: without a seat and gone: the empty team is what matters', (tester) async {
      final screen = RoomScreen(game: makeGame(paused: true, seats: const [ownerSeat, ('u4', 'نور', null, false)]));
      await screen.pump(tester);
      expect(find.textContaining('محدش متصل في النسور'), findsOneWidget);
      expect(find.byType(PlayerChip), findsNothing);
    });

    testWidgets('moved offline: the players are told and go home', (tester) async {
      final screen = RoomScreen(game: makeGame(seats: asPlayer, paused: true));
      await screen.pump(tester);
      screen.repo.gameResult = Left(BackendFailure(BackendError.roomNotFound));
      await screen.change(
        tester,
        room: makeRoom(seats: asPlayer, status: 'playing', offline: true),
      );
      expect(find.text('الجيم كمّل أوفلاين'), findsOneWidget);
      await tester.tap(find.text('الرئيسية'));
      await settleRoom(tester);
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('a newcomer picks a seat in the running game', (tester) async {
      const seats = <Seat>[('u9', 'أحمد', 'team1', true), ('u3', 'نور', 'team2', true), ('u1', 'يوسف', null, true)];
      final screen = RoomScreen(game: makeGame(seats: seats));
      await screen.pump(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('ادخل الجيم'), findsOneWidget);
      await tester.tap(freeSeats(TeamSide.b).first);
      await settleRoom(tester);
      expect(screen.repo.calls, contains('pickTeam:b'));
    });
  });

  testWidgets('the owner leaving a running game: three choices', (tester) async {
    final screen = RoomScreen(game: makeGame());
    await screen.pump(tester);
    await tester.tap(find.byTooltip('اخرج').first);
    await settleRoom(tester);
    expect(find.text('عايز تخرج؟'), findsOneWidget);
    expect(find.text('كمّلها أوفلاين'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('إلغاء'));
    await tester.tap(find.text('إلغاء'));
    await settleRoom(tester);
    expect(find.text('عايز تخرج؟'), findsNothing);
    await settleRoom(tester);
    expect(screen.repo.calls, isNot(contains('leaveRoom')));
  });

  testWidgets('Franco: the lobby and the summary fit', (tester) async {
    await RoomScreen(room: makeRoom()).pump(
      tester,
      locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    await RoomScreen(game: makeGame(paused: true)).pump(
      tester,
      locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
    );
    expect(tester.takeException(), isNull);
  });
}
