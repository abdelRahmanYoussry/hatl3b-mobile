import 'package:flutter/material.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../content/models/game_package.dart';
import '../bloc/shop_cubit.dart';
import '../models/shop_package.dart';

/// Prices as the design writes them: «200 جنيه» for Egyptian pounds, else
/// the store's own text (another country's store).
abstract final class PriceText {
  static String amount(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(2);

  static String of(Loc loc, {required double amount, required String currency, String storeText = ''}) {
    if (currency.toUpperCase() == 'EGP' && amount > 0) return loc.price_egp(PriceText.amount(amount));
    return storeText.isNotEmpty ? storeText : '$currency ${PriceText.amount(amount)}';
  }

  static String package(Loc loc, ShopPackage p) =>
      p.isEgp ? loc.price_egp(amount(p.rawPrice)) : p.price;

  /// «67 جنيه للجيم», or `null` without a store number.
  static String? perGame(Loc loc, ShopPackage p) {
    if (p.perGame <= 0) return null;
    final value = p.isEgp ? loc.price_egp('${p.perGame.round()}') : '${p.currency} ${p.perGame.toStringAsFixed(2)}';
    return loc.price_per_game(value);
  }
}

/// The packages side by side, smallest first (on the right in Arabic), the
/// «أوفر» one highlighted. While the store prices load, our packages show
/// with grey bars (Figma P2).
class PackageCards extends StatelessWidget {
  const PackageCards({super.key, required this.state, required this.onBuy});

  final ShopState state;
  final ValueChanged<ShopPackage> onBuy;

  /// pack-1 / pack-2 / pack-3 by size.
  static Icon3d iconAt(int index) => const [Icon3d.pack1, Icon3d.pack2, Icon3d.pack3][index.clamp(0, 2)];

  @override
  Widget build(BuildContext context) {
    final priced = [...state.packages.data]..sort((a, b) => a.gamesCount.compareTo(b.gamesCount));
    final best = ShopPackage.bestValue(priced);
    final cards = <Widget>[
      if (priced.isNotEmpty)
        for (final (i, p) in priced.indexed)
          PackageCard(
            gamesCount: p.gamesCount,
            icon: iconAt(i),
            price: PriceText.package(Loc.of(context), p),
            perGame: PriceText.perGame(Loc.of(context), p),
            best: p == best,
            buying: state.buying == p.productId,
            onBuy: state.isBuying ? null : () => onBuy(p),
          )
      else
        for (final (i, p) in ([...state.catalog]..sort(_bySize)).indexed)
          PackageCard(gamesCount: p.gamesCount, icon: iconAt(i)),
    ];
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        // Room for the «أوفر» badge above the card and the 3D edge below.
        padding: EdgeInsets.only(top: AppDimens.packageBadgeRise, bottom: AppDimens.edge3d),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, card) in cards.indexed) ...[
              if (i > 0) SizedBox(width: AppDimens.space20),
              card,
            ],
          ],
        ),
      ),
    );
  }

  static int _bySize(GamePackage a, GamePackage b) => a.gamesCount.compareTo(b.gamesCount);
}

/// One package (Figma `Package Card`). Without [price] it is the loading
/// card: grey bars instead of the prices.
class PackageCard extends StatelessWidget {
  const PackageCard({
    super.key,
    required this.gamesCount,
    required this.icon,
    this.price,
    this.perGame,
    this.best = false,
    this.buying = false,
    this.onBuy,
  });

  final int gamesCount;
  final Icon3d icon;
  final String? price;
  final String? perGame;
  final bool best;
  final bool buying;
  final VoidCallback? onBuy;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final radius = BorderRadius.circular(AppDimens.radius20);
    final loading = price == null;
    final card = Container(
      width: AppDimens.packageCardWidth,
      padding: EdgeInsets.fromLTRB(AppDimens.space16, AppDimens.space20, AppDimens.space16, AppDimens.space16),
      decoration: BoxDecoration(
        color: best ? AppColors.brandSoft : AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: best ? AppColors.focus : AppColors.border, width: AppDimens.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon3D(icon, size: AppDimens.packageIcon),
          SizedBox(height: AppDimens.space4),
          Text(loc.home_games_count(gamesCount), style: styles.h2, textAlign: TextAlign.center, maxLines: 1),
          SizedBox(height: AppDimens.space4),
          if (loading)
            _Bar(width: AppDimens.skeletonBarWidth, height: AppDimens.skeletonBarHeight)
          else
            Text(
              perGame ?? '',
              style: styles.caption.copyWith(color: AppColors.textMuted),
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          SizedBox(height: AppDimens.space12),
          if (loading)
            Container(
              height: AppDimens.buttonM,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppDimens.radius16),
              ),
              child: _Bar(width: AppDimens.skeletonBarWidth * .75, height: AppDimens.space16, light: true),
            )
          else
            AppButton(
              label: price!,
              size: AppButtonSize.medium,
              expand: true,
              loading: buying,
              onPressed: onBuy,
            ),
        ],
      ),
    );
    if (!best) return card;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        card,
        PositionedDirectional(top: -AppDimens.packageBadgeRise, child: const _BestBadge()),
      ],
    );
  }
}

class _BestBadge extends StatelessWidget {
  const _BestBadge();

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).label.copyWith(color: AppColors.textOnBrand);
    return Container(
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space8, vertical: AppDimens.space4),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(Loc.of(context).packages_best, style: style),
          SizedBox(width: AppDimens.space4),
          Icon3D(Icon3d.bestValue, size: AppDimens.icon20),
        ],
      ),
    );
  }
}

/// A grey loading bar.
class _Bar extends StatelessWidget {
  const _Bar({required this.width, required this.height, this.light = false});

  final double width;
  final double height;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: light ? AppColors.border : AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
    );
  }
}
