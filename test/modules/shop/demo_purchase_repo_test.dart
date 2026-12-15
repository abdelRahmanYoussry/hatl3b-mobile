import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/shop/repo/demo_purchase_repo.dart';

import '../../core/remote/fake_supabase_gateway.dart';

const _one = GamePackage(
  id: 'p1',
  gamesCount: 1,
  iosProductId: 'ios.p1',
  androidProductId: 'hatl3ab_games_1',
  priceAmount: 100,
  currency: 'EGP',
  sort: 1,
);

void main() {
  test('the demo shop sells the server packages at their reference price', () async {
    final shop = (await DemoPurchaseRepo(gateway: FakeSupabaseGateway()).loadShop(const [_one])).getOrElse(() => []);
    expect(shop, hasLength(1));
    expect(shop.single.productId, 'hatl3ab_games_1');
    expect(shop.single.rawPrice, 100);
    expect(shop.single.isEgp, isTrue);
  });

  test('a demo purchase is credited by the server: games added, and it is in the history', () async {
    final gateway = FakeSupabaseGateway()
      ..userId = 'u1'
      ..functionResults['verify-purchase'] = {'credited': true, 'games_added': 1, 'balance': 4};
    final repo = DemoPurchaseRepo(gateway: gateway, delay: Duration.zero);
    final shop = (await repo.loadShop(const [_one])).getOrElse(() => []);
    final outcome = repo.outcomes.first;
    expect((await repo.buy(shop.single)).isRight(), isTrue);
    final result = await outcome;
    expect(gateway.lastFunctionBody, {'platform': 'demo', 'product_id': 'hatl3ab_games_1'});
    expect(result.status, PurchaseOutcomeStatus.credited);
    expect(result.gamesAdded, 1);
    expect(result.balance, 4);

    gateway.tables['purchases'] = [
      {'id': 'pu1', 'user_id': 'u1', 'games_count': 1, 'price_amount': 100, 'currency': 'EGP', 'status': 'verified', 'created_at': '2026-12-15T10:00:00Z'},
    ];
    expect((await repo.getHistory()).getOrElse(() => []), hasLength(1));
  });

  test('the server refuses (no demo there): the purchase fails, nothing is added', () async {
    final gateway = FakeSupabaseGateway()
      ..userId = 'u1'
      ..nextError = Exception('demo_disabled');
    final repo = DemoPurchaseRepo(gateway: gateway, delay: Duration.zero);
    final shop = (await repo.loadShop(const [_one])).getOrElse(() => []);
    final outcome = repo.outcomes.first;
    await repo.buy(shop.single);
    final result = await outcome;
    expect(result.status, PurchaseOutcomeStatus.failed);
    expect(result.failure, isA<Failure>());
    expect(result.gamesAdded, 0);
  });
}
