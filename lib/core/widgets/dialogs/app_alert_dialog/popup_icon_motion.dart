import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../../motion/keyframes.dart';
import '../../icons/icon_3d.dart';
import 'app_alert_dialog.dart';

/// The keyframes of an icon flying from a tapped button into a dialog while
/// the dialog pops up (all times in ms, from Figma).
class FlyScript {
  const FlyScript({
    required this.duration,
    required this.scrim,
    required this.cardOpacity,
    required this.cardScale,
    required this.cardRise,
    required this.spin,
    required this.across,
    required this.scale,
    required this.y,
  });

  final Duration duration;
  final Track scrim;
  final Track cardOpacity;
  final Track cardScale;

  /// The dialog rises this many design px.
  final Track cardRise;

  /// Degrees, turned the way the icon flies.
  final Track spin;

  /// 0..1 of the way across.
  final Track across;

  /// The icon's size as a multiple of the button's, for one landing at [end].
  final List<Kf> Function(double end) scale;

  /// Its height (px) for a landing [dy] below the button (negative: above).
  final List<Kf> Function(double dy) y;

  /// Figma `Popup icon motion` (end / exit / log out confirms): the icon hops,
  /// spins once and drops into the dialog's icon place.
  static final FlyScript popup = FlyScript(
    duration: const Duration(milliseconds: 820),
    scrim: const Track([Kf(150, 0, cssEaseOut), Kf(450, 1)]),
    cardOpacity: const Track([Kf(380, 0, cssEaseOut), Kf(500, 1)]),
    cardScale: const Track([Kf(380, .3, figmaPopSpring), Kf(820, 1)]),
    cardRise: const Track([Kf(380, 24, figmaPopSpringSoft), Kf(820, 0)]),
    spin: const Track([Kf(0, 0, cssEaseOut), Kf(100, 12, cssEaseIn), Kf(180, 0, cssEaseOut), Kf(500, 360)]),
    across: const Track([Kf(180, 0, cssEaseOut), Kf(500, 1)]),
    scale: (end) => [
      const Kf(0, 1, cssEaseOut),
      const Kf(100, 1.35, cssEaseIn),
      const Kf(180, .95, cssEaseOut),
      Kf(500, end * 4 / 3, figmaPopSpringSoft),
      Kf(820, end),
    ],
    // At 500 ms it is 78 (flying down) or 90 (flying up) below where it lands.
    y: (dy) => [
      const Kf(180, 0, cssEaseOut),
      Kf(330, (-24).s, cssEaseIn),
      Kf(500, dy + (dy >= 0 ? 78 : 90).s, cssEaseInOut),
      Kf(820, dy),
    ],
  );

  /// Figma `Dice roll` 1 (Teams → split popup): the «قسّم الفرق» dice
  /// shakes, leaps, grows past its size and lands in the popup's header.
  static final FlyScript dice = FlyScript(
    duration: const Duration(milliseconds: 1125),
    scrim: const Track([Kf(450, 0, cssEaseOut), Kf(800, 1)]),
    cardOpacity: const Track([Kf(620, 0, cssEaseOut), Kf(760, 1)]),
    cardScale: const Track([Kf(620, .35, figmaPopSpring), Kf(1050, 1)]),
    cardRise: const Track([Kf(620, 30, figmaPopSpringSoft), Kf(1050, 0)]),
    spin: const Track([
      Kf(0, 0, cssEaseInOut),
      Kf(72, 18, cssEaseInOut),
      Kf(138, -16, cssEaseInOut),
      Kf(210, 12, cssEaseInOut),
      Kf(282, -9, cssEaseOut),
      Kf(342, 0, cssEaseInOut),
      Kf(798, 380, cssEaseInOut),
      Kf(1122, 360),
    ]),
    across: const Track([Kf(360, 0, cssEaseOut), Kf(798, .496, cssEaseInOut), Kf(1122, 1)]),
    scale: (end) => [
      const Kf(0, 1, cssEaseOut),
      const Kf(282, 1.15, cssEaseIn),
      const Kf(360, .95, cssEaseOut),
      Kf(798, end * 3, cssEaseInOut),
      Kf(1122, end),
    ],
    // At 800 ms it is 136 below where it lands.
    y: (dy) => [
      const Kf(0, 0, cssEaseOut),
      Kf(282, (-3).s, cssEaseIn),
      const Kf(360, 0, cssEaseOut),
      Kf(582, (-60).s, cssEaseIn),
      Kf(798, dy + 136.s, cssEaseInOut),
      Kf(1122, dy),
    ],
  );
}

/// An icon flying from a tapped button into a dialog ([script]: the confirm
/// popups by default, or the split-teams dice), with the dialog popping up.
///
/// [builder] builds the dialog with the key of its icon (to find where the
/// icon lands) and whether to hide it (the flying icon stands in for it
/// until it lands).
class PopupIconMotion extends StatefulWidget {
  const PopupIconMotion({super.key, required this.from, required this.icon, required this.builder, this.script});

  /// The tapped button's icon, in global coordinates.
  final Rect from;
  final Icon3d icon;
  final Widget Function(GlobalKey iconKey, bool hideIcon) builder;
  final FlyScript? script;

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
  late final FlyScript _script = widget.script ?? FlyScript.popup;
  late final AnimationController _controller = AnimationController(vsync: this, duration: _script.duration);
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
        final ms = _controller.value * _script.duration.inMilliseconds;
        final landed = _controller.isCompleted;
        return Stack(
          key: _stack,
          fit: StackFit.expand,
          children: [
            IgnorePointer(
              child: ColoredBox(color: AppAlertDialog.barrierColor.withValues(alpha: .6 * _script.scrim.at(ms))),
            ),
            KeyedSubtree(
              key: _outer,
              child: Opacity(
                opacity: _script.cardOpacity.at(ms),
                child: Transform.translate(
                  offset: Offset(0, _script.cardRise.at(ms).s),
                  child: Transform.scale(
                    scale: _script.cardScale.at(ms),
                    child: KeyedSubtree(key: _inner, child: widget.builder(_icon, !landed)),
                  ),
                ),
              ),
            ),
            if (!landed) _flyingIcon(ms),
          ],
        );
      },
    );
  }

  Widget _flyingIcon(double ms) {
    final stack = _stack.currentContext?.findRenderObject() as RenderBox?;
    final start = stack == null ? widget.from.center : stack.globalToLocal(widget.from.center);
    final startSize = widget.from.shortestSide;
    final target = _target;
    final end = target?.center ?? start;
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final size = startSize * Track(_script.scale(target == null ? 1 : target.width / startSize)).at(ms);
    final spin = _script.spin.at(ms) * (dx < 0 ? -1 : 1) * math.pi / 180;
    return Positioned(
      left: start.dx + dx * _script.across.at(ms) - size / 2,
      top: start.dy + Track(_script.y(dy)).at(ms) - size / 2,
      width: size,
      height: size,
      child: IgnorePointer(child: Transform.rotate(angle: spin, child: Icon3D(widget.icon, size: size))),
    );
  }
}
