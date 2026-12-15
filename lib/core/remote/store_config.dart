/// Store settings, passed at build time like [SupabaseConfig] (`env/*.json`).
abstract final class StoreConfig {
  /// The demo shop: the server packages with their reference prices and a
  /// purchase that always succeeds without paying or adding games. For the
  /// closed test until the Play products exist; never in the production build.
  static const bool demoPurchases = bool.fromEnvironment('DEMO_PURCHASES');
}
