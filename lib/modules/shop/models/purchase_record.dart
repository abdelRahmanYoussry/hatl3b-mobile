import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// One row of the purchase history («سجل المشتريات»), from `public.purchases`.
///
/// The server keeps only purchases it verified with the store; a refund
/// turns one into [refunded]. Failed payments are never stored.
class PurchaseRecord extends Equatable {
  const PurchaseRecord({
    required this.id,
    required this.gamesCount,
    required this.priceAmount,
    required this.currency,
    required this.refunded,
    required this.createdAt,
  });

  /// Columns read from `public.purchases`.
  static const String columns = 'id, games_count, price_amount, currency, status, created_at';

  factory PurchaseRecord.fromJson(Map<String, dynamic> json) {
    return PurchaseRecord(
      id: validateString(json['id']),
      gamesCount: validateInt(json['games_count']),
      priceAmount: validateDouble(json['price_amount']),
      currency: validateString(json['currency']),
      refunded: validateString(json['status']) == 'refunded',
      createdAt: DateTime.tryParse(validateString(json['created_at'])),
    );
  }

  final String id;
  final int gamesCount;

  /// What the store charged, in [currency] (e.g. 200 EGP).
  final double priceAmount;
  final String currency;

  /// The store refunded it («اترجع»); otherwise it went through («تم»).
  final bool refunded;
  final DateTime? createdAt;

  @override
  List<Object?> get props => [id, gamesCount, priceAmount, currency, refunded, createdAt];
}
