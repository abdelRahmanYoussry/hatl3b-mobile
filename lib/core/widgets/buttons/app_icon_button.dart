import 'package:flutter/material.dart';

import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';
import 'pressable_3d.dart';

/// Icon button colors (Figma `Icon Button` / style).
enum AppIconButtonVariant {
  primary(AppColors.actionPrimary, AppColors.actionPrimaryEdge),
  secondary(AppColors.actionSecondary, AppColors.actionSecondaryEdge),
  soft(AppColors.brandSoft, AppColors.cardEdge, border: AppColors.borderBrandSoft),

  /// Translucent white on purple surfaces, flat (no 3D edge).
  onBrand(AppColors.onBrandTint, null);

  const AppIconButtonVariant(this.face, this.edge, {this.border});

  final Color face;
  final Color? edge;
  final Color? border;
}

/// Square 3D icon button for top bars (end, exit, settings, back):
/// M = 48 (radius 16), S = 40 (radius 12), with a 24 icon.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.variant = AppIconButtonVariant.soft,
    this.small = false,
  });

  final Icon3d icon;
  final VoidCallback? onPressed;

  /// Read by screen readers and shown on long press.
  final String tooltip;
  final AppIconButtonVariant variant;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final side = small ? AppDimens.buttonS : AppDimens.buttonM;
    final radius = small ? AppDimens.radius12 : AppDimens.radius16;
    final enabled = onPressed != null;
    final body = SizedBox.square(
      dimension: side,
      child: Center(
        child: Opacity(
          opacity: enabled ? 1 : AppDimens.disabledOpacity,
          child: Icon3D(icon, size: AppDimens.icon24),
        ),
      ),
    );

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: tooltip,
        excludeSemantics: true,
        child: variant.edge == null
            ? GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPressed,
                child: DecoratedBox(
                  decoration: BoxDecoration(color: variant.face, borderRadius: BorderRadius.circular(radius)),
                  child: body,
                ),
              )
            : Pressable3D(
                onPressed: onPressed,
                face: variant.face,
                edge: variant.edge!,
                border: variant.border,
                radius: radius,
                showDisabledEdge: true,
                child: body,
              ),
      ),
    );
  }
}
