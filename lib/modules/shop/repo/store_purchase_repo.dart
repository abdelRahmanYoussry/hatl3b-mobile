import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/remote/store_gateway.dart';
import '../../../core/remote/supabase_call.dart';
import '../../../core/remote/supabase_gateway.dart';
import '../../../core/utils/data_utils.dart';
import '../../content/models/game_package.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';
import 'purchase_repo.dart';

/// [PurchaseRepo] on the store plugin ([StoreGateway]) and the
/// `verify-purchase` edge function ([SupabaseGateway]).
class StorePurchaseRepo implements PurchaseRepo {
  StorePurchaseRepo({required this.store, required this.gateway});

  final StoreGateway store;
  final SupabaseGateway gateway;

  final StreamController<PurchaseOutcome> _outcomes = StreamController.broadcast();
  StreamSubscription<StorePurchase>? _subscription;

  /// Failures where the purchase stays open in the store, to be checked again
  /// later. The player paid; we must not drop it.
  static const Set<BackendError> _retryable = {
    BackendError.purchaseNotFound,
    BackendError.storeUnavailable,
    BackendError.other,
  };

  @override
  Stream<PurchaseOutcome> get outcomes => _outcomes.stream;

  @override
  void start() {
    _subscription ??= store.purchases.listen(_onPurchase);
  }

  @override
  Future<void> stop() async {
    await _subscription?.cancel();
    _subscription = null;
  }

  @override
  Future<Either<Failure, List<ShopPackage>>> loadShop(List<GamePackage> packages) {
    return supabaseCall(() async {
      if (!await store.isAvailable()) throw BackendFailure(BackendError.storeNotAvailable);
      final byProduct = {
        for (final package in packages)
          if (_productIdOf(package).isNotEmpty) _productIdOf(package): package,
      };
      final products = await store.loadProducts(byProduct.keys.toSet());
      final byId = {for (final p in products) p.id: p};
      return List.unmodifiable([
        for (final entry in byProduct.entries)
          if (byId[entry.key] case final product?)
            ShopPackage(
              package: entry.value,
              productId: entry.key,
              price: product.price,
              rawPrice: product.rawPrice,
              currency: product.currencyCode,
            ),
      ]);
    });
  }

  @override
  Future<Either<Failure, List<PurchaseRecord>>> getHistory() => loadPurchaseHistory(gateway);

  @override
  Future<Either<Failure, void>> buy(ShopPackage package) {
    return supabaseCall(() async {
      final userId = gateway.currentUserId;
      if (userId == null || userId.isEmpty) throw const UnauthorizedFailure();
      start();
      try {
        await store.buy(package.productId, userId: userId);
      } on StateError catch (e) {
        throw BackendFailure(BackendError.fromCode(e.message));
      }
    });
  }

  String _productIdOf(GamePackage package) =>
      store.platform == StorePlatform.ios ? package.iosProductId : package.androidProductId;

  Future<void> _onPurchase(StorePurchase purchase) async {
    switch (purchase.status) {
      case StorePurchaseStatus.pending:
        _emit(PurchaseOutcomeStatus.pending, purchase);
      case StorePurchaseStatus.canceled:
        await _finish(purchase);
        _emit(PurchaseOutcomeStatus.canceled, purchase);
      case StorePurchaseStatus.error:
        await _finish(purchase);
        _emit(PurchaseOutcomeStatus.failed, purchase, failure: UnknownFailure(purchase.errorMessage ?? 'store_error'));
      case StorePurchaseStatus.purchased:
        await _verify(purchase);
    }
  }

  /// Asks the server to confirm the purchase with the store and add the games.
  Future<void> _verify(StorePurchase purchase) async {
    final result = await supabaseCall(() async => validateMap(await gateway.invokeFunction(
          'verify-purchase',
          body: purchase.platform == StorePlatform.ios
              ? {'platform': 'ios', 'transaction_id': purchase.transactionId}
              : {'platform': 'android', 'product_id': purchase.productId, 'purchase_token': purchase.purchaseToken},
        )));

    await result.fold(
      (failure) async {
        final willRetry = _willRetry(failure);
        // A purchase the server will never accept is closed in the store too.
        if (!willRetry) await _finish(purchase);
        _emit(PurchaseOutcomeStatus.failed, purchase, failure: failure, willRetry: willRetry);
      },
      (json) async {
        await _finish(purchase);
        _emit(
          PurchaseOutcomeStatus.credited,
          purchase,
          gamesAdded: validateInt(json['games_added']),
          balance: validateInt(json['balance']),
        );
      },
    );
  }

  bool _willRetry(Failure failure) => switch (failure) {
        BackendFailure(:final error) => _retryable.contains(error),
        NetworkFailure() || ServerFailure() || UnknownFailure() => true,
        UnauthorizedFailure() => true,
      };

  Future<void> _finish(StorePurchase purchase) async {
    try {
      await store.finish(purchase);
    } catch (_) {
      // The store will hand the purchase back next time; nothing is lost.
    }
  }

  void _emit(
    PurchaseOutcomeStatus status,
    StorePurchase purchase, {
    int gamesAdded = 0,
    int? balance,
    Failure? failure,
    bool willRetry = false,
  }) {
    if (_outcomes.isClosed) return;
    _outcomes.add(PurchaseOutcome(
      status: status,
      productId: purchase.productId,
      gamesAdded: gamesAdded,
      balance: balance,
      failure: failure,
      willRetry: willRetry,
    ));
  }
}

/// The signed-in player's purchases from the server, newest first (shared by
/// the store and the demo shop).
Future<Either<Failure, List<PurchaseRecord>>> loadPurchaseHistory(SupabaseGateway gateway) {
  return supabaseCall(() async {
    final userId = gateway.currentUserId;
    if (userId == null || userId.isEmpty) throw const UnauthorizedFailure();
    final rows = await gateway.select('purchases', columns: PurchaseRecord.columns, eq: {'user_id': userId});
    final list = rows.map(PurchaseRecord.fromJson).toList()
      ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
    return List.unmodifiable(list);
  });
}
