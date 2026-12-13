import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/store_gateway.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';
import 'package:hatl3ab/modules/shop/models/shop_package.dart';
import 'package:hatl3ab/modules/shop/repo/store_purchase_repo.dart';
import 'package:supabase/supabase.dart' show FunctionException;

import '../../core/remote/fake_supabase_gateway.dart';

class FakeStoreGateway implements StoreGateway {
  FakeStoreGateway(this.platform);

  @override
  final StorePlatform platform;
  bool available = true;
  final Map<String, String> prices = {};
  final List<(String, String)> bought = [];
  final List<StorePurchase> finished = [];
  final StreamController<StorePurchase> updates = StreamController.broadcast();

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<List<StoreProduct>> loadProducts(Set<String> ids) async => [
        for (final id in ids)
          if (prices.containsKey(id)) StoreProduct(id: id, price: prices[id]!, rawPrice: 1, currencyCode: 'EGP'),
      ];

  @override
  Future<void> buy(String productId, {required String userId}) async => bought.add((productId, userId));

  @override
  Stream<StorePurchase> get purchases => updates.stream;

  @override
  Future<void> finish(StorePurchase purchase) async => finished.add(purchase);
}

GamePackage pack(int games) => GamePackage(
      id: 'p$games',
      gamesCount: games,
      iosProductId: 'hatl3ab_games_$games',
      androidProductId: 'hatl3ab_games_$games',
      priceAmount: 0,
      currency: 'EGP',
      sort: games,
    );

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

