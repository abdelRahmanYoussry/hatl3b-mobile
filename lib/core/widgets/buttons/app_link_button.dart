import 'package:flutter/material.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';
import '../loading/waiting.dart';

/// Text-only action in the brand color (back to the question, forgot
/// password, skip). Touch height 48 (or 40 when [small]); the optional icon
/// comes after the label and arrows mirror by direction.
class AppLinkButton extends StatelessWidget {
  const AppLinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.small = false,
    this.waiting = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Icon3d? icon;
  final bool small;

  /// A tap waits for the server ([AppButton.waiting]).
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final style = (small ? styles.label : styles.button).copyWith(color: AppColors.textBrand);
    return Semantics(
      button: true,
      enabled: onPressed != null && !waiting,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: waiting ? null : onPressed,
        child: Opacity(
          opacity: onPressed == null ? .4 : 1,
          child: SizedBox(
            height: small ? AppDimens.buttonS : AppDimens.buttonM,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space8),
              child: Waiting(
                active: waiting,
                color: AppColors.textBrand,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    if (icon != null) ...[SizedBox(width: AppDimens.space8), Icon3D(icon!, size: AppDimens.icon24)],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
