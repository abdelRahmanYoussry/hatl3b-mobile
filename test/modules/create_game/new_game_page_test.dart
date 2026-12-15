import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/free_game_gate_page.dart';
import 'package:hatl3ab/modules/create_game/bloc/new_game_cubit.dart';
import 'package:hatl3ab/modules/create_game/new_game_page.dart';
import 'package:hatl3ab/modules/create_game/widgets/new_game/catalog_category_card.dart';
import 'package:hatl3ab/modules/create_game/widgets/new_game/split_teams_dialog.dart';
import 'package:hatl3ab/core/motion/icon_shake.dart';
import 'package:hatl3ab/core/widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';
import 'package:hatl3ab/modules/create_game/widgets/new_game/trial_question_dialog.dart';
import 'package:hatl3ab/modules/game/board_page.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:hatl3ab/modules/shop/bloc/shop_cubit.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';

import '../auth/account_pages_test.dart' show settle;
import '../auth/account_test_kit.dart';
import '../home/home_test_kit.dart' show pumpScreen, smallPhone;
import '../game/game_test_kit.dart' show registerGameCubit;
import '../shop/shop_cubit_test.dart' as shop show FakeCatalogRepo, FakePurchaseRepo;
import 'new_game_cubit_test.dart' show FakeCatalogRepo, FakeOnlineGamesRepo;

