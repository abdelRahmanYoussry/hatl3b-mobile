import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/navigation/nav.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/shop/bloc/shop_cubit.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';
import 'package:hatl3ab/modules/shop/models/purchase_record.dart';
import 'package:hatl3ab/modules/shop/packages_page.dart';

import '../auth/account_pages_test.dart' show settle;
import '../home/home_test_kit.dart' show pumpScreen, setUpScreenDi;
import 'shop_cubit_test.dart' show FakeCatalogRepo, FakeOnlineGamesRepo, FakePurchaseRepo;

/// 1 game 100, 2 games 150, 3 games 200 (EGP), as in the Figma frames.
GamePackage figmaPack(int games, double price) => GamePackage(
      id: 'p$games',
      gamesCount: games,
      iosProductId: 'ios.p$games',
      androidProductId: 'android.p$games',
      priceAmount: price,
      currency: 'EGP',
      sort: games,
    );

final figmaPacks = [figmaPack(3, 200), figmaPack(1, 100), figmaPack(2, 150)];

PurchaseRecord record(String id, int games, double price, {bool refunded = false, int day = 30}) => PurchaseRecord(
      id: id,
      gamesCount: games,
      priceAmount: price,
      currency: 'EGP',
      refunded: refunded,
      createdAt: DateTime(2026, 11, day, 12),
    );

