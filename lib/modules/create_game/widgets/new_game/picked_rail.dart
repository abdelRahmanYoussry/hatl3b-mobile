import 'package:flutter/material.dart';

import '../../../../core/localization/app_locales.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../content/models/catalog_category.dart';
import '../../../home/widgets/category_art.dart';

/// The picked categories down the side (Figma S02 `Rail`): one place per
/// category of the game, a «+» while empty, tap a picked one to remove it.
class PickedRail extends StatelessWidget {
  const PickedRail({
    super.key,
    required this.picked,
    required this.slots,
    required this.indexOf,
    required this.onRemove,
    this.slotKey,
  });

  final List<CatalogCategory> picked;
  final int slots;

  /// The category's place in the grid (keeps the same fallback icon).
  final int Function(CatalogCategory) indexOf;
  final ValueChanged<CatalogCategory> onRemove;

  /// Marks each picked picture, where a picked card's picture flies to.
  final GlobalKey Function(String categoryId)? slotKey;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppDimens.newGameRailWidth,
      padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        border: Border.all(color: AppColors.borderBrandSoft, width: AppDimens.cardBorder),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Each place takes its share of the height and shrinks on short
          // screens instead of overflowing.
          for (var i = 0; i < slots; i++)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: i < picked.length
                    ? _PickedSlot(
                        category: picked[i],
                        index: indexOf(picked[i]),
                        onRemove: () => onRemove(picked[i]),
                        artKey: slotKey?.call(picked[i].id),
                      )
                    : const _EmptySlot(),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptySlot extends StatelessWidget {
  const _EmptySlot();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Loc.of(context).cg_slot_empty,
      child: Container(
        width: AppDimens.newGameRailSlot,
        height: AppDimens.newGameRailSlot,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(AppDimens.radius12)),
        child: Icon3D(Icon3d.plus, size: AppDimens.icon24),
      ),
    );
  }
}

class _PickedSlot extends StatelessWidget {
  const _PickedSlot({required this.category, required this.index, required this.onRemove, this.artKey});

  final GlobalKey? artKey;

  final CatalogCategory category;
  final int index;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final franco = Localizations.localeOf(context).isFranco;
    final slot = AppDimens.newGameRailSlot;
    final badge = AppDimens.newGameSlotBadge;
    return Semantics(
      button: true,
      label: Loc.of(context).cg_remove(category.name.pick(franco: franco)),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onRemove,
        child: SizedBox(
          width: slot + badge / 2,
          height: slot + badge / 4,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: 0,
                start: 0,
                child: Container(
                  width: slot,
                  height: slot,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.brandSoft,
                    borderRadius: BorderRadius.circular(AppDimens.radius12),
                  ),
                  child: KeyedSubtree(
                    key: artKey,
                    child: CategoryArt(imageUrl: category.imageUrl, index: index, size: AppDimens.icon32),
                  ),
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: Container(
                  width: badge,
                  height: badge,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.action, shape: BoxShape.circle),
                  child: Container(width: badge / 2, height: AppDimens.cardBorder, color: AppColors.onAction),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