void main() {
  late FakeCatalogRepo catalogRepo;
  late FakeOnlineGamesRepo onlineRepo;

  setUp(() async {
    await setUpAccountDi();
    di.registerSingleton<GameConfig>(GameConfig());
    di.registerLazySingleton<GamesRepo>(() => LocalGamesRepo(cacheHelper: di<CacheHelper>()));
    catalogRepo = FakeCatalogRepo();
    onlineRepo = FakeOnlineGamesRepo();
    registerGameCubit(onlineGamesRepo: onlineRepo);
  });

  Future<NewGameCubit> pumpPage(WidgetTester tester) async {
    final cubit = NewGameCubit(
      catalogRepo: catalogRepo,
      onlineGamesRepo: onlineRepo,
      gamesRepo: di<GamesRepo>(),
      baseConfig: di<GameConfig>(),
    );
    await pumpScreen(tester, BlocProvider(create: (_) => cubit..load(), child: const NewGamePage()));
    await settle(tester);
    return cubit;
  }

  Future<void> pickSix(WidgetTester tester) async {
    await tester.tap(find.text('عشوائي'));
    await settle(tester);
  }

  testWidgets('step 1: pick categories, the side list and «التالي»', (tester) async {
    final cubit = await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('اختار 6 فئات'), findsOneWidget);
    expect(find.text('1 من 2'), findsOneWidget);
    expect(find.text('رياضة'), findsOneWidget);

    await tester.tap(find.text('كورة'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    // Figma `Category fly`: its picture flies to the side list, then goes.
    final flight = find.byWidgetPredicate((w) => w.runtimeType.toString() == '_Flight');
    expect(flight, findsOneWidget);
    await settle(tester);
    expect(flight, findsNothing);
    expect(cubit.state.selectedCategoryIds, ['c0']);
    expect(find.bySemanticsLabel('شيل كورة'), findsOneWidget);

    // Tapping it on the side removes it.
    await tester.tap(find.bySemanticsLabel('شيل كورة'));
    await settle(tester);
    expect(cubit.state.selectedCategoryIds, isEmpty);

    await pickSix(tester);
    expect(cubit.state.selectedCategoryIds, hasLength(6));
    await tester.tap(find.text('التالي'));
    await settle(tester);
    expect(find.text('الفرق والمساعدات'), findsOneWidget);
    expect(find.text('2 من 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a category with no games left cannot be picked', (tester) async {
    final cubit = await pumpPage(tester);
    await tester.scrollUntilVisible(
      find.text('خلصت'),
      100,
      scrollable: find.ancestor(of: find.byType(CatalogCategoryCard).first, matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.text('خلصت'));
    await settle(tester);
    expect(cubit.state.selectedCategoryIds, isEmpty);
  });

  testWidgets('search keeps only matching categories', (tester) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextField).first, 'تنس');
    await settle(tester);
    expect(find.byType(CatalogCategoryCard), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await settle(tester);
    expect(find.text('مفيش فئات مطابقة للبحث'), findsOneWidget);
  });

  testWidgets('the trial question: reveal the answer, then pick the category', (tester) async {
    final cubit = await pumpPage(tester);
    await tester.tap(find.text('جرّب').first);
    await settle(tester);
    expect(find.byType(TrialQuestionDialog), findsOneWidget);
    expect(find.text('سؤال تجريبي'), findsOneWidget);
    final preview = cubit.state.preview.data!;
    expect(find.text(preview.question.text), findsOneWidget);
    expect(find.text(preview.answer.text), findsNothing);

    await tester.tap(find.text('اظهر الإجابة'));
    await settle(tester);
    expect(find.text(preview.answer.text), findsOneWidget);

    await tester.tap(find.text('اختار الفئة دي'));
    await settle(tester);
    expect(find.byType(TrialQuestionDialog), findsNothing);
    expect(cubit.state.selectedCategoryIds, [cubit.state.previewCategoryId]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('step 2: names, helpers and the team split', (tester) async {
    final cubit = await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);

    expect(cubit.state.gameName, startsWith('جيم '));
    expect(cubit.state.teamBName, 'الفريق التاني');
    // Three helpers each by default: dropping one frees a place.
    expect(cubit.state.isFormComplete, isTrue);
    // Three picked: the other two are disabled.
    expect(cubit.state.teamAHelpers, isNot(contains(HelperId.benchPlayer)));
    await tester.tap(find.bySemanticsLabel('اقعد على جنب').first, warnIfMissed: false);
    await settle(tester);
    expect(cubit.state.teamAHelpers, isNot(contains(HelperId.benchPlayer)), reason: 'disabled at 3');
    await tester.tap(find.bySemanticsLabel('كلّم صاحبك').first);
    await settle(tester);
    expect(cubit.state.teamAHelpers, isNot(contains(HelperId.callFriend)));
    expect(cubit.state.isFormComplete, isFalse);
    // One unpicked: the others are active again.
    await tester.tap(find.bySemanticsLabel('اقعد على جنب').first);
    await settle(tester);
    expect(cubit.state.teamAHelpers, contains(HelperId.benchPlayer));
    await tester.tap(find.bySemanticsLabel('اقعد على جنب').first);
    await settle(tester);

    await tester.tap(find.text('قسّملي الفرق'));
    await tester.pump(const Duration(milliseconds: 500));
    // Figma `Dice roll` 1: the dice flies into the popup's header.
    expect(find.byType(PopupIconMotion), findsOneWidget);
    await settle(tester);
    expect(find.byType(SplitTeamsDialog), findsOneWidget);
    final fields = find.descendant(of: find.byType(SplitTeamsDialog), matching: find.byType(TextField));
    for (final (i, name) in ['نور', 'كريم', 'منى', 'أحمد'].indexed) {
      await tester.enterText(fields.at(i), name);
    }
    await settle(tester);
    await tester.tap(find.text('قسّم الفرق'));
    await settle(tester);
    expect(find.text('اتفقنا'), findsOneWidget);
    // «قسّم تاني» rolls its dice on every split.
    expect(find.byType(IconShake), findsOneWidget);
    await tester.tap(find.text('قسّم تاني'));
    await settle(tester);
    expect(cubit.state.teamAPlayers.length + cubit.state.teamBPlayers.length, 4);
    expect(cubit.state.teamAPlayers.length + cubit.state.teamBPlayers.length, 4);
    await tester.tap(find.text('اتفقنا'));
    await settle(tester);
    expect(find.byType(SplitTeamsDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // The landscape keyboard takes about three quarters of the height.
  /// The landscape keyboard: most of the height, covering the navigation bar
  /// (its padding drops to 0 while the keyboard is up, as on a phone).
  void showKeyboard(WidgetTester tester) {
    tester.view.viewInsets = FakeViewPadding(bottom: tester.view.physicalSize.height * .74);
    tester.view.padding = FakeViewPadding(top: tester.view.padding.top);
  }

  void hideKeyboard(WidgetTester tester) {
    tester.view.resetViewInsets();
    if (smallPhone) tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  }

  testWidgets('the landscape keyboard (most of the height) overflows nothing', (tester) async {
    await pumpPage(tester);
    showKeyboard(tester);
    await settle(tester);
    expect(tester.takeException(), isNull);

    await pickSix(tester);
    hideKeyboard(tester);
    await settle(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    showKeyboard(tester);
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone shorter than the design (bars taken out) overflows nothing', (tester) async {
    final cubit = await pumpPage(tester);
    tester.view.physicalSize = const Size(844, 330);
    await settle(tester);
    expect(tester.takeException(), isNull);

    cubit.fillRandomCategories();
    await settle(tester);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back on step 2 returns to the categories', (tester) async {
    await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    await tester.tap(find.byTooltip('رجوع'));
    await settle(tester);
    expect(find.text('اختار 6 فئات'), findsOneWidget);
  });

  testWidgets('a guest pressing «ابدأ اللعب» sees the free game gate', (tester) async {
    await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    await tester.tap(find.text('ابدأ اللعب'));
    await settle(tester);
    expect(find.byType(FreeGameGatePage), findsOneWidget);
    expect(onlineRepo.started, isNull);
  });

  testWidgets('signed in with no games: the balance dialog, nothing starts', (tester) async {
    await di<AccountCubit>().signIn(email: 'mona@example.com', password: 'secret123');
    onlineRepo.balance = const Right(GameBalance(paidGames: 0, freeGames: 0));
    await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    await tester.tap(find.text('ابدأ اللعب'));
    await settle(tester);
    expect(find.text('رصيدك خلص'), findsOneWidget);
    expect(onlineRepo.started, isNull);
  });

  testWidgets('no games with the shop: buy in the popup, then the game starts', (tester) async {
    final purchases = shop.FakePurchaseRepo();
    di.registerFactory(
      () => ShopCubit(catalogRepo: shop.FakeCatalogRepo(), purchaseRepo: purchases, onlineGamesRepo: onlineRepo),
    );
    await di<AccountCubit>().signIn(email: 'mona@example.com', password: 'secret123');
    onlineRepo.balance = const Right(GameBalance(paidGames: 0, freeGames: 0));
    await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    await tester.tap(find.text('ابدأ اللعب'));
    await settle(tester);
    expect(find.text('رصيدك خلص!'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('50 جنيه'));
    await settle(tester);
    onlineRepo.balance = const Right(GameBalance(paidGames: 1, freeGames: 0));
    purchases.outcomesController.add(
      const PurchaseOutcome(status: PurchaseOutcomeStatus.credited, productId: 'android.p1', gamesAdded: 1, balance: 1),
    );
    await settle(tester);
    expect(onlineRepo.started, isNull);
    await tester.tap(find.descendant(of: find.byType(AppAlertDialog), matching: find.text('ابدأ اللعب')));
    await settle(tester);
    expect(onlineRepo.started, isNotNull);
    expect(find.byType(BoardPage), findsOneWidget);
  });

  testWidgets('signed in with games: starts on the server and opens the board', (tester) async {
    await di<AccountCubit>().signIn(email: 'mona@example.com', password: 'secret123');
    await pumpPage(tester);
    await pickSix(tester);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    await tester.tap(find.text('ابدأ اللعب'));
    await settle(tester);
    expect(onlineRepo.started, isNotNull);
    expect(onlineRepo.started!.categoryIds, hasLength(6));
    expect(find.byType(BoardPage), findsOneWidget);
  });

  testWidgets('Franco mirrors the page', (tester) async {
    final cubit = NewGameCubit(
      catalogRepo: catalogRepo,
      onlineGamesRepo: onlineRepo,
      gamesRepo: di<GamesRepo>(),
      baseConfig: di<GameConfig>(),
    );
    await pumpScreen(
      tester,
      BlocProvider(create: (_) => cubit..load(), child: const NewGamePage()),
      locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'),
    );
    await settle(tester);
    expect(find.text('Ekhtar 6 fe2at'), findsOneWidget);
    expect(find.text('Kora'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
