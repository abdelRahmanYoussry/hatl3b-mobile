import 'package:flutter/material.dart';

import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/icons/icon_3d.dart';

/// A 56 settings row (Figma `Settings Row`): 3D icon, label, control. The whole
/// row is the touch target when [onPressed] is set.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    super.key,
    required this.icon,
    required this.label,
    required this.control,
    this.onPressed,
    this.danger = false,
    this.compactEnd = false,
  });

  final Icon3d icon;
  final String label;
  final Widget control;
  final VoidCallback? onPressed;

  /// Red label (log out).
  final bool danger;

  /// 8 instead of 16 on the end side, for a wide control (the language switch).
  final bool compactEnd;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).bodyL.copyWith(color: danger ? AppColors.error : AppColors.textPrimary);
    final radius = BorderRadius.circular(AppDimens.radius16);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: const BorderSide(color: AppColors.borderBrandSoft)),
      child: InkWell(
        onTap: onPressed,
        borderRadius: radius,
        child: SizedBox(
          height: AppDimens.buttonL,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppDimens.space16,
              end: compactEnd ? AppDimens.space8 : AppDimens.space16,
            ),
            child: Row(
              children: [
                Icon3D(icon, size: AppDimens.icon32),
                SizedBox(width: AppDimens.space12),
                Expanded(child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
                SizedBox(width: AppDimens.space12),
                control,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