void main() {
  late FakeCatalogRepo catalog;
  late FakePurchaseRepo purchases;
  late FakeOnlineGamesRepo games;

  setUp(() async {
    await setUpScreenDi();
    catalog = FakeCatalogRepo()..packages = Right(figmaPacks);
    purchases = FakePurchaseRepo();
    games = FakeOnlineGamesRepo()..balance = const Right(GameBalance(paidGames: 3, freeGames: 0));
    di.registerFactory(() => ShopCubit(catalogRepo: catalog, purchaseRepo: purchases, onlineGamesRepo: games));
  });

  Future<void> pumpRoute(WidgetTester tester, Nav nav, {Locale locale = const Locale('ar')}) async {
    await pumpScreen(tester, Builder(builder: nav.getWidget), locale: locale);
    await settle(tester);
  }

  Future<void> outcome(WidgetTester tester, PurchaseOutcome o) async {
    purchases.outcomesController.add(o);
    await settle(tester);
  }

  group('رصيدي', () {
    testWidgets('the balance, the free game played and the history', (tester) async {
      purchases.history = Right([
        record('a', 3, 200),
        record('b', 2, 150, refunded: true, day: 20),
      ]);
      await pumpRoute(tester, Nav.balance);
      expect(tester.takeException(), isNull);
      expect(find.text('رصيدي'), findsOneWidget);
      expect(find.text('3 جيمات'), findsWidgets);
      expect(find.text('الجيم المجاني: اتلعب'), findsOneWidget);
      expect(find.text('سجل المشتريات'), findsOneWidget);
      expect(find.text('200 جنيه'), findsOneWidget);
      expect(find.text('30 نوفمبر 2026'), findsOneWidget);
      expect(find.text('تم'), findsOneWidget);
      expect(find.text('اترجع'), findsOneWidget);
    });

    testWidgets('owing a game after a refund, and no purchases yet', (tester) async {
      games.balance = const Right(GameBalance(paidGames: -1, freeGames: 0));
      await pumpRoute(tester, Nav.balance);
      expect(tester.takeException(), isNull);
      expect(find.text('0 جيم'), findsOneWidget);
      expect(find.text('عليك جيم واحد. هيتخصم من الشراء الجاي'), findsOneWidget);
      expect(find.text('لسه ماشتريتش جيمات'), findsOneWidget);
    });

    testWidgets('«اشتري جيمات» opens the packages', (tester) async {
      await pumpRoute(tester, Nav.balance);
      await tester.tap(find.text('اشتري جيمات'));
      await settle(tester);
      expect(find.byType(PackagesPage), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Franco', (tester) async {
      purchases.history = Right([record('a', 3, 200)]);
      await pumpRoute(tester, Nav.balance, locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'));
      expect(tester.takeException(), isNull);
      expect(find.text('Raseedy'), findsOneWidget);
      expect(find.text('200 geneh'), findsOneWidget);
    });
  });

  group('اشتري جيمات', () {
    testWidgets('our packages show while the store prices load, then the prices', (tester) async {
      purchases.pricesGate = Completer<void>();
      await pumpRoute(tester, Nav.packages);
      expect(tester.takeException(), isNull);
      expect(find.text('جيم واحد'), findsOneWidget);
      expect(find.text('100 جنيه'), findsNothing);

      purchases.pricesGate!.complete();
      await settle(tester);
      expect(find.text('100 جنيه'), findsOneWidget);
      expect(find.text('150 جنيه'), findsOneWidget);
      expect(find.text('200 جنيه'), findsOneWidget);
      expect(find.text('67 جنيه للجيم'), findsOneWidget);
      expect(find.text('أوفر'), findsOneWidget);
      expect(find.text('3 جيمات'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('paid and credited: the success message with the new balance', (tester) async {
      await pumpRoute(tester, Nav.packages);
      await tester.tap(find.text('200 جنيه'));
      await settle(tester);
      expect(purchases.bought, ['android.p3']);

      await outcome(
        tester,
        const PurchaseOutcome(
          status: PurchaseOutcomeStatus.credited,
          productId: 'android.p3',
          gamesAdded: 3,
          balance: 3,
        ),
      );
      expect(find.text('الدفع تمّ بنجاح!'), findsOneWidget);
      expect(find.text('3 جيمات اتضافوا لرصيدك. رصيدك دلوقتي 3 جيمات.'), findsOneWidget);
      expect(find.text('يلا نلعب'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('failed: «حاول تاني» buys the same package again', (tester) async {
      await pumpRoute(tester, Nav.packages);
      await tester.tap(find.text('100 جنيه'));
      await settle(tester);
      await outcome(
        tester,
        const PurchaseOutcome(status: PurchaseOutcomeStatus.failed, productId: 'android.p1', failure: ServerFailure('x')),
      );
      expect(find.text('أوبس! الدفع ماتمّش'), findsOneWidget);
      await tester.tap(find.text('حاول تاني'));
      await settle(tester);
      expect(purchases.bought, ['android.p1', 'android.p1']);
    });

    testWidgets('pending, or failed but kept to retry: «بنأكد الدفع مع المتجر»', (tester) async {
      await pumpRoute(tester, Nav.packages);
      await outcome(tester, const PurchaseOutcome(status: PurchaseOutcomeStatus.pending, productId: 'android.p1'));
      expect(find.text('بنأكد الدفع مع المتجر'), findsOneWidget);
      await tester.tap(find.text('تمام'));
      await settle(tester);

      await outcome(
        tester,
        const PurchaseOutcome(status: PurchaseOutcomeStatus.failed, productId: 'android.p1', willRetry: true),
      );
      expect(find.text('بنأكد الدفع مع المتجر'), findsOneWidget);
      expect(find.text('أوبس! الدفع ماتمّش'), findsNothing);
    });

    testWidgets('closing the payment sheet shows nothing', (tester) async {
      await pumpRoute(tester, Nav.packages);
      await outcome(tester, const PurchaseOutcome(status: PurchaseOutcomeStatus.canceled, productId: 'android.p1'));
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('the store failing shows the failure', (tester) async {
      purchases.shopResult = const Left(NetworkFailure());
      await pumpRoute(tester, Nav.packages);
      expect(find.text('النت فصل!'), findsOneWidget);
      // «جرّب تاني» shows whole, above the page padding and the bars.
      final view = tester.view;
      expect(
        tester.getRect(find.byType(AppButton)).bottom,
        lessThanOrEqualTo(view.physicalSize.height - view.padding.bottom - 16),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('Franco', (tester) async {
      await pumpRoute(tester, Nav.packages, locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'));
      expect(tester.takeException(), isNull);
      expect(find.text('Eshtery gemat'), findsOneWidget);
      expect(find.text('200 geneh'), findsOneWidget);
      expect(find.text('Awfar'), findsOneWidget);
    });
  });

  testWidgets('رصيدك خلص! (popup): the packages and the in-game success', (tester) async {
    await pumpScreen(tester, const SizedBox());
    final result = Nav.outOfGames.dialog<bool>(Nav.mainNavKey.currentContext!);
    await settle(tester);
    expect(find.text('رصيدك خلص!'), findsOneWidget);
    expect(find.text('أوفر'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('150 جنيه'));
    await settle(tester);
    await outcome(
      tester,
      const PurchaseOutcome(status: PurchaseOutcomeStatus.credited, productId: 'android.p2', gamesAdded: 2, balance: 2),
    );
    expect(find.text('جيمين اتضافوا لرصيدك. والجيم ده هيتخصم منهم.'), findsOneWidget);
    await tester.tap(find.text('ابدأ اللعب'));
    await settle(tester);
    expect(await result, isTrue);
    expect(find.text('رصيدك خلص!'), findsNothing);
  });
}
