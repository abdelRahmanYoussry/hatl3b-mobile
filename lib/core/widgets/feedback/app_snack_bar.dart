import 'package:flutter/material.dart';

import '../../localization/failure_message.dart';
import '../../remote/failure.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// Toast tones (Figma `Toast`).
enum ToastTone {
  info,
  success,
  error,

  /// Not allowed now, and why: like [info] with the warning sign.
  warning,
}

/// Short auto-hiding message at the top center (Figma screens `P17`,
/// `SYS · Home game saved`). A new message replaces the one on screen.
extension AppSnackBar on BuildContext {
  static const Duration toastDuration = Duration(milliseconds: 2500);

  /// A toast with an action stays longer: there is something to press.
  static const Duration actionToastDuration = Duration(seconds: 5);

  /// [actionLabel] adds a yellow button (Figma `Toast` · Show action, e.g.
  /// «رجّعه»): [onAction] runs and the toast goes away.
  void showMessage(
    String message, {
    bool isError = false,
    ToastTone? tone,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = Overlay.maybeOf(this, rootOverlay: true);
    if (overlay == null) return;
    _ToastLayer.show(
      overlay,
      (close) => AppToast(
        message: message,
        tone: tone ?? (isError ? ToastTone.error : ToastTone.info),
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                close();
                onAction();
              },
      ),
      stay: onAction == null ? toastDuration : actionToastDuration,
      interactive: onAction != null,
    );
  }

  void showFailure(Failure failure) => showMessage(failure.localized(this), tone: ToastTone.error);
}

/// Holds the toast on top of every page: slides in from the top, stays for
/// [stay], then fades out and removes itself.
class _ToastLayer extends StatefulWidget {
  const _ToastLayer({required this.toast, required this.onDone, required this.stay, required this.interactive});

  final Widget toast;
  final VoidCallback onDone;
  final Duration stay;

  /// Takes taps (it has an action); otherwise they reach the page under it.
  final bool interactive;

  static const Duration fade = Duration(milliseconds: 200);
  static OverlayEntry? _current;

  static void show(
    OverlayState overlay,
    Widget Function(VoidCallback close) toast, {
    required Duration stay,
    required bool interactive,
  }) {
    _current?.remove();
    late final OverlayEntry entry;
    void close() {
      if (_current == entry) _current = null;
      if (entry.mounted) entry.remove();
    }

    entry = OverlayEntry(
      builder: (_) => _ToastLayer(toast: toast(close), onDone: close, stay: stay, interactive: interactive),
    );
    _current = entry;
    overlay.insert(entry);
  }

  @override
  State<_ToastLayer> createState() => _ToastLayerState();
}

class _ToastLayerState extends State<_ToastLayer> with SingleTickerProviderStateMixin {
  late final int _total = (_ToastLayer.fade * 2 + widget.stay).inMilliseconds;
  late final double _edge = _ToastLayer.fade.inMilliseconds / _total;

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
      ignoring: !widget.interactive,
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

/// The toast pill: 48 high. Info is dark purple with a check in a white badge
/// (a warning: the warning sign);
/// success and error are soft green / red with their 3D icon.
class AppToast extends StatelessWidget {
  const AppToast({super.key, required this.message, this.tone = ToastTone.info, this.actionLabel, this.onAction});

  final String message;
  final ToastTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final info = tone == ToastTone.info || tone == ToastTone.warning;
    final style = AppTextStyles.of(context).label.copyWith(color: info ? AppColors.textOnBrand : AppColors.textPrimary);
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
      ToastTone.warning => Icon3D(Icon3d.error, size: AppDimens.icon32),
    };

    return Semantics(
      liveRegion: true,
      child: Container(
        height: AppDimens.buttonM,
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space16),
        decoration: BoxDecoration(
          color: switch (tone) {
            ToastTone.info || ToastTone.warning => AppColors.dark,
            ToastTone.success => AppColors.successSoft,
            ToastTone.error => AppColors.errorSoft,
          },
          borderRadius: BorderRadius.circular(AppDimens.radiusFull),
          boxShadow: [
            BoxShadow(
              color: AppColors.softCardShadow,
              offset: Offset(0, AppDimens.space8),
              blurRadius: AppDimens.space12,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            SizedBox(width: AppDimens.space12),
            Flexible(
              child: Text(message, style: style, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            if (actionLabel != null && onAction != null) ...[
              SizedBox(width: AppDimens.space12),
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAction,
                  child: Container(
                    height: AppDimens.buttonM,
                    alignment: Alignment.center,
                    child: Text(
                      actionLabel!,
                      style: AppTextStyles.of(context).button
                          .copyWith(color: info ? AppColors.accent : AppColors.textBrand),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
