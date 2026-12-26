import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';
import 'package:hatl3ab/core/widgets/icons/icon_3d.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/theme/tokens/app_dimens.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/sound/sound_player.dart';
import 'package:hatl3ab/core/theme/tokens/app_colors.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/modules/game/bloc/local_game_cubit.dart';
import 'package:hatl3ab/modules/game/engine/answer_resolution.dart';
import 'package:hatl3ab/modules/game/board_page.dart';
import 'package:hatl3ab/modules/game/widgets/celebration_loop.dart';
import 'package:hatl3ab/modules/game/widgets/game_sounds.dart';
import 'package:hatl3ab/modules/game/widgets/game_top_bar.dart';
import 'package:hatl3ab/modules/game/widgets/helper_reveal.dart';
import 'package:hatl3ab/modules/game/widgets/question_view.dart';
import 'package:hatl3ab/modules/game/widgets/result_view.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';

import '../auth/account_pages_test.dart' show settle;
import '../auth/account_test_kit.dart';
import '../home/home_test_kit.dart' show pumpScreen, smallPhone;
import 'game_test_kit.dart';

void main() {
  const benchName = 'اقعد على جنب';
  setUp(() async {
    await setUpAccountDi();
    di.registerSingleton<GameConfig>(GameConfig());
    di.registerLazySingleton<GamesRepo>(() => LocalGamesRepo(cacheHelper: di<CacheHelper>()));
    registerGameCubit();
  });

  Future<LocalGameCubit> pumpBoard(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    List<Player> playersA = const [],
  }) async {
    await saveLocalGame(di<GamesRepo>(), playersA: playersA);
    final cubit = di<GameCubit>() as LocalGameCubit;
    await pumpScreen(
      tester,
      BlocProvider<GameCubit>(create: (_) => cubit..load('g1'), child: const BoardPage()),
      locale: locale,
    );
    await settle(tester);
    return cubit;
  }

  /// A helper tile on the question's side column (the scoreboard has the same name).
  Finder onSide(String label) =>
      find.descendant(of: find.byType(QuestionView), matching: find.bySemanticsLabel(label)).first;

  Future<void> openCell(WidgetTester tester, GameCubit cubit, String categoryId, int points) async {
    final cell = cubit.state.round!.cells.firstWhere((c) => c.categoryId == categoryId && c.points == points);
    cubit.selectCell(cell.id);
    await settle(tester);
  }

  testWidgets('the board shows the six categories, the teams and every cell', (tester) async {
    await pumpBoard(tester);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 6; i++) {
      expect(find.text('فئة $i'), findsOneWidget);
    }
    expect(find.text('النسور'), findsOneWidget, reason: 'the turn tag');
    expect(find.text('200'), findsNWidgets(12));
    expect(find.bySemanticsLabel('فئة 0 400'), findsNWidgets(2));
  });

  testWidgets('a cell opens the question, «الإجابة» the answer, and a team takes the points', (tester) async {
    final cubit = await pumpBoard(tester);
    await tester.tap(find.bySemanticsLabel('فئة 0 400').first);
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('سؤال c0 400'), findsOneWidget);
    expect(find.text('مساعدات النسور'), findsOneWidget);
    await tester.tap(find.text('الإجابة'));
    await settle(tester);
    expect(find.text('إجابة c0 400'), findsOneWidget);
    expect(find.text('مين ياخد النقط؟'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'النسور'));
    await settle(tester);
    expect(cubit.state.active, isNull);
    expect(cubit.state.round!.teamA.score, 400);
    expect(find.text('400'), findsWidgets);
    expect(find.text('الصقور'), findsOneWidget, reason: 'their turn now');
  });

  testWidgets('«رجوع للوحة» leaves the question, and is gone once the answer was seen', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c0', 400);
    final opened = cubit.state;
    await tester.tap(find.text('رجوع للوحة'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byType(QuestionView), findsNothing);
    expect(find.bySemanticsLabel('فئة 0 400'), findsNWidgets(2), reason: 'the cell is still there');
    expect(GameSounds.effectFor(opened, cubit.state, warnSeconds: 60), isNull, reason: 'nobody was wrong');

    await openCell(tester, cubit, 'c0', 400);
    await tester.tap(find.text('الإجابة'));
    await settle(tester);
    expect(find.text('رجوع للوحة'), findsNothing);
    await tester.tap(find.text('ارجع للسؤال'));
    await settle(tester);
    expect(find.text('سؤال c0 400'), findsOneWidget);
    expect(find.text('رجوع للوحة'), findsNothing);
  });

  /// Something on the scoreboard.
  Finder onBar(Finder what) => find.descendant(of: find.byType(GameTopBar), matching: what);
  Finder face(TeamSide side) => onBar(
    find.byWidgetPredicate(
      (w) => w is Icon3D && w.icon == (side == TeamSide.a ? Icon3d.team1Avatar : Icon3d.team2Avatar),
    ),
  );

  testWidgets('the scoreboard: both faces on top, the name only with the turn', (tester) async {
    final cubit = await pumpBoard(tester);
    void check({required TeamSide turn}) {
      final names = {TeamSide.a: 'النسور', TeamSide.b: 'الصقور'};
      expect(onBar(find.text(names[turn]!)), findsOneWidget);
      expect(onBar(find.text(names[turn.other]!)), findsNothing, reason: 'its face only');
      for (final side in TeamSide.values) {
        expect(face(side), findsOneWidget);
        final score = find.bySemanticsLabel(RegExp('${names[side]}.*${cubit.state.round!.team(side).score}')).first;
        expect(tester.getRect(face(side)).bottom, lessThanOrEqualTo(tester.getRect(score).top + 1));
      }
      expect(tester.getSize(face(turn.other)).width, greaterThan(tester.getSize(face(turn)).width));
    }

    check(turn: TeamSide.a);
    await openCell(tester, cubit, 'c0', 400);
    check(turn: TeamSide.a);
    await tester.tap(find.text('الإجابة'));
    await settle(tester);
    check(turn: TeamSide.a);
    expect(find.text('VS'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'النسور'));
    await settle(tester);
    check(turn: TeamSide.b);
    expect(find.text('كود الأوضة'), findsNothing, reason: 'no code offline');
    expect(tester.takeException(), isNull);
  });

  testWidgets("the scoreboard: the waiting team's helpers are faded, a used one more", (tester) async {
    final cubit = await pumpBoard(tester);
    // Each of these helpers is picked by one team only.
    double fade(Icon3d helper) => tester
        .widget<Opacity>(
          onBar(
            find.ancestor(
              of: find.byWidgetPredicate((w) => w is Icon3D && w.icon == helper),
              matching: find.byType(Opacity),
            ),
          ).first,
        )
        .opacity;

    // The X that marks a used helper (not the «أنهي الجيم» button's).
    final mark = onBar(
      find.byWidgetPredicate((w) => w is Icon3D && w.icon == Icon3d.close && w.size == AppDimens.icon16),
    );
    expect(fade(Icon3d.ambush), 1);
    expect(fade(Icon3d.twoAnswers), 1);
    expect(fade(Icon3d.bounceBack), AppDimens.helperWaitingOpacity);
    expect(mark, findsNothing);
    await openCell(tester, cubit, 'c0', 400);
    cubit.useHelper(HelperId.twoAnswers);
    await tester.pump();
    cubit.showAnswer();
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'النسور'));
    await settle(tester);
    expect(fade(Icon3d.ambush), AppDimens.helperWaitingOpacity);
    expect(fade(Icon3d.twoAnswers), AppDimens.helperUsedOpacity);
    expect(fade(Icon3d.bounceBack), 1);
    expect(mark, findsOneWidget);
  });

  for (final locale in const [Locale('ar'), Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn')]) {
    testWidgets('the scoreboard: + on the right and − on the left ($locale)', (tester) async {
      await pumpBoard(tester, locale: locale);
      double x(Icon3d icon) => tester.getCenter(onBar(find.byWidgetPredicate((w) => w is Icon3D && w.icon == icon))).dx;
      expect(x(Icon3d.plus), greaterThan(x(Icon3d.minus)));
      expect(x(Icon3d.plusOrange), greaterThan(x(Icon3d.minusOrange)));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the turn tag hugs the team name, centred on the team box border', (tester) async {
    final cubit = await pumpBoard(tester);
    final name = cubit.state.round!.team(cubit.state.round!.currentTurn).name;
    final label = find.descendant(of: find.byType(GameTopBar), matching: find.text(name));
    final tag = tester.getRect(find.ancestor(of: label, matching: find.byType(Container)).first);
    final bar = tester.getRect(find.byType(GameTopBar));
    expect(tag.width, lessThan(bar.width / 4), reason: 'a small tag, not the whole team box');
    final text = tester.getRect(label);
    expect((text.center.dy - tag.center.dy).abs(), lessThan(2), reason: 'the name is centred in the tag');
  });

  testWidgets('a helper asks first, then shows its banner once used', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c1', 200);
    await tester.tap(onSide('إجابتين'));
    await tester.pump();
    expect(find.byType(HelperRevealCard), findsOneWidget);
    await tester.pump(HelperRevealCard.stay + const Duration(seconds: 1));
    await settle(tester);
    expect(find.byType(HelperRevealCard), findsOneWidget, reason: 'it waits for the players');
    expect(cubit.state.canUse(HelperId.twoAnswers), isTrue, reason: 'not used yet');
    await tester.tap(find.widgetWithText(AppButton, 'استخدمها'));
    await settle(tester);
    expect(find.byType(HelperRevealCard), findsNothing);
    expect(find.textContaining('إجابتين:'), findsOneWidget);
    expect(cubit.state.canUse(HelperId.twoAnswers), isFalse);
  });

  testWidgets('the ambush on the scoreboard: a tap asks, «استخدمها» arms it for the next cell', (tester) async {
    final cubit = await pumpBoard(tester);
    final chip = find.bySemanticsLabel('فعّل الكمين');
    expect(chip, findsOneWidget, reason: 'their turn: the ambush can be armed');
    await tester.tap(chip);
    await tester.pump();
    expect(find.byType(HelperRevealCard), findsOneWidget);
    await tester.pump(HelperRevealCard.stay + const Duration(seconds: 1));
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'استخدمها'));
    await settle(tester);
    expect(find.byType(HelperRevealCard), findsNothing);
    expect(cubit.state.round!.pendingAmbush, TeamSide.a);
    expect(find.bySemanticsLabel('فعّل الكمين'), findsNothing, reason: 'armed: no second tap');
  });

  testWidgets('the scoreboard: team boxes 8 from its edge, full-size helpers', (tester) async {
    await pumpBoard(tester);
    final board = tester.getRect(
      find.descendant(
        of: find.byType(GameTopBar),
        matching: find.byWidgetPredicate((w) => w is SizedBox && w.height == AppDimens.scoreboardHeight),
      ),
    );
    final helper = tester.getSize(find.bySemanticsLabel('فعّل الكمين'));
    expect(helper.width, closeTo(AppDimens.lifelineChip, 0.5), reason: 'the helpers do not shrink');
    // A phone too narrow for the design shrinks the whole scoreboard.
    final scale = smallPhone ? board.width / AppDimens.scoreboardMinWidth : 1;
    expect(scale, lessThanOrEqualTo(1));
    expect(board.height, closeTo(AppDimens.scoreboardHeight * scale, 0.5));
  });

  testWidgets('call friend: «ابدأ» runs the countdown and «إنهاء» goes back', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c1', 200);
    await tester.tap(onSide('كلّم صاحبك'));
    await settle(tester);
    expect(find.text('01:00'), findsOneWidget);
    await tester.tap(find.text('ابدأ'));
    await tester.pump(const Duration(seconds: 3));
    expect(cubit.state.active!.callFriendRemainingSeconds, lessThan(60));
    await tester.tap(find.text('إنهاء'));
    await settle(tester);
    expect(find.byType(CallFriendCard), findsNothing);
    expect(cubit.state.active!.isCallFriendActive, isFalse);
  });

  testWidgets('a helper card closed with a tap outside is not used (no X)', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c1', 200);
    await tester.tap(onSide('إجابتين'));
    await settle(tester);
    expect(find.descendant(of: find.byType(HelperRevealCard), matching: find.byTooltip('اقفل')), findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    expect(find.byType(HelperRevealCard), findsNothing);
    expect(cubit.state.canUse(HelperId.twoAnswers), isTrue);
  });

  testWidgets('call friend: a tap outside before «ابدأ» closes the card and keeps the helper (no X)', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c1', 200);
    await tester.tap(onSide('كلّم صاحبك'));
    await settle(tester);
    expect(find.byType(CallFriendCard), findsOneWidget);
    expect(find.descendant(of: find.byType(CallFriendCard), matching: find.byTooltip('اقفل')), findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    expect(find.byType(CallFriendCard), findsNothing);
    expect(cubit.state.active!.isCallFriendActive, isFalse);
    expect(cubit.state.canUse(HelperId.callFriend), isTrue);
  });

  testWidgets('bench player: the other team sits one of the asking team out', (tester) async {
    final cubit = await pumpBoard(
      tester,
      playersA: const [
        Player(name: 'كريم'),
        Player(name: 'سلمى'),
      ],
    );
    await openCell(tester, cubit, 'c1', 200);
    expect(cubit.state.turn, TeamSide.a, reason: 'team B has «على جنب»');
    // With the name of the team that uses it.
    final pill = find.bySemanticsLabel('$benchName، الصقور');
    await tester.tap(pill);
    await settle(tester);
    expect(find.text('مين من النسور يقعد على جنب؟'), findsOneWidget);
    await tester.tap(find.text('سلمى'));
    await tester.pump();
    await tester.tap(find.widgetWithText(AppButton, 'تأكيد'));
    await tester.pump();
    await tester.pump(HelperRevealCard.stay + const Duration(seconds: 1));
    await settle(tester);
    expect(cubit.state.active!.benchedPlayerName, 'سلمى');
    expect(find.text('سلمى من النسور برّه السؤال ده'), findsOneWidget);
    expect(cubit.state.round!.teamB.usedHelpers, contains(HelperId.benchPlayer));
    expect(pill, findsNothing, reason: 'used: its pill is gone');
  });

  testWidgets('bench player: not on the own question', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c0', 200);
    cubit.award(const NoWinner());
    await openCell(tester, cubit, 'c1', 200);
    expect(cubit.state.turn, TeamSide.b);
    expect(cubit.state.canUse(HelperId.benchPlayer), isFalse, reason: 'team A did not pick it');
    await tester.tap(onSide(benchName), warnIfMissed: false);
    await settle(tester);
    expect(find.byType(HelperRevealCard), findsNothing);
    expect(cubit.state.round!.teamB.usedHelpers, isEmpty);
  });

  testWidgets('the acting question shows the QR, then the go once the actor saw it', (tester) async {
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c5', 200);
    expect(tester.takeException(), isNull);
    expect(find.text('تعالى يا ممثل!'), findsOneWidget);
    expect(find.text('الإجابة'), findsNothing, reason: 'the actor first');
    await tester.tap(find.text('الممثل شاف الكلمة'));
    await settle(tester);
    expect(find.text('الممثل شاف الكلمة. يلا!'), findsOneWidget);
  });

  testWidgets('X ends the game after the confirm and shows the result', (tester) async {
    await pumpBoard(tester);
    await tester.tap(find.byTooltip('أنهي الجيم'));
    await tester.pump(const Duration(milliseconds: 300));
    // Figma `Popup icon motion`: the X's icon flies in while the dialog pops.
    expect(find.byType(PopupIconMotion), findsOneWidget);
    expect(find.byType(Icon3D), findsWidgets);
    await settle(tester);
    expect(find.text('تنهي الجيم؟'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'أنهي الجيم'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('تعادل!'), findsOneWidget);
    expect(find.text('العب تاني'), findsOneWidget);
  });

  testWidgets('the winner screen names the team and the difference', (tester) async {
    final cubit = await pumpBoard(tester);
    cubit
      ..adjustScore(TeamSide.a, 6)
      ..adjustScore(TeamSide.b, 2)
      ..endGame();
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('الفايز'), findsOneWidget);
    expect(find.text('كسبوا بـ 600 نقطة، والفرق 400 نقطة'), findsOneWidget);
    expect(find.byType(ConfettiWidget), findsOneWidget);
    // Figma loop A: the scene keeps moving (rain, fireworks, swaying icons).
    expect(find.byType(CelebrationEffects), findsOneWidget);
    expect(find.byType(CelebrationSway), findsNWidgets(6));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the winner scene reaches every edge on 16:9 and tablet screens', (tester) async {
    final cubit = await pumpBoard(tester);
    cubit
      ..adjustScore(TeamSide.a, 6)
      ..endGame();
    await settle(tester);
    // The shade on the start side (the right in Arabic) is the scene's edge.
    final shade = find.descendant(
      of: find.byType(ResultView),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.decoration is BoxDecoration &&
            (w.decoration as BoxDecoration).gradient is LinearGradient,
      ),
    );
    for (final size in const [Size(1600, 900), Size(1200, 900)]) {
      tester.view.physicalSize = size;
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      final rect = tester.getRect(shade);
      expect(rect.top, lessThanOrEqualTo(0));
      expect(rect.bottom, greaterThanOrEqualTo(size.height));
      expect(rect.right, greaterThanOrEqualTo(size.width));
      expect(find.text('الفايز'), findsOneWidget);
    }
  });

  testWidgets('the game sounds: a cell, a helper, the points, nobody, the red timer and the win', (tester) async {
    final sounds = SilentSoundPlayer();
    di.registerSingleton<SoundPlayer>(sounds);
    final cubit = await pumpBoard(tester);
    expect(sounds.musicMutes, 1, reason: 'no music on the board');

    await openCell(tester, cubit, 'c0', 200);
    cubit.useHelper(HelperId.twoAnswers);
    await settle(tester);
    cubit.award(const AwardToTeam(TeamSide.a));
    await settle(tester);
    await openCell(tester, cubit, 'c1', 200);
    cubit.award(const NoWinner());
    await settle(tester);
    expect(
      sounds.played,
      containsAllInOrder([
        SoundEffect.cellOpen,
        SoundEffect.helper,
        SoundEffect.correct,
        SoundEffect.cellOpen,
        SoundEffect.wrong,
      ]),
    );

    // The timer passes the warning time: red, with one sound.
    // The sound starts 7 seconds before the red, so it ends as the red comes.
    await openCell(tester, cubit, 'c2', 200);
    sounds.played.clear();
    final soundAt = GameConfig().questionWarnSeconds - GameSounds.timeWarningLeadSeconds;
    for (var i = 0; i < soundAt; i++) {
      cubit.tick();
      await tester.pump();
    }
    expect(sounds.played.where((e) => e == SoundEffect.timeWarning), hasLength(1));
    expect(cubit.state.active!.elapsedSeconds, lessThan(GameConfig().questionWarnSeconds), reason: 'not red yet');
    for (var i = soundAt; i < GameConfig().questionWarnSeconds; i++) {
      cubit.tick();
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(sounds.played.where((e) => e == SoundEffect.timeWarning), hasLength(1));
    final seconds = cubit.state.active!.elapsedSeconds;
    expect(seconds, greaterThanOrEqualTo(GameConfig().questionWarnSeconds));
    final clock = find.descendant(
      of: find.byType(QuestionView),
      matching: find.byWidgetPredicate((w) => w is Text && RegExp(r'^\d\d:\d\d$').hasMatch(w.data ?? '')),
    );
    final time = tester.widget<Text>(clock);
    expect(time.data, CallFriendCard.clock(seconds));
    expect(time.style?.color, AppColors.error);

    cubit.endGame();
    await settle(tester);
    expect(sounds.played.last, SoundEffect.win, reason: 'the first team has 200');
  });

  testWidgets('the game sounds: the answer, the end of a call, and a helper card closed unused', (tester) async {
    final sounds = SilentSoundPlayer();
    di.registerSingleton<SoundPlayer>(sounds);
    final cubit = await pumpBoard(tester);
    await openCell(tester, cubit, 'c0', 200);

    // A helper card closed with its X: the exit sound, and it is not used.
    sounds.played.clear();
    await tester.tap(onSide('إجابتين'));
    await settle(tester);
    expect(find.descendant(of: find.byType(HelperRevealCard), matching: find.byTooltip('اقفل')), findsNothing);
    await tester.tapAt(const Offset(4, 4));
    await settle(tester);
    expect(sounds.played, contains(SoundEffect.helperExit));
    expect(sounds.played, isNot(contains(SoundEffect.helper)));

    sounds.played.clear();
    cubit.useHelper(HelperId.callFriend);
    cubit.startCallFriend();
    await tester.pump();
    cubit.endCallFriend();
    await tester.pump();
    cubit.showAnswer();
    await tester.pump();
    expect(sounds.played, containsAllInOrder([SoundEffect.callEnd, SoundEffect.answerReveal]));
  });

  testWidgets('Franco: the board and a question lay out', (tester) async {
    final cubit = await pumpBoard(
      tester,
      locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
    );
    expect(tester.takeException(), isNull);
    await openCell(tester, cubit, 'c0', 600);
    expect(tester.takeException(), isNull);
    expect(find.text('El egaba'), findsOneWidget);
  });
}
