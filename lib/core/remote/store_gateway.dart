/// Which store a purchase came from (the backend's `store_platform`).
enum StorePlatform { ios, android }

/// A product as the store sells it, with the store's own localized price.
class StoreProduct {
  const StoreProduct({required this.id, required this.price, required this.rawPrice, required this.currencyCode});

  final String id;

  /// Ready to show, e.g. `EGP 120.00` (formatted by the store).
  final String price;
  final double rawPrice;
  final String currencyCode;
}

enum StorePurchaseStatus { pending, purchased, canceled, error }

/// A purchase update from the store.
class StorePurchase {
  const StorePurchase({
    required this.platform,
    required this.productId,
    required this.status,
    this.transactionId = '',
    this.purchaseToken = '',
    this.errorMessage,
    this.native,
  });

  final StorePlatform platform;
  final String productId;
  final StorePurchaseStatus status;

  /// iOS: the App Store transaction id.
  final String transactionId;

  /// Android: the Google Play purchase token.
  final String purchaseToken;
  final String? errorMessage;

  /// The plugin's own object, needed to finish the purchase.
  final Object? native;
}

/// The only gateway to the app stores, like [ApiHelper] is for REST. Repos
/// depend on the abstract [StoreGateway] so it can be faked in tests.
abstract class StoreGateway {
  StorePlatform get platform;

  /// False when the store is not reachable on this device.
  Future<bool> isAvailable();

  /// The products the store knows among [ids] (others are left out).
  Future<List<StoreProduct>> loadProducts(Set<String> ids);

  /// Opens the store's payment sheet for a consumable product. [userId] ties
  /// the purchase to the player (Android obfuscatedAccountId, iOS appAccountToken).
  /// The result arrives on [purchases].
  Future<void> buy(String productId, {required String userId});

  /// Every purchase update, including ones left unfinished last time.
  Stream<StorePurchase> get purchases;

  /// Tells the store the purchase is handled (iOS finishTransaction).
  /// On Android the server consumes the purchase, so nothing is needed.
  Future<void> finish(StorePurchase purchase);
}
