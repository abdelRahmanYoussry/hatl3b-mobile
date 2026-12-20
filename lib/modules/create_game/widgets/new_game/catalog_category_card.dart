import 'package:flutter/material.dart';

import '../../../../core/localization/app_locales.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/extensions/app_text_styles.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../content/models/catalog_category.dart';
import '../../../home/widgets/category_art.dart';

/// A category in the new-game grid (Figma S02 `Card`): the 3D image rising
/// above the card, the name, the games left and «جرّب».
///
/// Picked: dark purple with a yellow border. No games left: the lock and
/// «خلصت», and it cannot be picked.
class CatalogCategoryCard extends StatelessWidget {
  const CatalogCategoryCard({
    super.key,
    required this.category,
    required this.index,
    required this.gamesLeft,
    required this.selected,
    this.onTap,
    this.onTry,
    this.artKey,
    this.offlineOnly = false,
  });

  /// Marks the picture (it flies to the rail when picked).
  final GlobalKey? artKey;

  final CatalogCategory category;

  /// Picks the fallback icon when the category has no image.
  final int index;
  final int gamesLeft;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onTry;

  /// Not for online rooms (acting): faded, with «أوفلاين بس».
  final bool offlineOnly;

  bool get _done => gamesLeft <= 0;

  bool get _blocked => _done || offlineOnly;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final name = category.name.pick(franco: franco);
    final onCard = selected ? AppColors.textOnBrand : AppColors.textPrimary;
    final muted = selected ? AppColors.textOnBrand : AppColors.textMuted;
    final radius = BorderRadius.circular(AppDimens.radius20);
    final image = AppDimens.categoryCardImage;

    return Semantics(
      button: !_blocked,
      selected: selected,
      label: name,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _blocked ? null : onTap,
        child: Opacity(
          opacity: offlineOnly ? 0.45 : 1,
          child: SizedBox(
            width: AppDimens.categoryCardWidth,
            height: AppDimens.categoryCardHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                PositionedDirectional(
                  start: 0,
                  end: 0,
                  top: AppDimens.categoryCardImageRise,
                  bottom: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: AppDimens.space4),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.surface,
                      borderRadius: radius,
                      border: Border.all(
                        color: selected ? AppColors.accent : AppColors.brandSoft,
                        width: AppDimens.categoryCardBorder,
                      ),
                      boxShadow: [
                        BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.categoryCardBorder)),
                      ],
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: image - AppDimens.categoryCardImageRise + AppDimens.space4),
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: styles.h3.copyWith(color: onCard),
                        ),
                        const Spacer(),
                        if (_blocked)
                          Text(
                            offlineOnly ? loc.category_offline_only : loc.no_games_left,
                            style: styles.caption.copyWith(color: AppColors.textMuted),
                          )
                        else
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(loc.cg_left(gamesLeft), style: styles.caption.copyWith(color: muted)),
                                SizedBox(width: AppDimens.space4),
                                _TryChip(selected: selected, onTap: onTry),
                              ],
                            ),
                          ),
                        SizedBox(height: AppDimens.space8),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  top: 0,
                  start: 0,
                  end: 0,
                  child: Center(
                    child: _done && !offlineOnly
                        ? Icon3D(Icon3d.locked, size: image)
                        : KeyedSubtree(
                            key: artKey,
                            child: CategoryArt(imageUrl: category.imageUrl, index: index, size: image),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// «جرّب»: opens the free trial question.
class _TryChip extends StatelessWidget {
  const _TryChip({required this.selected, this.onTap});

  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: AppDimens.pill32 - AppDimens.space4,
          padding: EdgeInsets.symmetric(horizontal: AppDimens.space8),
          decoration: BoxDecoration(
            color: selected ? AppColors.onBrandTint : AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppDimens.radius8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon3D(Icon3d.preview, size: AppDimens.categoryTryIcon),
              SizedBox(width: AppDimens.space4),
              Text(
                Loc.of(context).cg_try,
                style: styles.caption.copyWith(color: selected ? AppColors.textOnBrand : AppColors.textBrand),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