void main() {
  late FakeSupabaseGateway gateway;
  late FakeStoreGateway store;
  late StorePurchaseRepo repo;
  late List<PurchaseOutcome> outcomes;

  void setUpFor(StorePlatform platform) {
    gateway = FakeSupabaseGateway()..userId = 'user-1';
    store = FakeStoreGateway(platform);
    repo = StorePurchaseRepo(store: store, gateway: gateway);
    outcomes = [];
    repo.outcomes.listen(outcomes.add);
    repo.start();
  }

  Future<void> deliver(StorePurchase purchase) async {
    store.updates.add(purchase);
    await pumpEventQueue();
  }

  group('loadShop', () {
    setUp(() => setUpFor(StorePlatform.android));

    test('keeps packages the store sells, with the store price', () async {
      store.prices.addAll({'hatl3ab_games_1': 'EGP 50.00', 'hatl3ab_games_3': 'EGP 120.00'});
      final shop = valueOf(await repo.loadShop([pack(1), pack(2), pack(3)]));
      expect(shop.map((s) => (s.gamesCount, s.price)), [(1, 'EGP 50.00'), (3, 'EGP 120.00')]);
      expect(shop.first.currency, 'EGP');
      expect(shop.first.rawPrice, 1);
    });

    test('store not available on the device', () async {
      store.available = false;
      final result = await repo.loadShop([pack(1)]);
      expect(result.fold((f) => (f as BackendFailure).error, (_) => null), BackendError.storeNotAvailable);
    });
  });

  group('getHistory', () {
    setUp(() => setUpFor(StorePlatform.android));

    test('own verified purchases, newest first, refunds marked', () async {
      gateway.tables['purchases'] = [
        {'id': 'a', 'user_id': 'user-1', 'games_count': 1, 'price_amount': '100.00', 'currency': 'EGP',
         'status': 'verified', 'created_at': '2026-11-12T10:00:00Z'},
        {'id': 'b', 'user_id': 'user-1', 'games_count': 2, 'price_amount': 150, 'currency': 'EGP',
         'status': 'refunded', 'created_at': '2026-12-02T10:00:00Z'},
        {'id': 'c', 'user_id': 'user-2', 'games_count': 3, 'price_amount': 200, 'currency': 'EGP',
         'status': 'verified', 'created_at': '2026-12-03T10:00:00Z'},
      ];
      final history = valueOf(await repo.getHistory());
      expect(history.map((r) => r.id), ['b', 'a']);
      expect(history.first.refunded, isTrue);
      expect(history.last.refunded, isFalse);
      expect(history.last.priceAmount, 100);
      expect(history.last.createdAt, DateTime.utc(2026, 11, 12, 10));
    });

    test('needs a signed-in player', () async {
      gateway.userId = null;
      expect((await repo.getHistory()).fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
    });
  });

  test('buy opens the store with the player id', () async {
    setUpFor(StorePlatform.ios);
    final package = ShopPackage(package: pack(3), productId: 'hatl3ab_games_3', price: 'EGP 120.00');
    expect((await repo.buy(package)).isRight(), isTrue);
    expect(store.bought, [('hatl3ab_games_3', 'user-1')]);

    gateway.userId = null;
    expect((await repo.buy(package)).fold((f) => f, (_) => null), isA<UnauthorizedFailure>());
  });

  group('android purchase', () {
    setUp(() => setUpFor(StorePlatform.android));
    const purchase = StorePurchase(
      platform: StorePlatform.android,
      productId: 'hatl3ab_games_3',
      status: StorePurchaseStatus.purchased,
      purchaseToken: 'token-1',
    );

    test('is confirmed by the server, then credited', () async {
      gateway.functionResults['verify-purchase'] = {'credited': true, 'games_added': 3, 'balance': 3};
      await deliver(purchase);

      expect(gateway.lastFunctionBody, {'platform': 'android', 'product_id': 'hatl3ab_games_3', 'purchase_token': 'token-1'});
      expect(outcomes.single.status, PurchaseOutcomeStatus.credited);
      expect((outcomes.single.gamesAdded, outcomes.single.balance), (3, 3));
      expect(store.finished, [purchase]);
    });

    test('no internet: the purchase stays open to be checked again', () async {
      gateway.nextError = Exception('ClientException: Failed host lookup');
      await deliver(purchase);

      expect(outcomes.single.status, PurchaseOutcomeStatus.failed);
      expect(outcomes.single.failure, isA<NetworkFailure>());
      expect(outcomes.single.willRetry, isTrue);
      expect(store.finished, isEmpty);
    });

    test('a purchase the server rejects for good is closed', () async {
      gateway.nextError = const FunctionException(status: 403, details: {'error': 'purchase_wrong_user'});
      await deliver(purchase);

      expect((outcomes.single.failure as BackendFailure).error, BackendError.purchaseWrongUser);
      expect(outcomes.single.willRetry, isFalse);
      expect(store.finished, [purchase]);
    });

    test('store temporarily down: kept open', () async {
      gateway.nextError = const FunctionException(status: 503, details: {'error': 'store_unavailable'});
      await deliver(purchase);
      expect(outcomes.single.willRetry, isTrue);
      expect(store.finished, isEmpty);
    });
  });

  test('ios purchase sends the transaction id', () async {
    setUpFor(StorePlatform.ios);
    gateway.functionResults['verify-purchase'] = {'credited': false, 'balance': 4};
    await deliver(const StorePurchase(
      platform: StorePlatform.ios,
      productId: 'hatl3ab_games_1',
      status: StorePurchaseStatus.purchased,
      transactionId: '2000000000000001',
    ));
    expect(gateway.lastFunctionBody, {'platform': 'ios', 'transaction_id': '2000000000000001'});
    expect(outcomes.single.status, PurchaseOutcomeStatus.credited);
    expect(outcomes.single.balance, 4);
  });

  group('store states', () {
    setUp(() => setUpFor(StorePlatform.android));

    test('pending: reported, not verified, not finished', () async {
      await deliver(const StorePurchase(platform: StorePlatform.android, productId: 'hatl3ab_games_1', status: StorePurchaseStatus.pending));
      expect(outcomes.single.status, PurchaseOutcomeStatus.pending);
      expect(gateway.calls, isEmpty);
      expect(store.finished, isEmpty);
    });

    test('canceled and error: reported and finished, never verified', () async {
      await deliver(const StorePurchase(platform: StorePlatform.android, productId: 'hatl3ab_games_1', status: StorePurchaseStatus.canceled));
      await deliver(const StorePurchase(
          platform: StorePlatform.android, productId: 'hatl3ab_games_1', status: StorePurchaseStatus.error, errorMessage: 'declined'));
      expect(outcomes.map((o) => o.status), [PurchaseOutcomeStatus.canceled, PurchaseOutcomeStatus.failed]);
      expect(gateway.calls, isEmpty);
      expect(store.finished, hasLength(2));
    });

    test('stop ends listening', () async {
      await repo.stop();
      await deliver(const StorePurchase(platform: StorePlatform.android, productId: 'hatl3ab_games_1', status: StorePurchaseStatus.pending));
      expect(outcomes, isEmpty);
    });
  });
}
