import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/remote/failure.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/repo/catalog_repo.dart';
import '../../games_store/models/game_balance.dart';
import '../../games_store/repo/online_games_repo.dart';
import '../models/purchase_outcome.dart';
import '../models/purchase_record.dart';
import '../models/shop_package.dart';
import '../repo/purchase_repo.dart';
import 'shop_state.dart';

export 'shop_state.dart';

/// Runs the shop screen: the packages with the store's prices, the balance,
/// and one purchase at a time. The games are added only after the server
/// confirms the purchase with the store ([PurchaseOutcomeStatus.credited]).
///
/// [PurchaseRepo.start] / [PurchaseRepo.stop] belong to the session (sign in /
/// sign out), not to this screen: purchases left open are finished even when
/// the shop is closed.
class ShopCubit extends Cubit<ShopState> {
  ShopCubit({
    required this.catalogRepo,
    required this.purchaseRepo,
    required this.onlineGamesRepo,
  }) : super(const ShopState()) {
    _outcomes = purchaseRepo.outcomes.listen(_onOutcome);
  }

  final CatalogRepo catalogRepo;
  final PurchaseRepo purchaseRepo;
  final OnlineGamesRepo onlineGamesRepo;
  late final StreamSubscription<PurchaseOutcome> _outcomes;

  /// Loads the packages (our list, priced by the store) and the balance.
  Future<void> load() async {
    emit(state.copyWith(
      packages: state.packages.asLoading(),
      balance: state.balance.asLoading(),
    ));
    await Future.wait([_loadPackages(), refreshBalance()]);
  }

  Future<void> _loadPackages() async {
    final ours = await catalogRepo.getPackages();
    if (isClosed) return;
    ours.fold((_) {}, (list) => emit(state.copyWith(catalog: list)));
    final priced = await ours.fold(
      (failure) async => Left<Failure, List<ShopPackage>>(failure),
      purchaseRepo.loadShop,
    );
    if (isClosed) return;
    emit(state.copyWith(
      packages: priced.fold(state.packages.asFailed, (list) => GenericListState<ShopPackage>(data: list)),
    ));
  }

  Future<void> refreshBalance() async {
    final result = await onlineGamesRepo.getBalance();
    if (isClosed) return;
    emit(state.copyWith(
      balance: result.fold(state.balance.asFailed, (b) => GenericDataState<GameBalance>(data: b)),
    ));
  }

  /// Loads the purchase history.
  Future<void> loadHistory() async {
    emit(state.copyWith(history: state.history.asLoading()));
    final result = await purchaseRepo.getHistory();
    if (isClosed) return;
    emit(state.copyWith(
      history: result.fold(state.history.asFailed, (list) => GenericListState<PurchaseRecord>(data: list)),
    ));
  }

  /// Opens the store's payment sheet for [package]. The result comes later,
  /// as [ShopState.outcome]. One purchase at a time.
  Future<bool> buy(ShopPackage package) async {
    if (state.isBuying) return false;
    emit(state.copyWith(buying: package.productId, buy: const GenericState(loading: true), clearOutcome: true));
    final result = await purchaseRepo.buy(package);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(clearBuying: true, buy: GenericState(failure: failure)));
        return false;
      },
      (_) {
        emit(state.copyWith(buy: const GenericState(success: true)));
        return true;
      },
    );
  }

  /// The screen showed the message.
  void clearOutcome() => emit(state.copyWith(clearOutcome: true));

  void _onOutcome(PurchaseOutcome outcome) {
    if (isClosed) return;
    // A purchase left open last time may finish here too: show it either way.
    emit(state.copyWith(outcome: outcome, clearBuying: outcome.productId == state.buying));
    if (outcome.status == PurchaseOutcomeStatus.credited) {
      refreshBalance();
      if (state.history.data.isNotEmpty || state.history.loading) loadHistory();
    }
  }

  @override
  Future<void> close() async {
    await _outcomes.cancel();
    return super.close();
  }
}
