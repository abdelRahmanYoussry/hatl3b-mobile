import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import 'keyframes.dart';

/// Figma `Dice roll` 2–4: the dice tilts back and forth, pops to 1.25 and
/// hops, every time [token] changes (and when it first shows with a
/// [token] above 0).
class IconShake extends StatefulWidget {
  const IconShake({super.key, required this.token, required this.child});

  final int token;
  final Widget child;

  static const Duration duration = Duration(milliseconds: 400);

  @override
  State<IconShake> createState() => _IconShakeState();
}

class _IconShakeState extends State<IconShake> with SingleTickerProviderStateMixin {
  static const _tilt = Track([
    Kf(0, 0, cssEaseInOut),
    Kf(60, 22, cssEaseInOut),
    Kf(120, -20, cssEaseInOut),
    Kf(180, 16, cssEaseInOut),
    Kf(240, -12, cssEaseInOut),
    Kf(300, 6, figmaOvershoot),
    Kf(400, 0),
  ]);
  static const _scale = Track([Kf(0, 1, cssEaseOut), Kf(150, 1.25, figmaOvershoot), Kf(400, 1)]);
  static const _hop = Track([Kf(0, 0, cssEaseOut), Kf(120, -6, cssEaseIn), Kf(240, 0, cssEaseOut), Kf(300, -2, cssEaseIn), Kf(400, 0)]);

  late final AnimationController _controller = AnimationController(vsync: this, duration: IconShake.duration);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.token > 0 && _controller.value == 0 && !_controller.isAnimating) _play();
  }

  @override
  void didUpdateWidget(IconShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.token != oldWidget.token) _play();
  }

  void _play() {
    if (MediaQuery.disableAnimationsOf(context)) return;
    _controller.forward(from: 0);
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
      builder: (context, child) {
        final ms = _controller.value * IconShake.duration.inMilliseconds;
        return Transform.translate(
          offset: Offset(0, _hop.at(ms).s),
          child: Transform.rotate(
            angle: _tilt.at(ms) * math.pi / 180,
            child: Transform.scale(scale: _scale.at(ms), child: child),
          ),
        );
      },
      child: widget.child,
    );
  }
}
