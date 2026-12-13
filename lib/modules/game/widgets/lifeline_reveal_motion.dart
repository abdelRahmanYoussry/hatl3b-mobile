import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:size_config/size_config.dart';

import '../../../core/motion/keyframes.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/theme/tokens/app_images.dart';

/// Figma `Lifeline reveal` (S04 · ... reveal (motion), the same on the board):
/// a light scrim, a yellow glow and slowly turning rays behind the card, which
/// pops in tilted, settles with a spring and wiggles. With [exits] it all
/// fades out at [exitAt] and [onDone] runs at [duration]; without (the
/// «كلّم صاحبك» card, Figma `running`) it stays and the rays keep turning.
class LifelineRevealMotion extends StatefulWidget {
  const LifelineRevealMotion({super.key, required this.child, this.exits = true, this.onDone});

  final Widget child;
  final bool exits;
  final VoidCallback? onDone;

  static const Duration duration = Duration(milliseconds: 2350);
  static const double exitAt = 2000;

  /// Without [exits] the rays turn 120° in 4 s (Figma `running`).
  static const Duration stayDuration = Duration(milliseconds: 4000);

  @override
  State<LifelineRevealMotion> createState() => _LifelineRevealMotionState();
}

class _LifelineRevealMotionState extends State<LifelineRevealMotion> with SingleTickerProviderStateMixin {
  // Figma keyframes (ms). The exit keys only apply with `exits`.
  static const _scrim = Track([Kf(0, 0, cssEaseOut), Kf(250, 1), Kf(2000, 1, cssEaseIn), Kf(2350, 0)]);
  static const _glowOpacity = Track([
    Kf(200, 0, cssEaseOut),
    Kf(300, 1, cssEaseOut),
    Kf(700, .85),
    Kf(2000, .85, cssEaseIn),
    Kf(2350, 0),
  ]);
  static const _glowScale = Track([Kf(200, .4, cssEaseOut), Kf(320, 1.4, cssEaseOut), Kf(750, 1)]);
  static const _raysOpacity = Track([
    Kf(220, 0, cssEaseOut),
    Kf(320, .6, cssEaseOut),
    Kf(800, .22),
    Kf(2000, .22, cssEaseIn),
    Kf(2350, 0),
  ]);
  static const _raysTurn = Track([Kf(0, 0), Kf(2350, 1.22173)]);
  static const _raysTurnStaying = Track([Kf(0, 0), Kf(4000, 2.094395)]);
  static const _cardOpacity = Track([Kf(0, 0, cssEaseOut), Kf(120, 1), Kf(2000, 1, cssEaseIn), Kf(2350, 0)]);
  static const _cardTilt = Track([
    Kf(0, 14, cssEaseIn),
    Kf(280, 0),
    Kf(700, 0, cssEaseInOut),
    Kf(780, 6, cssEaseInOut),
    Kf(860, -5, cssEaseInOut),
    Kf(940, 4, cssEaseInOut),
    Kf(1020, -3, cssEaseOut),
    Kf(1100, 1.5),
    Kf(1200, 0),
  ]);
  static const _cardScale = Track([
    Kf(0, .15, cssEaseIn),
    Kf(280, 1.18, cssEaseOut),
    Kf(400, .94, figmaSpring),
    Kf(700, 1),
    Kf(2000, 1, cssEaseIn),
    Kf(2350, .5),
  ]);
  static const _cardShake = Track([
    Kf(700, 0, cssEaseInOut),
    Kf(780, -8, cssEaseInOut),
    Kf(860, 7, cssEaseInOut),
    Kf(940, -5, cssEaseInOut),
    Kf(1020, 3, cssEaseOut),
    Kf(1200, 0),
  ]);
  static const _cardRise = Track([Kf(2000, 0, cssEaseIn), Kf(2350, -30)]);

  /// The rays' own tilt in Figma (-12°).
  static const double _raysBase = -12 * math.pi / 180;

  /// Where the card rests (reduced motion shows only this).
  static const double _rest = 1200;

  late final AnimationController _controller;
  Timer? _done;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.exits ? LifelineRevealMotion.duration : LifelineRevealMotion.stayDuration,
    );
    if (widget.exits) _done = Timer(LifelineRevealMotion.duration, () => widget.onDone?.call());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && !_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _done?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final elapsed = _controller.value * _controller.duration!.inMilliseconds;
        final ms = still
            ? _rest
            : widget.exits
                ? elapsed
                : math.min(elapsed, LifelineRevealMotion.exitAt);
        final turn = widget.exits ? _raysTurn.at(elapsed) : _raysTurnStaying.at(elapsed);
        return Stack(
          fit: StackFit.expand,
          children: [
            IgnorePointer(child: ColoredBox(color: AppColors.overlay.withValues(alpha: .3 * _scrim.at(ms)))),
            Center(
              child: Opacity(
                opacity: _glowOpacity.at(ms),
                child: Transform.scale(
                  scale: _glowScale.at(ms),
                  child: SvgPicture.asset(AppImages.revealGlow, width: AppDimens.revealGlow),
                ),
              ),
            ),
            Center(
              child: Opacity(
                opacity: _raysOpacity.at(ms),
                child: Transform.rotate(
                  angle: _raysBase + (still ? 0 : turn),
                  child: SvgPicture.asset(AppImages.revealRays, width: AppDimens.revealRays),
                ),
              ),
            ),
            Opacity(
              opacity: _cardOpacity.at(ms),
              child: Transform.translate(
                offset: Offset(_cardShake.at(ms).s, _cardRise.at(ms).s),
                child: Transform.rotate(
                  angle: _cardTilt.at(ms) * math.pi / 180,
                  child: Transform.scale(scale: _cardScale.at(ms), child: child),
                ),
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}
