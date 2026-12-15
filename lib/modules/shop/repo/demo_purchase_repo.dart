import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../content/models/game_package.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';
import 'purchase_repo.dart';

/// [PurchaseRepo] for the demo shop (`StoreConfig.demoPurchases`): shows the
/// purchase screens with no store and no payment. Every purchase succeeds
/// after [delay]; the balance does not change.
class DemoPurchaseRepo implements PurchaseRepo {
  DemoPurchaseRepo({this.delay = const Duration(milliseconds: 1500)});

  /// How long the «buying» state shows, like a real payment sheet.
  final Duration delay;

  final StreamController<PurchaseOutcome> _outcomes = StreamController.broadcast();

  @override
  Stream<PurchaseOutcome> get outcomes => _outcomes.stream;

  @override
  void start() {}

  @override
  Future<void> stop() async {}

  @override
  Future<Either<Failure, List<ShopPackage>>> loadShop(List<GamePackage> packages) async => Right(
    List.unmodifiable([
      for (final package in packages)
        ShopPackage(
          package: package,
          productId: package.androidProductId.isNotEmpty ? package.androidProductId : package.id,
          price: '${package.priceAmount.toStringAsFixed(0)} ${package.currency}',
          rawPrice: package.priceAmount,
          currency: package.currency,
        ),
    ]),
  );

  @override
  Future<Either<Failure, void>> buy(ShopPackage package) async {
    unawaited(
      Future<void>.delayed(delay, () {
        if (_outcomes.isClosed) return;
        _outcomes.add(
          PurchaseOutcome(
            status: PurchaseOutcomeStatus.credited,
            productId: package.productId,
            gamesAdded: package.gamesCount,
          ),
        );
      }),
    );
    return const Right(null);
  }

  @override
  Future<Either<Failure, List<PurchaseRecord>>> getHistory() async => const Right([]);
}
