import 'package:equatable/equatable.dart';

import '../../content/models/game_package.dart';

/// A package the player can buy: our package plus the store's localized price.
class ShopPackage extends Equatable {
  const ShopPackage({required this.package, required this.productId, required this.price});

  final GamePackage package;

  /// The store product id on this device's store.
  final String productId;

  /// Formatted by the store, e.g. `EGP 120.00`. Always show this, never the
  /// reference price in [GamePackage.priceAmount].
  final String price;

  int get gamesCount => package.gamesCount;

  @override
  List<Object?> get props => [package, productId, price];
}
