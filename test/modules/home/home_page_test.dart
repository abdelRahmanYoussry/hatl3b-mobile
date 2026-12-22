import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/core/app/app_bloc.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';
import 'package:hatl3ab/modules/home/home_page.dart';
import 'package:hatl3ab/modules/home/widgets/category_wheel.dart';
import 'package:hatl3ab/modules/settings/settings_page.dart';
import 'package:hatl3ab/modules/how_to_play/how_to_play_page.dart';

import 'home_test_kit.dart';

void main() {
  setUp(setUpScreenDi);
  tearDown(di.reset);

  testWidgets('a guest sees «سجّل دخول», «يلا نلعب!» and the cards', (tester) async {
    var newGame = 0;
    var myGames = 0;
    await pumpScreen(
      tester,
      HomePage(onNewGame: () => newGame++, onMyGames: () => myGames++),
      cubit: homeCubit(cards: homeCards())..load(),
    );

    expect(find.text('سجّل دخول'), findsOneWidget);
    expect(find.text('فئات جديدة'), findsOneWidget);
    expect(find.byType(ShowcaseCard), findsNWidgets(5));
    expect(find.text('كمّل الجيم'), findsNothing);

    // Figma `Showcase Card`: the art fills the card with 8 (of 132) around it.
    final card = find.byType(ShowcaseCard).first;
    final cardWidth = tester.getSize(card).width;
    final art = tester.getSize(find.descendant(of: card, matching: find.byType(ClipRRect)).first).width;
    expect(art / cardWidth, moreOrLessEquals(116 / 132, epsilon: 0.01));

    await tester.tap(find.text('يلا نلعب!'));
    await tester.tap(find.text('ألعابي'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(newGame, 1);
    expect(myGames, 1);
  });

  testWidgets('without internet the home shows «النت فصل!» and «جرّب تاني» loads again', (tester) async {
    final catalog = FakeCatalogRepo(const Left(NetworkFailure()));
    final cubit = HomeCubit(contentRepo: FakeContentRepo(), gamesRepo: FakeGamesRepo(), catalogRepo: catalog);
    await pumpScreen(tester, const HomePage(), cubit: cubit..load());
    await tester.pump();
    expect(find.text('النت فصل!'), findsOneWidget);
    expect(find.byType(CategoryWheel), findsNothing);

    catalog.answer = Right(homeCards());
    await tester.tap(find.text('جرّب تاني'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('النت فصل!'), findsNothing);
    expect(find.byType(ShowcaseCard), findsNWidgets(5));
  });

  testWidgets('without internet a game waiting on the device can still be opened', (tester) async {
    final cubit = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo([testGame()]),
      catalogRepo: FakeCatalogRepo(const Left(NetworkFailure())),
    );
    await pumpScreen(tester, const HomePage(), cubit: cubit..load());
    await tester.pump();
    expect(find.text('النت فصل!'), findsNothing);
    expect(find.text('كمّل الجيم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an unfinished game: «لعبة جديدة» is the main button, «كمّل الجيم» under it', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.google, displayName: 'أحمد');
    await pumpScreen(
      tester,
      const HomePage(),
      cubit: homeCubit(cards: homeCards(), games: [testGame()], balance: const GameBalance(paidGames: 3, freeGames: 0))
        ..load(),
    );

    AppButton button(String label) => tester.widget<AppButton>(find.widgetWithText(AppButton, label));
    expect(button('لعبة جديدة').variant, AppButtonVariant.primary);
    expect(button('كمّل الجيم').variant, AppButtonVariant.soft);
    expect(tester.getCenter(find.text('لعبة جديدة')).dy, lessThan(tester.getCenter(find.text('كمّل الجيم')).dy));
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('3 جيمات'), findsOneWidget);
  });

  testWidgets('tapping any card starts a new game with its category', (tester) async {
    final opened = <String>[];
    await pumpScreen(
      tester,
      HomePage(onCategory: (category) => opened.add(category.id)),
      cubit: homeCubit(cards: homeCards())..load(),
    );

    await tester.tap(find.text('أغاني'));
    await tester.pump(const Duration(milliseconds: 200));
    // A side card: its outer edge shows from behind the front card.
    final side = tester.getRect(find.ancestor(of: find.text('جغرافيا'), matching: find.byType(ShowcaseCard)));
    await tester.tapAt(Offset(side.left + 12, side.center.dy));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opened, ['c0', 'c1']);
  });

  testWidgets('with no games left a card does not open a game', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.google, displayName: 'أحمد');
    final opened = <String>[];
    await pumpScreen(
      tester,
      HomePage(onCategory: (category) => opened.add(category.id)),
      cubit: homeCubit(cards: homeCards(), balance: const GameBalance(paidGames: 0, freeGames: 0))..load(),
    );

    await tester.tap(find.text('أغاني'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opened, isEmpty);
    expect(find.text('رصيدك خلص'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('settings and how to play open from the home', (tester) async {
    await pumpScreen(tester, const HomePage(), cubit: homeCubit(cards: homeCards())..load());

    await tester.tap(find.byTooltip('الإعدادات'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SettingsPage), findsOneWidget);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    await tester.tap(find.byTooltip('إزاي تلعب'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HowToPlayPage), findsOneWidget);
  });

  testWidgets('Franco has no overflow', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.google, displayName: 'Ahmed');
    await pumpScreen(
      tester,
      const HomePage(),
      locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
      cubit: homeCubit(cards: homeCards(), games: [testGame()])..load(),
    );
    expect(find.text('Kammel el game'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
