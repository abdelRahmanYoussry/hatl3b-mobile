import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';
import 'package:hatl3ab/modules/shop/repo/demo_purchase_repo.dart';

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
    final shop = (await DemoPurchaseRepo().loadShop(const [_one])).getOrElse(() => []);
    expect(shop, hasLength(1));
    expect(shop.single.productId, 'hatl3ab_games_1');
    expect(shop.single.rawPrice, 100);
    expect(shop.single.isEgp, isTrue);
  });

  test('a demo purchase always ends credited', () async {
    final repo = DemoPurchaseRepo(delay: Duration.zero);
    final shop = (await repo.loadShop(const [_one])).getOrElse(() => []);
    final outcome = repo.outcomes.first;
    expect((await repo.buy(shop.single)).isRight(), isTrue);
    final result = await outcome;
    expect(result.status, PurchaseOutcomeStatus.credited);
    expect(result.gamesAdded, 1);
  });
}
