import 'package:flutter/material.dart';

import '../../localization/failure_message.dart';
import '../../localization/gen/loc.dart';
import '../../remote/failure.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../buttons/app_button.dart';
import '../icons/icon_3d.dart';

/// Full-area error with a retry button. Use it for any `state.x.failure`.
///
/// No internet shows the design's «النت فصل!» (Figma `SYS · No internet`);
/// other errors use the same layout with their own message.
class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.failure, this.onRetry, this.onHome});

  final Failure failure;
  final VoidCallback? onRetry;

  /// «الرئيسية» beside «جرّب تاني», for a page with no other way back.
  final VoidCallback? onHome;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final offline = failure is NetworkFailure;
    // Shrinks to fit short phones (and small cards) instead of scrolling,
    // so «جرّب تاني» always shows whole.
    return Padding(
      padding: EdgeInsets.all(AppDimens.space24),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon3D(offline ? Icon3d.noInternet : Icon3d.error, size: AppDimens.stateIcon),
              SizedBox(height: AppDimens.space16),
              Text(offline ? loc.no_internet_title : loc.error_title, style: styles.h1, textAlign: TextAlign.center),
              SizedBox(height: AppDimens.balanceGap),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: AppDimens.stateTextWidth),
                child: Text(
                  offline ? loc.no_internet_body : failure.localized(context),
                  textAlign: TextAlign.center,
                  style: styles.body.copyWith(color: AppColors.textSecondary),
                ),
              ),
              if (onRetry != null || onHome != null) ...[
                SizedBox(height: AppDimens.space16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (onRetry != null)
                      SizedBox(
                        width: AppDimens.stateButtonWidth,
                        child: AppButton(
                          label: loc.retry,
                          icon: Icon3d.refresh,
                          size: AppButtonSize.medium,
                          expand: true,
                          onPressed: onRetry,
                        ),
                      ),
                    if (onRetry != null && onHome != null) SizedBox(width: AppDimens.space12),
                    if (onHome != null)
                      SizedBox(
                        width: AppDimens.stateButtonWidth,
                        child: AppButton(
                          label: loc.home,
                          icon: Icon3d.home,
                          variant: AppButtonVariant.soft,
                          size: AppButtonSize.medium,
                          expand: true,
                          onPressed: onHome,
                        ),
                      ),
                  ],
                ),
                // The button's 3D edge.
                SizedBox(height: AppDimens.edge3d),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
