import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../../core/remote/supabase_call.dart';
import '../../../core/remote/supabase_gateway.dart';
import '../../../core/utils/data_utils.dart';
import '../../content/models/game_package.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';
import 'purchase_repo.dart';
import 'store_purchase_repo.dart';

/// [PurchaseRepo] for the demo shop (`StoreConfig.demoPurchases`): no store
/// and no payment. After [delay] (the «buying» state) the server's
/// `verify-purchase` credits the package as a demo purchase, so the games are
/// really added and the purchase shows in «سجل المشتريات». The server allows
/// it only where its `DEMO_PURCHASES` secret is on (the Dev project).
class DemoPurchaseRepo implements PurchaseRepo {
  DemoPurchaseRepo({required this.gateway, this.delay = const Duration(milliseconds: 1500)});

  final SupabaseGateway gateway;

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
    unawaited(_credit(package));
    return const Right(null);
  }

  Future<void> _credit(ShopPackage package) async {
    await Future<void>.delayed(delay);
    final result = await supabaseCall(() async => validateMap(await gateway.invokeFunction(
          'verify-purchase',
          body: {'platform': 'demo', 'product_id': package.productId},
        )));
    if (_outcomes.isClosed) return;
    _outcomes.add(result.fold(
      (failure) => PurchaseOutcome(status: PurchaseOutcomeStatus.failed, productId: package.productId, failure: failure),
      (json) => PurchaseOutcome(
        status: PurchaseOutcomeStatus.credited,
        productId: package.productId,
        gamesAdded: validateInt(json['games_added']),
        balance: validateInt(json['balance']),
      ),
    ));
  }

  @override
  Future<Either<Failure, List<PurchaseRecord>>> getHistory() => loadPurchaseHistory(gateway);
}
