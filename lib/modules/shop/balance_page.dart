import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/failure_message.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/utils/date_label.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/layout/app_page.dart';
import '../../core/widgets/loading/app_loader.dart';
import '../games_store/models/game_balance.dart';
import 'bloc/shop_cubit.dart';
import 'models/purchase_record.dart';
import 'widgets/package_card.dart';

/// «رصيدي» (Figma P1, owing a game P7): the games left and the purchase
/// history. `Nav.balance` provides the cubit (balance + history).
class BalancePage extends StatelessWidget {
  const BalancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: Loc.of(context).balance_title,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: AppDimens.balanceCardWidth, child: const _BalanceCard()),
          SizedBox(width: AppDimens.space16),
          const Expanded(child: _History()),
        ],
      ),
    );
  }
}

/// The purple card: the games left, the free game or the debt, «اشتري جيمات».
class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final balance = context.select((ShopCubit c) => c.state.balance);
    final data = balance.data;
    return Container(
      padding: EdgeInsets.all(AppDimens.space20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  children: [
                    Icon3D(Icon3d.pack3, size: AppDimens.packageIcon),
                    SizedBox(height: AppDimens.space8),
                    Text(loc.balance_yours, style: styles.caption.copyWith(color: AppColors.textOnBrand)),
                    if (data != null) ...[
                      Text(loc.home_games_count(data.total), style: styles.h1.copyWith(color: AppColors.textOnBrand)),
                      SizedBox(height: AppDimens.space8),
                      _BalanceNote(balance: data),
                    ] else if (balance.failure != null)
                      Padding(
                        padding: EdgeInsets.only(top: AppDimens.space8),
                        child: Text(
                          balance.failure!.localized(context),
                          style: styles.caption.copyWith(color: AppColors.textOnBrand),
                          textAlign: TextAlign.center,
                        ),
                      )
                    else
                      SizedBox(height: AppDimens.space48, child: const Center(child: AppLoader())),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: AppDimens.space12),
          AppButton(
            label: loc.buy_games,
            icon: Icon3d.plus,
            size: AppButtonSize.medium,
            expand: true,
            onPressed: () => _buy(context),
          ),
        ],
      ),
    );
  }

  static Future<void> _buy(BuildContext context) async {
    await Nav.packages.push<void>(context);
    if (!context.mounted) return;
    final cubit = context.read<ShopCubit>();
    await Future.wait([cubit.refreshBalance(), cubit.loadHistory()]);
  }
}

/// «الجيم المجاني: متاح / اتلعب», or the debt after a refund (P7).
class _BalanceNote extends StatelessWidget {
  const _BalanceNote({required this.balance});

  final GameBalance balance;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final caption = AppTextStyles.of(context).caption;
    final owed = balance.owedGames > 0;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4),
      decoration: BoxDecoration(
        color: owed ? AppColors.orange50 : AppColors.dark,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (owed) ...[
            Icon3D(Icon3d.error, size: AppDimens.icon20),
            SizedBox(width: AppDimens.space4),
          ],
          Text(
            owed
                ? loc.balance_owed(loc.home_games_count(balance.owedGames))
                : balance.freeGames > 0
                    ? loc.balance_free_available
                    : loc.balance_free_used,
            style: caption.copyWith(color: owed ? AppColors.orange700 : AppColors.textOnBrand),
          ),
        ],
      ),
    );
  }
}

/// «سجل المشتريات»: verified purchases, «تم» or «اترجع».
class _History extends StatelessWidget {
  const _History();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return AppSurfaceCard(
      padding: EdgeInsets.all(AppDimens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.balance_history, style: styles.h3),
          SizedBox(height: AppDimens.space12),
          Expanded(
            child: BlocBuilder<ShopCubit, ShopState>(
              buildWhen: (a, b) => a.history != b.history,
              builder: (context, state) {
                final history = state.history;
                if (history.failure != null) {
                  return FailureView(failure: history.failure!, onRetry: context.read<ShopCubit>().loadHistory);
                }
                if (history.loading) return const Center(child: AppLoader());
                if (history.data.isEmpty) {
                  return Center(
                    child: Text(
                      loc.balance_history_empty,
                      style: styles.body.copyWith(color: AppColors.textMuted),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return ListView.separated(
                  padding: EdgeInsets.zero,
                  itemCount: history.data.length,
                  separatorBuilder: (_, _) => SizedBox(height: AppDimens.space8),
                  itemBuilder: (_, i) => PurchaseRow(record: history.data[i]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// One purchase: receipt icon, games and date, price, «تم» / «اترجع».
class PurchaseRow extends StatelessWidget {
  const PurchaseRow({super.key, required this.record});

  final PurchaseRecord record;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final date = record.createdAt;
    return Container(
      padding: EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimens.radius12),
      ),
      child: Row(
        children: [
          Icon3D(Icon3d.receipt, size: AppDimens.icon32),
          SizedBox(width: AppDimens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(loc.home_games_count(record.gamesCount), style: styles.label, maxLines: 1),
                if (date != null)
                  Text(
                    dateLabel(loc, date, withYear: true),
                    style: styles.caption.copyWith(color: AppColors.textMuted),
                    maxLines: 1,
                  ),
              ],
            ),
          ),
          SizedBox(width: AppDimens.space8),
          Text(
            PriceText.of(loc, amount: record.priceAmount, currency: record.currency),
            style: styles.label,
            maxLines: 1,
          ),
          SizedBox(width: AppDimens.space12),
          Container(
            padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space8),
            height: AppDimens.pill24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: record.refunded ? AppColors.surfaceVariant : AppColors.successSoft,
              borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            ),
            child: Text(
              record.refunded ? loc.purchase_refunded : loc.purchase_done,
              style: styles.caption.copyWith(color: record.refunded ? AppColors.textMuted : AppColors.green700),
            ),
          ),
        ],
      ),
    );
  }
}
