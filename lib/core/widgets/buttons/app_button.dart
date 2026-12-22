import 'package:flutter/material.dart';

import '../../motion/icon_shake.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';
import '../name_text.dart';
import '../loading/loading_widget.dart';
import '../loading/waiting.dart';
import 'pressable_3d.dart';

/// Button colors (Figma `Button` / style).
enum AppButtonVariant {
  /// Play Yellow: the main call to action, one per screen.
  primary(AppColors.actionPrimary, AppColors.actionPrimaryEdge, AppColors.textOnYellow),

  /// Purple.
  secondary(AppColors.actionSecondary, AppColors.actionSecondaryEdge, AppColors.textOnBrand),

  /// Action Orange: end game, destructive confirm.
  alert(AppColors.actionAlert, AppColors.actionAlertEdge, AppColors.textOnBrand),

  /// Light purple: cancel / back.
  soft(AppColors.brandSoft, AppColors.cardEdge, AppColors.textBrand, border: AppColors.borderBrandSoft);

  const AppButtonVariant(this.face, this.edge, this.foreground, {this.border});

  final Color face;
  final Color edge;
  final Color foreground;
  final Color? border;
}

/// Button heights: L 56 (main call to action), M 48, S 40 (in game).
enum AppButtonSize { large, medium, small }

/// The design's soft 3D button: a face with a hard 4px darker edge under it.
/// Pressing moves the face down 4px and removes the edge.
///
/// [loading] shows a spinner and ignores taps (bind it to `state.x.loading`).
/// A null [onPressed] shows the disabled colors.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.loading = false,
    this.waiting = false,
    this.expand = false,
    this.iconKey,
    this.iconShake,
    this.keepFaceWhenDisabled = false,
    this.isName = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;

  /// Shown before the label (on the right in Arabic).
  final Icon3d? icon;
  final bool loading;

  /// A tap waits for the server: more taps are ignored, and the spinner shows
  /// only when it is slow ([Waiting]). The button keeps its size.
  final bool waiting;

  /// Takes the full width of its parent.
  final bool expand;

  /// Finds the icon on the screen (it flies into a dialog).
  final GlobalKey? iconKey;

  /// The icon shakes each time this changes (the split-teams dice).
  final int? iconShake;

  /// Disabled, it keeps the [variant]'s face and only the label and icon fade
  /// (instead of the grey disabled colors).
  final bool keepFaceWhenDisabled;

  /// [label] is a player's or team's name ([NameText]).
  final bool isName;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final styles = AppTextStyles.of(context);
    final foreground = enabled ? variant.foreground : AppColors.textMuted;
    final textStyle = (size == AppButtonSize.large ? styles.buttonL : styles.button).copyWith(color: foreground);
    final (height, padding) = switch (size) {
      AppButtonSize.large => (AppDimens.buttonL, AppDimens.space32),
      AppButtonSize.medium => (AppDimens.buttonM, AppDimens.space24),
      AppButtonSize.small => (AppDimens.buttonS, AppDimens.space16),
    };

    final content = loading
        ? LoadingWidget(size: AppDimens.icon24, color: foreground)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                KeyedSubtree(
                  key: iconKey,
                  child: Opacity(
                    opacity: enabled ? 1 : .4,
                    child: iconShake == null
                        ? Icon3D(icon!, size: AppDimens.icon24)
                        : IconShake(
                            token: iconShake!,
                            child: Icon3D(icon!, size: AppDimens.icon24),
                          ),
                  ),
                ),
                SizedBox(width: AppDimens.space8),
              ],
              Flexible(
                child: isName
                    ? NameText(label, style: textStyle)
                    : Text(label, style: textStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled && !loading && !waiting,
      child: Pressable3D(
        onPressed: loading || waiting ? null : onPressed,
        face: enabled || keepFaceWhenDisabled ? variant.face : AppColors.actionDisabled,
        edge: enabled || keepFaceWhenDisabled ? variant.edge : AppColors.actionDisabledEdge,
        border: enabled || keepFaceWhenDisabled ? variant.border : null,
        radius: AppDimens.radius16,
        showDisabledEdge: true,
        child: SizedBox(
          height: height,
          width: expand ? double.infinity : null,
          child: Padding(
            // A full-width button centers its content, so a small inset is
            // enough (and lets long labels fit in a row of buttons).
            padding: EdgeInsetsDirectional.symmetric(horizontal: expand ? AppDimens.space8 : padding),
            child: Center(
              widthFactor: 1,
              child: Waiting(active: waiting, color: foreground, child: content),
            ),
          ),
        ),
      ),
    );
  }
}
