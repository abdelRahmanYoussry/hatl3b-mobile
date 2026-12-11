import 'package:flutter/material.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../buttons/pressable_3d.dart';

/// Pill chip for sections and filters (Figma `Chip`): 40 high, light purple
/// with a soft edge, or purple with a darker edge when [selected].
class AppChip extends StatelessWidget {
  const AppChip({super.key, required this.label, required this.selected, required this.onPressed});

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).label.copyWith(
          color: selected ? AppColors.textOnBrand : AppColors.textBrand,
        );
    return Semantics(
      button: true,
      selected: selected,
      child: Pressable3D(
        onPressed: onPressed,
        face: selected ? AppColors.chipSelected : AppColors.chipDefault,
        edge: selected ? AppColors.actionSecondaryEdge : AppColors.cardEdge,
        radius: AppDimens.radiusFull,
        showDisabledEdge: true,
        child: SizedBox(
          height: AppDimens.pill40,
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space16),
            child: Center(widthFactor: 1, child: Text(label, style: style, maxLines: 1)),
          ),
        ),
      ),
    );
  }
}
