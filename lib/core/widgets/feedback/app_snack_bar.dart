import 'package:flutter/material.dart';

import '../../localization/failure_message.dart';
import '../../remote/failure.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// Toast tones (Figma `Toast`).
enum ToastTone { info, success, error }

/// Short auto-hiding message at the top center (Figma screens `P17`,
/// `SYS · Home game saved`). A new message replaces the one on screen.
extension AppSnackBar on BuildContext {
  static const Duration toastDuration = Duration(milliseconds: 2500);

  void showMessage(String message, {bool isError = false, ToastTone? tone}) {
    final overlay = Overlay.maybeOf(this, rootOverlay: true);
    if (overlay == null) return;
    _ToastLayer.show(overlay, AppToast(message: message, tone: tone ?? (isError ? ToastTone.error : ToastTone.info)));
  }

  void showFailure(Failure failure) => showMessage(failure.localized(this), tone: ToastTone.error);
}

/// Holds the toast on top of every page: slides in from the top, stays for
/// [AppSnackBar.toastDuration], then fades out and removes itself.
class _ToastLayer extends StatefulWidget {
  const _ToastLayer({required this.toast, required this.onDone});

  final Widget toast;
  final VoidCallback onDone;

  static const Duration fade = Duration(milliseconds: 200);
  static OverlayEntry? _current;

  static void show(OverlayState overlay, Widget toast) {
    _current?.remove();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastLayer(
        toast: toast,
        onDone: () {
          if (_current == entry) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  @override
  State<_ToastLayer> createState() => _ToastLayerState();
}

class _ToastLayerState extends State<_ToastLayer> with SingleTickerProviderStateMixin {
  static final int _total = (_ToastLayer.fade * 2 + AppSnackBar.toastDuration).inMilliseconds;
  static final double _edge = _ToastLayer.fade.inMilliseconds / _total;

  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
  )..forward().whenComplete(widget.onDone);

  /// 0 → 1 while coming in, 1 while shown, 1 → 0 while leaving.
  double get _shown {
    final t = _life.value;
    if (t < _edge) return Curves.easeOut.transform(t / _edge);
    if (t > 1 - _edge) return Curves.easeIn.transform((1 - t) / _edge);
    return 1;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: EdgeInsets.only(top: AppDimens.space20),
            child: AnimatedBuilder(
              animation: _life,
              builder: (context, child) => Opacity(
                opacity: _shown,
                child: Transform.translate(offset: Offset(0, -AppDimens.space16 * (1 - _shown)), child: child),
              ),
              child: Material(type: MaterialType.transparency, child: widget.toast),
            ),
          ),
        ),
      ),
    );
  }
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
            icon,
            SizedBox(width: AppDimens.space12),
            Flexible(child: Text(message, style: style, maxLines: 2, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
