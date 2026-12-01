import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// A store package (N games). The price shown to the player comes from the
/// store; [priceAmount] is only a reference price.
class GamePackage extends Equatable {
  const GamePackage({
    required this.id,
    required this.gamesCount,
    required this.iosProductId,
    required this.androidProductId,
    required this.priceAmount,
    required this.currency,
    required this.sort,
  });

  /// Columns read from `public.packages`.
  static const String columns = 'id, games_count, ios_product_id, android_product_id, price_amount, currency, sort';

  factory GamePackage.fromJson(Map<String, dynamic> json) {
    return GamePackage(
      id: validateString(json['id']),
      gamesCount: validateInt(json['games_count']),
      iosProductId: validateString(json['ios_product_id']),
      androidProductId: validateString(json['android_product_id']),
      priceAmount: validateDouble(json['price_amount']),
      currency: validateString(json['currency']),
      sort: validateInt(json['sort']),
    );
  }

  final String id;
  final int gamesCount;
  final String iosProductId;
  final String androidProductId;
  final double priceAmount;
  final String currency;
  final int sort;

  @override
  List<Object?> get props => [id, gamesCount, iosProductId, androidProductId, priceAmount, currency, sort];
}
