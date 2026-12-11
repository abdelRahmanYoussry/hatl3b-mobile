import 'package:flutter/material.dart';

import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';

/// On/off switch for sounds and music (Figma `Toggle`): a 56 x 32 track,
/// purple when on and light grey when off, with a white 24 knob. The knob
/// sits at the end when on (left in Arabic).
///
/// The whole settings row should be the touch target: pass the same
/// [onChanged] to the row and keep this one for screen readers.
class AppToggle extends StatelessWidget {
  const AppToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  static const Duration duration = Duration(milliseconds: 150);

  @override
  Widget build(BuildContext context) {
    final inset = (AppDimens.toggleHeight - AppDimens.toggleKnob) / 2;
    return Semantics(
      toggled: value,
      enabled: onChanged != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onChanged == null ? null : () => onChanged!(!value),
        child: AnimatedContainer(
          duration: duration,
          width: AppDimens.toggleWidth,
          height: AppDimens.toggleHeight,
          padding: EdgeInsets.all(inset),
          decoration: BoxDecoration(
            color: value ? AppColors.actionSecondary : AppColors.actionDisabled,
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          ),
          child: AnimatedAlign(
            duration: duration,
            curve: Curves.easeOut,
            // On = knob on the right in both languages, as in Figma.
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: AppDimens.toggleKnob,
              height: AppDimens.toggleKnob,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: AppColors.softCardShadow, offset: Offset(0, AppDimens.space8), blurRadius: AppDimens.space24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
