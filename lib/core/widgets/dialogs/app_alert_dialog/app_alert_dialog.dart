import 'package:flutter/material.dart';

import '../../../localization/gen/loc.dart';
import '../../../theme/tokens/app_colors.dart';
import '../../../theme/tokens/app_dimens.dart';
import '../../buttons/app_button.dart';
import '../../icons/icon_3d.dart';
import 'app_alert_dialog_theme.dart';

/// The design's centered dialog (Figma `Dialog`): a 72 3D icon, a title, a
/// message and the actions. Never a bottom sheet.
///
/// - Confirm (default): «إلغاء» (soft) and the confirm button; the confirm
///   button is the last one (on the left in Arabic) and orange when
///   [destructive], purple otherwise.
/// - Info ([cancelLabel] == ''): one yellow button that fills the row.
///
/// Open it with `Nav.alert(context, title: ...)`, which returns a bool.
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
    this.primary = false,
    this.soft = false,
    this.confirmIcon,
    this.content,
    this.onConfirm,
    this.iconKey,
    this.hideIcon = false,
  });

  final String title;
  final String? message;
  final Icon3d? icon;

  /// Defaults to «تأكيد» (confirm) or «تمام» (info).
  final String? confirmLabel;

  /// Defaults to «إلغاء». An empty string makes it an info dialog.
  final String? cancelLabel;
  final bool destructive;

  /// A yellow confirm button (e.g. «حاول تاني» after a failed payment).
  final bool primary;

  /// A light purple confirm button (a way out that is not the main thing).
  final bool soft;

  /// Shown on the confirm button.
  final Icon3d? confirmIcon;

  /// Extra content under the message (e.g. a password field).
  final Widget? content;

  /// Replaces closing with `true` on confirm (e.g. to check a field first).
  final VoidCallback? onConfirm;

  /// For [PopupIconMotion]: finds where the icon lands, and keeps its place
  /// empty while the flying icon is on its way.
  final GlobalKey? iconKey;
  final bool hideIcon;

  /// The 60% overlay behind every dialog.
  static Color get barrierColor => AppColors.overlay.withValues(alpha: .6);

  bool get isInfo => cancelLabel != null && cancelLabel!.isEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = AppAlertDialogTheme.of(context);
    final loc = Loc.of(context);
    final confirm = AppButton(
      label: confirmLabel ?? (isInfo ? loc.ok : loc.confirm),
      size: AppButtonSize.medium,
      icon: confirmIcon,
      expand: true,
      variant: soft
          ? AppButtonVariant.soft
          : isInfo || primary
          ? AppButtonVariant.primary
          : destructive
          ? AppButtonVariant.alert
          : AppButtonVariant.secondary,
      onPressed: onConfirm ?? () => Navigator.pop(context, true),
    );

    return Dialog(
      backgroundColor: AppColors.surface,
      elevation: 0,
      insetPadding: EdgeInsets.all(AppDimens.space16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: const BorderSide(color: AppColors.focus, width: AppDimens.focusRing),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.dialogWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Opacity(
                  key: iconKey,
                  opacity: hideIcon ? 0 : 1,
                  child: Icon3D(icon!, size: AppDimens.icon72),
                ),
                SizedBox(height: AppDimens.space16),
              ],
              Text(title, style: theme.titleStyle, textAlign: TextAlign.center),
              if (message != null) ...[
                SizedBox(height: AppDimens.space16),
                Text(message!, style: theme.messageStyle, textAlign: TextAlign.center),
              ],
              if (content != null) ...[SizedBox(height: AppDimens.space16), content!],
              SizedBox(height: AppDimens.space16),
              Row(
                children: [
                  if (!isInfo) ...[
                    Expanded(
                      child: AppButton(
                        label: cancelLabel ?? loc.cancel,
                        size: AppButtonSize.medium,
                        expand: true,
                        variant: AppButtonVariant.soft,
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    SizedBox(width: AppDimens.space12),
                  ],
                  Expanded(child: confirm),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
