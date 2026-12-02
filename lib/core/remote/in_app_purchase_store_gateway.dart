import 'dart:io' show Platform;

import 'package:in_app_purchase/in_app_purchase.dart';

import 'store_gateway.dart';

/// [StoreGateway] on the official `in_app_purchase` plugin.
class InAppPurchaseStoreGateway implements StoreGateway {
  InAppPurchaseStoreGateway({InAppPurchase? plugin}) : _plugin = plugin ?? InAppPurchase.instance;

  final InAppPurchase _plugin;
  final Map<String, ProductDetails> _products = {};

  @override
  StorePlatform get platform => Platform.isIOS ? StorePlatform.ios : StorePlatform.android;

  @override
  Future<bool> isAvailable() => _plugin.isAvailable();

  @override
  Future<List<StoreProduct>> loadProducts(Set<String> ids) async {
    final response = await _plugin.queryProductDetails(ids);
    if (response.error != null) throw StateError(response.error!.message);
    final products = <StoreProduct>[];
    for (final details in response.productDetails) {
      _products[details.id] = details;
      products.add(StoreProduct(
        id: details.id,
        price: details.price,
        rawPrice: details.rawPrice,
        currencyCode: details.currencyCode,
      ));
    }
    return products;
  }

  @override
  Future<void> buy(String productId, {required String userId}) async {
    final details = _products[productId] ?? (await _load(productId));
    // autoConsume: false -> the server consumes the Android purchase after crediting it.
    await _plugin.buyConsumable(
      purchaseParam: PurchaseParam(productDetails: details, applicationUserName: userId),
      autoConsume: false,
    );
  }

  Future<ProductDetails> _load(String productId) async {
    await loadProducts({productId});
    final details = _products[productId];
    if (details == null) throw StateError('product_not_in_store');
    return details;
  }

  @override
  Stream<StorePurchase> get purchases =>
      _plugin.purchaseStream.expand((list) => list).map((p) => StorePurchase(
            platform: platform,
            productId: p.productID,
            status: switch (p.status) {
              PurchaseStatus.pending => StorePurchaseStatus.pending,
              PurchaseStatus.purchased || PurchaseStatus.restored => StorePurchaseStatus.purchased,
              PurchaseStatus.canceled => StorePurchaseStatus.canceled,
              PurchaseStatus.error => StorePurchaseStatus.error,
            },
            transactionId: p.purchaseID ?? '',
            purchaseToken: p.verificationData.serverVerificationData,
            errorMessage: p.error?.message,
            native: p,
          ));

  @override
  Future<void> finish(StorePurchase purchase) async {
    final native = purchase.native;
    if (purchase.platform == StorePlatform.ios && native is PurchaseDetails && native.pendingCompletePurchase) {
      await _plugin.completePurchase(native);
    }
  }
}
