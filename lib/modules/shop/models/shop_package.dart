import 'package:equatable/equatable.dart';

import '../../content/models/game_package.dart';

/// A package the player can buy: our package plus the store's localized price.
class ShopPackage extends Equatable {
  const ShopPackage({
    required this.package,
    required this.productId,
    required this.price,
    this.rawPrice = 0,
    this.currency = '',
  });

  final GamePackage package;

  /// The store product id on this device's store.
  final String productId;

  /// Formatted by the store, e.g. `EGP 120.00`. Always show this, never the
  /// reference price in [GamePackage.priceAmount].
  final String price;

  /// The store's price as a number, in [currency] (e.g. 200, `EGP`).
  final double rawPrice;
  final String currency;

  int get gamesCount => package.gamesCount;

  /// The price of one game, or 0 when the store gave no number.
  double get perGame => gamesCount > 0 ? rawPrice / gamesCount : 0;

  /// Shown as «200 جنيه» instead of the store's `EGP 200.00`.
  bool get isEgp => currency.toUpperCase() == 'EGP' && rawPrice > 0;

  /// The package with the lowest price per game («أوفر»), when the packages
  /// differ; a tie goes to the bigger package. `null` without store numbers.
  static ShopPackage? bestValue(List<ShopPackage> packages) {
    final priced = packages.where((p) => p.perGame > 0).toList();
    if (priced.length < 2) return null;
    priced.sort((a, b) {
      final byPrice = a.perGame.compareTo(b.perGame);
      return byPrice != 0 ? byPrice : b.gamesCount.compareTo(a.gamesCount);
    });
    if (priced.first.perGame == priced.last.perGame) return null;
    return priced.first;
  }

  @override
  List<Object?> get props => [package, productId, price, rawPrice, currency];
}
