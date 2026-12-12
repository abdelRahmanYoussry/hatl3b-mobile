import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/sound/sound_player.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../games_store/models/game_balance.dart';
import '../bloc/shop_cubit.dart';
import '../models/purchase_outcome.dart';

/// Shows how a purchase ended (Figma P4 success, P5 failed, P6 pending,
/// P9 success from the game) and a store that could not open.
///
/// [onCredited] runs when the player taps the success button («يلا نلعب»,
/// or «ابدأ اللعب» when [inGame]). «حاول تاني» buys the same package again.
class PurchaseOutcomeListener extends StatelessWidget {
  const PurchaseOutcomeListener({super.key, required this.child, required this.onCredited, this.inGame = false});

  final Widget child;
  final VoidCallback onCredited;
  final bool inGame;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ShopCubit, ShopState>(
          listenWhen: (a, b) => b.outcome != null && a.outcome != b.outcome,
          listener: (context, state) => _show(context, state.outcome!, state.balance.data),
        ),
        BlocListener<ShopCubit, ShopState>(
          listenWhen: (a, b) => b.buy.failure != null && a.buy != b.buy,
          listener: (context, state) => context.showFailure(state.buy.failure!),
        ),
      ],
      child: child,
    );
  }

  Future<void> _show(BuildContext context, PurchaseOutcome outcome, GameBalance? balance) async {
    final cubit = context.read<ShopCubit>();
    cubit.clearOutcome();
    final loc = Loc.of(context);
    switch (outcome.status) {
      case PurchaseOutcomeStatus.canceled:
        return;
      case PurchaseOutcomeStatus.credited:
        SoundPlayer.playEffect(SoundEffect.success);
        final added = loc.home_games_count(outcome.gamesAdded);
        final total = GameBalance(
          paidGames: outcome.balance ?? balance?.paidGames ?? outcome.gamesAdded,
          freeGames: balance?.freeGames ?? 0,
        ).total;
        final go = await Nav.alert(
          context,
          title: loc.pay_success_title,
          message: inGame
              ? loc.pay_success_in_game_body(added)
              : loc.pay_success_body(added, loc.home_games_count(total)),
          icon: Icon3d.celebration,
          confirmLabel: inGame ? loc.cg_start : loc.start_playing,
          cancelLabel: '',
        );
        if (go && context.mounted) onCredited();
      case PurchaseOutcomeStatus.pending:
        await _pending(context, loc);
      case PurchaseOutcomeStatus.failed:
        // The player paid and the server will check again: the money is safe.
        if (outcome.willRetry) return _pending(context, loc);
        final retry = await Nav.alert(
          context,
          title: loc.pay_failed_title,
          message: loc.pay_failed_body,
          icon: Icon3d.error,
          confirmLabel: loc.pay_try_again,
          confirmIcon: Icon3d.refresh,
          primary: true,
        );
        if (!retry || !context.mounted) return;
        final package = cubit.state.packages.data.where((p) => p.productId == outcome.productId).firstOrNull;
        if (package != null) await cubit.buy(package);
    }
  }

  static Future<void> _pending(BuildContext context, Loc loc) => Nav.alert(
        context,
        title: loc.pay_pending_title,
        message: loc.pay_pending_body,
        icon: Icon3d.timer,
        cancelLabel: '',
      );
}
