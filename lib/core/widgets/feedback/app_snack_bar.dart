import 'package:flutter/material.dart';

import '../../localization/failure_message.dart';
import '../../remote/failure.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// Toast tones (Figma `Toast`).
enum ToastTone { info, success, error }

/// Short auto-hiding message at the bottom center (Figma `Toast`).
extension AppSnackBar on BuildContext {
  static const Duration toastDuration = Duration(milliseconds: 2500);

  void showMessage(String message, {bool isError = false, ToastTone? tone}) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Center(child: AppToast(message: message, tone: tone ?? (isError ? ToastTone.error : ToastTone.info))),
          duration: toastDuration,
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.transparent,
          elevation: 0,
          padding: EdgeInsets.zero,
        ),
      );
  }

  void showFailure(Failure failure) => showMessage(failure.localized(this), tone: ToastTone.error);
}

/// The toast pill: 48 high. Info is dark purple with a check in a white badge;
/// success and error are soft green / red with their 3D icon.
class AppToast extends StatelessWidget {
  const AppToast({super.key, required this.message, this.tone = ToastTone.info});

  final String message;
  final ToastTone tone;

  @override
  Widget build(BuildContext context) {
    final info = tone == ToastTone.info;
    final style = AppTextStyles.of(context).label.copyWith(
          color: info ? AppColors.textOnBrand : AppColors.textPrimary,
        );
    final icon = switch (tone) {
      ToastTone.info => Container(
          width: AppDimens.pill32,
          height: AppDimens.pill32,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
          child: Icon3D(Icon3d.check, size: AppDimens.icon16),
        ),
      ToastTone.success => Icon3D(Icon3d.correct, size: AppDimens.icon32),
      ToastTone.error => Icon3D(Icon3d.noInternet, size: AppDimens.icon32),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        height: AppDimens.buttonM,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space16),
        decoration: BoxDecoration(
          color: switch (tone) {
            ToastTone.info => AppColors.dark,
            ToastTone.success => AppColors.successSoft,
            ToastTone.error => AppColors.errorSoft,
          },
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          boxShadow: [
            BoxShadow(color: AppColors.softCardShadow, offset: Offset(0, AppDimens.space8), blurRadius: AppDimens.space12),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(message, style: style, maxLines: 2, overflow: TextOverflow.ellipsis)),
            SizedBox(width: AppDimens.space12),
            icon,
          ],
        ),
      ),
    );
  }
}
