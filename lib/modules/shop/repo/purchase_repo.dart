import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../content/models/game_package.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';

/// Buying game packages from the App Store / Google Play.
///
/// [StorePurchaseRepo] pays through the store, then lets the server confirm
/// the purchase with the store (`verify-purchase`) before any game is added.
abstract interface class PurchaseRepo {
  /// Starts listening to the store. Call once after sign-in; it also finishes
  /// purchases left open last time (e.g. the app closed while paying).
  void start();

  /// Stops listening (sign-out).
  Future<void> stop();

  /// [packages] (from `CatalogRepo.getPackages`) with the store's prices.
  /// Packages the store does not sell are left out.
  Future<Either<Failure, List<ShopPackage>>> loadShop(List<GamePackage> packages);

  /// Opens the store's payment sheet. The result arrives on [outcomes].
  Future<Either<Failure, void>> buy(ShopPackage package);

  /// One event per finished purchase.
  Stream<PurchaseOutcome> get outcomes;

  /// The player's verified purchases, newest first («سجل المشتريات»).
  Future<Either<Failure, List<PurchaseRecord>>> getHistory();
}
