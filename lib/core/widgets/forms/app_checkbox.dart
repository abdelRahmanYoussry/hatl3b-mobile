import 'package:flutter/material.dart';

import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// The design's checkbox (Figma A4 terms): a 20 box, radius 6, with the
/// purple 3D check when on. [label] sits after it and toggles it too.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.value, required this.onChanged, required this.label});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: value,
      enabled: onChanged != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppDimens.space4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                width: AppDimens.checkbox,
                height: AppDimens.checkbox,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value ? AppColors.brandSoft : AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radius8 * .75),
                  border: Border.all(
                    color: value ? AppColors.borderBrandSoft : AppColors.border,
                    width: AppDimens.borderMedium,
                  ),
                ),
                child: value ? Icon3D(Icon3d.check, size: AppDimens.icon16) : null,
              ),
              SizedBox(width: AppDimens.space8),
              Flexible(child: label),
            ],
          ),
        ),
      ),
    );
  }
}
