import 'package:equatable/equatable.dart';

import '../../../core/utils/states/generic_state.dart';
import '../../content/models/game_package.dart';
import '../../games_store/models/game_balance.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';

/// The shop screen: what can be bought, the balance and the purchase going on.
class ShopState extends Equatable {
  const ShopState({
    this.packages = const GenericListState<ShopPackage>(),
    this.catalog = const [],
    this.history = const GenericListState<PurchaseRecord>(),
    this.balance = const GenericDataState<GameBalance>(),
    this.buying,
    this.buy = const GenericState(),
    this.outcome,
  });

  /// Packages the store sells, with the store's prices.
  final GenericListState<ShopPackage> packages;

  /// Our packages before the store priced them: the cards show while the
  /// prices load (Figma P2).
  final List<GamePackage> catalog;

  /// The purchase history («سجل المشتريات»), newest first.
  final GenericListState<PurchaseRecord> history;

  final GenericDataState<GameBalance> balance;

  /// The product being paid for; the buttons wait until its outcome.
  final String? buying;

  /// Opening the store's payment sheet (its failure, e.g. store unavailable).
  final GenericState buy;

  /// The last finished purchase, for the screen's message; cleared with
  /// `ShopCubit.clearOutcome`.
  final PurchaseOutcome? outcome;

  bool get isBuying => buying != null;

  ShopState copyWith({
    GenericListState<ShopPackage>? packages,
    List<GamePackage>? catalog,
    GenericListState<PurchaseRecord>? history,
    GenericDataState<GameBalance>? balance,
    String? buying,
    bool clearBuying = false,
    GenericState? buy,
    PurchaseOutcome? outcome,
    bool clearOutcome = false,
  }) =>
      ShopState(
        packages: packages ?? this.packages,
        catalog: catalog ?? this.catalog,
        history: history ?? this.history,
        balance: balance ?? this.balance,
        buying: clearBuying ? null : buying ?? this.buying,
        buy: buy ?? this.buy,
        outcome: clearOutcome ? null : outcome ?? this.outcome,
      );

  @override
  List<Object?> get props => [packages, catalog, history, balance, buying, buy, outcome];
}
