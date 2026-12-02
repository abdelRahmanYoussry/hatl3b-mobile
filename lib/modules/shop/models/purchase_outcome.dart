import 'package:equatable/equatable.dart';

import '../../../core/remote/failure.dart';

enum PurchaseOutcomeStatus {
  /// The server confirmed the purchase and added the games.
  credited,

  /// The store is still waiting for the payment (e.g. cash at a shop).
  pending,

  /// The player closed the payment sheet.
  canceled,

  /// Something failed; see [PurchaseOutcome.failure].
  failed,
}

/// The end of one purchase, as the shop screen shows it.
class PurchaseOutcome extends Equatable {
  const PurchaseOutcome({
    required this.status,
    required this.productId,
    this.gamesAdded = 0,
    this.balance,
    this.failure,
    this.willRetry = false,
  });

  final PurchaseOutcomeStatus status;
  final String productId;
  final int gamesAdded;

  /// Paid games after this purchase (may be negative after a refund).
  final int? balance;
  final Failure? failure;

  /// True when the purchase stays open in the store and is checked again
  /// on the next app start (e.g. no internet): the player's money is safe.
  final bool willRetry;

  @override
  List<Object?> get props => [status, productId, gamesAdded, balance, failure, willRetry];
}
