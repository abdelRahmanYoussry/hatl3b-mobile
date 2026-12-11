import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/catalog_section.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/content/models/game_settings.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/content/models/preview_question.dart';
import 'package:hatl3ab/modules/content/repo/catalog_repo.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';
import 'package:hatl3ab/modules/shop/bloc/shop_cubit.dart';
import 'package:hatl3ab/modules/shop/models/purchase_outcome.dart';
import 'package:hatl3ab/modules/shop/models/shop_package.dart';
import 'package:hatl3ab/modules/shop/repo/purchase_repo.dart';

GamePackage pkg(String id, int games) => GamePackage(
      id: id,
      gamesCount: games,
      iosProductId: 'ios.$id',
      androidProductId: 'android.$id',
      priceAmount: games * 50,
      currency: 'EGP',
      sort: games,
    );

final ours = [pkg('p1', 1), pkg('p5', 5)];
ShopPackage shop(GamePackage p) => ShopPackage(package: p, productId: p.androidProductId, price: 'EGP ${p.priceAmount}');

class FakeCatalogRepo implements CatalogRepo {
  Either<Failure, List<GamePackage>> packages = Right(ours);

  @override
  Future<Either<Failure, List<GamePackage>>> getPackages() async => packages;

  @override
  Future<Either<Failure, List<CatalogSection>>> getSections({bool forceRefresh = false}) => throw UnimplementedError();

  @override
  Future<Either<Failure, Map<String, int>>> getRemainingPlays() => throw UnimplementedError();

  @override
  Future<Either<Failure, List<HomeCategory>>> getHomeCategories() => throw UnimplementedError();

  @override
  Future<Either<Failure, PreviewQuestion>> getPreview(String categoryId) => throw UnimplementedError();

  @override
  Future<Either<Failure, GameSettings>> getSettings({bool forceRefresh = false}) => throw UnimplementedError();
}

class FakePurchaseRepo implements PurchaseRepo {
  final outcomesController = StreamController<PurchaseOutcome>.broadcast();
  final bought = <String>[];
  Either<Failure, void> buyResult = const Right(null);
  Either<Failure, List<ShopPackage>>? shopResult;

  @override
  void start() {}

  @override
  Future<void> stop() async {}

  @override
  Future<Either<Failure, List<ShopPackage>>> loadShop(List<GamePackage> packages) async =>
      shopResult ?? Right(packages.map(shop).toList());

  @override
  Future<Either<Failure, void>> buy(ShopPackage package) async {
    bought.add(package.productId);
    return buyResult;
  }

  @override
  Stream<PurchaseOutcome> get outcomes => outcomesController.stream;
}

class FakeOnlineGamesRepo implements OnlineGamesRepo {
  int balanceCalls = 0;
  Either<Failure, GameBalance> balance = const Right(GameBalance(paidGames: 0, freeGames: 0));

  @override
  Future<Either<Failure, GameBalance>> getBalance() async {
    balanceCalls++;
    return balance;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  late FakeCatalogRepo catalog;
  late FakePurchaseRepo purchases;
  late FakeOnlineGamesRepo games;
  late ShopCubit cubit;

  setUp(() {
    catalog = FakeCatalogRepo();
    purchases = FakePurchaseRepo();
    games = FakeOnlineGamesRepo();
    cubit = ShopCubit(catalogRepo: catalog, purchaseRepo: purchases, onlineGamesRepo: games);
  });
  tearDown(() => cubit.close());

  Future<void> outcome(PurchaseOutcome o) async {
    purchases.outcomesController.add(o);
    await Future<void>.delayed(Duration.zero);
  }

  test('loads the priced packages and the balance', () async {
    await cubit.load();
    expect(cubit.state.packages.data, ours.map(shop).toList());
    expect(cubit.state.balance.data, const GameBalance(paidGames: 0, freeGames: 0));
  });

  test('our packages failing, or the store failing, fails the list', () async {
    catalog.packages = const Left(NetworkFailure());
    await cubit.load();
    expect(cubit.state.packages.failure, const NetworkFailure());

    catalog.packages = Right(ours);
    purchases.shopResult = const Left(ServerFailure('store_unavailable'));
    await cubit.load();
    expect(cubit.state.packages.failure, const ServerFailure('store_unavailable'));
  });

  test('a credited purchase shows the message and refreshes the balance', () async {
    await cubit.load();
    expect(await cubit.buy(shop(ours[1])), isTrue);
    expect(cubit.state.buying, 'android.p5');
    expect(await cubit.buy(shop(ours[0])), isFalse, reason: 'one purchase at a time');
    expect(purchases.bought, ['android.p5']);

    games.balance = const Right(GameBalance(paidGames: 5, freeGames: 0));
    await outcome(const PurchaseOutcome(status: PurchaseOutcomeStatus.credited, productId: 'android.p5', gamesAdded: 5));
    expect(cubit.state.isBuying, isFalse);
    expect(cubit.state.outcome!.gamesAdded, 5);
    expect(cubit.state.balance.data!.paidGames, 5);

    cubit.clearOutcome();
    expect(cubit.state.outcome, isNull);
  });

  test('canceled: the buttons come back, no balance call', () async {
    await cubit.load();
    final calls = games.balanceCalls;
    await cubit.buy(shop(ours[0]));
    await outcome(const PurchaseOutcome(status: PurchaseOutcomeStatus.canceled, productId: 'android.p1'));
    expect(cubit.state.isBuying, isFalse);
    expect(cubit.state.outcome!.status, PurchaseOutcomeStatus.canceled);
    expect(games.balanceCalls, calls);
  });

  test('pending payment of this purchase frees the buttons too', () async {
    await cubit.load();
    await cubit.buy(shop(ours[0]));
    await outcome(const PurchaseOutcome(status: PurchaseOutcomeStatus.pending, productId: 'android.p1'));
    expect(cubit.state.isBuying, isFalse);
    expect(cubit.state.outcome!.status, PurchaseOutcomeStatus.pending);
  });

  test('an old purchase finishing does not free the one being paid', () async {
    await cubit.load();
    await cubit.buy(shop(ours[1]));
    await outcome(const PurchaseOutcome(status: PurchaseOutcomeStatus.credited, productId: 'android.p1', gamesAdded: 1));
    expect(cubit.state.buying, 'android.p5');
    expect(cubit.state.outcome!.productId, 'android.p1');
  });

  test('the payment sheet failing to open', () async {
    await cubit.load();
    purchases.buyResult = const Left(ServerFailure('store_unavailable'));
    expect(await cubit.buy(shop(ours[0])), isFalse);
    expect(cubit.state.isBuying, isFalse);
    expect(cubit.state.buy.failure, const ServerFailure('store_unavailable'));
  });

  test('closing stops listening', () async {
    await cubit.close();
    expect(purchases.outcomesController.hasListener, isFalse);
  });
}
