import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/failure_message.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/remote/store_config.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_icon_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/layout/app_page.dart';
import '../../core/widgets/loading/app_loader.dart';
import 'bloc/shop_cubit.dart';
import 'widgets/balance_pill.dart';
import 'widgets/package_card.dart';
import 'widgets/purchase_outcome_listener.dart';

/// «اشتري جيمات» (Figma P3, prices loading P2): the packages with the
/// store's prices and the balance. `Nav.packages` provides the cubit.
class PackagesPage extends StatelessWidget {
  const PackagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final balance = context.select((ShopCubit c) => c.state.balance.data);
    return PurchaseOutcomeListener(
      onCredited: () => Nav.createGame.replace<void>(context),
      child: AppPage(
        title: loc.buy_games,
        subtitle: loc.packages_subtitle,
        trailing: balance == null ? null : BalancePill(label: BalancePill.labelFor(loc, balance)),
        body: Column(
          children: [
            const Expanded(child: _Packages()),
            SizedBox(height: AppDimens.space8),
            Text(
              StoreConfig.demoPurchases ? loc.packages_demo_note : loc.packages_note,
              style: AppTextStyles.of(context).caption.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}

/// «رصيدك خلص!» (Figma P8): the packages over the new-game page when the
/// player has no game left. Pops `true` after a purchase when the player
/// taps «ابدأ اللعب», so the page starts the game. `Nav.outOfGames`.
class OutOfGamesDialog extends StatelessWidget {
  const OutOfGamesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return PurchaseOutcomeListener(
      inGame: true,
      onCredited: () => Navigator.pop(context, true),
      child: Dialog(
        backgroundColor: AppColors.surface,
        elevation: 0,
        insetPadding: EdgeInsets.all(AppDimens.space16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimens.radius24),
          side: const BorderSide(color: AppColors.focus, width: AppDimens.focusRing),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(loc.out_of_games_title, style: styles.h2, maxLines: 1),
                        Text(
                          StoreConfig.demoPurchases ? loc.packages_demo_note : loc.out_of_games_subtitle,
                          style: styles.caption.copyWith(color: AppColors.textMuted),
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  AppIconButton(
                    icon: Icon3d.close,
                    tooltip: loc.cancel,
                    small: true,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ],
              ),
              SizedBox(height: AppDimens.space8),
              const Flexible(child: _Packages(compact: true)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The cards, or loading / failure / nothing to buy.
class _Packages extends StatelessWidget {
  const _Packages({this.compact = false});

  /// Inside the dialog: no big failure picture.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return BlocBuilder<ShopCubit, ShopState>(
      buildWhen: (a, b) => a.packages != b.packages || a.catalog != b.catalog || a.buying != b.buying,
      builder: (context, state) {
        final cubit = context.read<ShopCubit>();
        final packages = state.packages;
        if (packages.failure != null) {
          if (compact) {
            return Padding(
              padding: EdgeInsets.all(AppDimens.space24),
              child: Text(packages.failure!.localized(context), textAlign: TextAlign.center),
            );
          }
          return FailureView(failure: packages.failure!, onRetry: cubit.load);
        }
        if (packages.loading && state.catalog.isEmpty) return const Center(child: AppLoader());
        if (packages.isEmptyLoaded) {
          return Center(
            child: Text(loc.packages_empty, style: AppTextStyles.of(context).body, textAlign: TextAlign.center),
          );
        }
        return Center(
          child: PackageCards(state: state, onBuy: cubit.buy),
        );
      },
    );
  }
}
