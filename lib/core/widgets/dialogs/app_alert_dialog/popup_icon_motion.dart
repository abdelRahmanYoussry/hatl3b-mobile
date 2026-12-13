import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../../motion/keyframes.dart';
import '../../icons/icon_3d.dart';
import 'app_alert_dialog.dart';

/// Figma `Popup icon motion` (end / exit / log out confirms): the tapped
/// button's icon hops, spins once and flies into the dialog's icon place
/// while the scrim fades in and the dialog pops up with a spring.
///
/// [builder] builds the dialog with the key of its icon (to find where the
/// icon lands) and whether to hide it (the flying icon stands in for it
/// until it lands).
class PopupIconMotion extends StatefulWidget {
  const PopupIconMotion({super.key, required this.from, required this.icon, required this.builder});

  /// The tapped button's icon, in global coordinates.
  final Rect from;
  final Icon3d icon;
  final Widget Function(GlobalKey iconKey, bool hideIcon) builder;

  static const Duration duration = Duration(milliseconds: 820);

  /// Where [context]'s widget is on the screen (the icon to fly from); with
  /// [iconSize], a square of that size at its center (an icon button).
  static Rect? rectOf(BuildContext context, {double? iconSize}) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    final rect = box.localToGlobal(Offset.zero) & box.size;
    return iconSize == null ? rect : Rect.fromCenter(center: rect.center, width: iconSize, height: iconSize);
  }

  @override
  State<PopupIconMotion> createState() => _PopupIconMotionState();
}

class _PopupIconMotionState extends State<PopupIconMotion> with SingleTickerProviderStateMixin {
  // Figma keyframes (ms).
  static const _scrim = Track([Kf(150, 0, cssEaseOut), Kf(450, 1)]);
  static const _cardOpacity = Track([Kf(380, 0, cssEaseOut), Kf(500, 1)]);
  static const _cardScale = Track([Kf(380, .3, figmaPopSpring), Kf(820, 1)]);
  static const _cardRise = Track([Kf(380, 24, figmaPopSpringSoft), Kf(820, 0)]);
  static const _iconSpin = Track([Kf(0, 0, cssEaseOut), Kf(100, 12, cssEaseIn), Kf(180, 0, cssEaseOut), Kf(500, 360)]);
  static const _iconAcross = Track([Kf(180, 0, cssEaseOut), Kf(500, 1)]);

  /// The icon hops up before it flies.
  static const double _hop = -24;

  /// At 500 ms the icon is this far below where it lands, then settles
  /// (Figma: 78 when it flies down, 90 when it flies up).
  static const double _belowDown = 78;
  static const double _belowUp = 90;

  late final AnimationController _controller = AnimationController(vsync: this, duration: PopupIconMotion.duration);
  final _stack = GlobalKey();
  final _outer = GlobalKey();
  final _inner = GlobalKey();
  final _icon = GlobalKey();
  Rect? _target;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.value == 0 && !_controller.isAnimating) {
      _controller.forward();
    }
  }

  /// Where the dialog's icon sits once the dialog is at rest: its place
  /// inside the dialog (untransformed) laid on the dialog's own box.
  void _measure() {
    if (!mounted) return;
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final outer = _outer.currentContext?.findRenderObject() as RenderBox?;
    final inner = _inner.currentContext?.findRenderObject() as RenderBox?;
    final icon = _icon.currentContext?.findRenderObject() as RenderBox?;
    if (stack == null || outer == null || inner == null || icon == null) return;
    final inside = icon.localToGlobal(Offset.zero, ancestor: inner);
    final topLeft = stack.globalToLocal(outer.localToGlobal(inside));
    setState(() => _target = topLeft & icon.size);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final ms = _controller.value * PopupIconMotion.duration.inMilliseconds;
        final landed = _controller.isCompleted;
        return Stack(
          key: _stack,
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ColoredBox(color: AppAlertDialog.barrierColor.withValues(alpha: .6 * _scrim.at(ms))),
            ),
            KeyedSubtree(
              key: _outer,
              child: Opacity(
                opacity: _cardOpacity.at(ms),
                child: Transform.translate(
                  offset: Offset(0, _cardRise.at(ms).s),
                  child: Transform.scale(
                    scale: _cardScale.at(ms),
                    child: KeyedSubtree(key: _inner, child: widget.builder(_icon, !landed)),
                  ),
                ),
              ),
            ),
            if (!landed) _flyingIcon(context, ms),
          ],
        );
      },
    );
  }

  Widget _flyingIcon(BuildContext context, double ms) {
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final start = stack == null ? widget.from.center : stack.globalToLocal(widget.from.center);
    final startSize = widget.from.shortestSide;
    final target = _target;
    final end = target?.center ?? start;
    final endScale = target == null ? 1.0 : target.width / startSize;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final scale = Track([
      const Kf(0, 1, cssEaseOut),
      const Kf(100, 1.35, cssEaseIn),
      const Kf(180, .95, cssEaseOut),
      Kf(500, endScale * 4 / 3, figmaPopSpringSoft),
      Kf(820, endScale),
    ]).at(ms);
    final y = Track([
      const Kf(180, 0, cssEaseOut),
      Kf(330, _hop.s, cssEaseIn),
      Kf(500, dy + (dy >= 0 ? _belowDown : _belowUp).s, cssEaseInOut),
      Kf(820, dy),
    ]).at(ms);
    final size = startSize * scale;
    final spin = _iconSpin.at(ms) * (dx < 0 ? -1 : 1) * math.pi / 180;
    return Positioned(
      left: start.dx + dx * _iconAcross.at(ms) - size / 2,
      top: start.dy + y - size / 2,
      width: size,
      height: size,
      child: IgnorePointer(child: Transform.rotate(angle: spin, child: Icon3D(widget.icon, size: size))),
    );
  }
}
