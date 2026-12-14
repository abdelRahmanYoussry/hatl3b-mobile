import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/motion/keyframes.dart';
import '../../../core/theme/tokens/app_colors.dart';

/// Figma `S06 · Winner / Draw — loop A (motion)`: the result scene keeps
/// moving on one 4s loop (rays, glow, the icons swaying, confetti rain and
/// two fireworks). Laid out on the 844 x 390 frame of [ResultView].
///
/// Gives its [builder] the loop's clock; with reduced motion the clock
/// stays still at its first frame.
class CelebrationClock extends StatefulWidget {
  const CelebrationClock({super.key, required this.builder});

  final Widget Function(BuildContext context, Animation<double> clock) builder;

  static const Duration loop = Duration(milliseconds: 4002);

  /// The clock's time in the loop, in ms.
  static double msOf(Animation<double> clock) => clock.value * loop.inMilliseconds;

  @override
  State<CelebrationClock> createState() => _CelebrationClockState();
}

class _CelebrationClockState extends State<CelebrationClock> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: CelebrationClock.loop);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _controller);
}

/// The loop's tracks for the scene's layers (Figma keyframes, ms).
abstract final class CelebrationTracks {
  static const _io = cssEaseInOut;

  /// The rays turn back and forth (deg).
  static const rays = Track([Kf(0, 0, _io), Kf(1998, -8, _io), Kf(4002, 0)]);

  /// The glow breathes.
  static const glow = Track([Kf(0, 1, _io), Kf(1002, 1.08, _io), Kf(1998, 1, _io), Kf(3000, 1.08, _io), Kf(4002, 1)]);

  /// The crown (or the draw icon) rocks (deg) and bobs.
  static const crownTurn = Track([Kf(0, 0, _io), Kf(1002, -4, _io), Kf(1998, 0, _io), Kf(3000, 4, _io), Kf(4002, 0)]);
  static const crownRise = Track([Kf(0, 0, _io), Kf(1002, -6, _io), Kf(1998, 0, _io), Kf(3000, -6, _io), Kf(4002, 0)]);

  /// The trophy rocks twice as fast (deg).
  static final trophy = _wave([0, -6, 0, 6]);

  /// The party popper swings (deg).
  static final popper = _wave([-8, 0, 8, 0]);

  /// The star pulses.
  static final star = _wave([1, 1.15, 1.3, 1.15]);

  /// A value repeated every 2s in four eased steps (half a second each).
  static Track _wave(List<double> steps) =>
      Track([for (var i = 0; i < 8; i++) Kf(_quarters[i], steps[i % 4], _io), Kf(4002, steps[0])]);

  static const _quarters = <double>[0, 498, 1002, 1500, 1998, 2502, 3000, 3498];
}

/// Rocks, bobs or pulses [child] on the loop's [clock].
class CelebrationSway extends StatelessWidget {
  const CelebrationSway({super.key, required this.clock, this.turn, this.rise, this.scale, required this.child});

  final Animation<double> clock;

  /// Degrees.
  final Track? turn;
  final Track? rise;
  final Track? scale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: clock,
      builder: (context, child) {
        final ms = CelebrationClock.msOf(clock);
        return Transform.translate(
          offset: Offset(0, rise?.at(ms) ?? 0),
          child: Transform.rotate(
            angle: (turn?.at(ms) ?? 0) * math.pi / 180,
            child: Transform.scale(scale: scale?.at(ms) ?? 1, child: child),
          ),
        );
      },
      child: child,
    );
  }
}

/// The confetti rain and the two fireworks, on the whole frame. [mirrored]
/// flips them (the Figma frame is the Arabic one). [bleed] is how far the
/// screen reaches past the frame: the rain starts above it and falls past it.
class CelebrationEffects extends StatelessWidget {
  const CelebrationEffects({super.key, required this.clock, required this.mirrored, this.bleed = EdgeInsets.zero});

  final Animation<double> clock;
  final bool mirrored;
  final EdgeInsets bleed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(size: _frame, painter: _EffectsPainter(clock, mirrored, bleed)),
    );
  }
}

const _frame = Size(844, 390);

/// One falling piece (Figma `Rain · Drop n`).
class _Drop {
  const _Drop(this.left, this.fallen, this.swayA, this.swayB);

  final double left;

  /// How far it has fallen at the loop's start (of [_Drop.wrap]).
  final double fallen;

  /// It sways a, b, -a, -b every 2s.
  final double swayA;
  final double swayB;

  /// It falls this far in one loop, and starts over from the top at [wrap].
  static const speed = 225.0;
  static const wrap = 450.0;
  static const top = -30.0;
}

const _drops = [
  _Drop(412, 152.438, 10.095, 4.369),
  _Drop(105, 304.875, 10.206, -9.584),
  _Drop(373, 14.625, -5.759, -15.995),
  _Drop(74, 159.75, -7.984, -0.502),
  _Drop(493, 312.188, -4.994, 9.801),
  _Drop(243, 29.25, 8.924, 10.787),
  _Drop(549, 167.063, 16.325, -4.743),
  _Drop(419, 319.5, 1.003, -7.937),
  _Drop(561, 43.875, -9.468, -5.599),
  _Drop(470, 174.375, -11.326, 8.229),
  _Drop(154, 326.813, 3.708, 16.591),
  _Drop(780, 58.5, 7.858, 1.499),
  _Drop(109, 181.688, 6.183, -9.098),
  _Drop(794, 334.125, -7.502, -11.821),
  _Drop(354, 73.125, -16.791, 2.659),
  _Drop(561, 189, -1.99, 7.749),
  _Drop(150, 341.438, 8.692, 6.742),
  _Drop(375, 87.75, 12.268, -6.745),
  _Drop(459, 196.313, -1.6, -16.925),
  _Drop(136, 348.75, -7.608, -2.472),
  _Drop(298, 102.375, -7.274, 8.251),
  _Drop(75, 203.625, 5.961, 12.668),
  _Drop(206, 356.063, 16.992, -0.534),
  _Drop(396, 117, 2.945, -7.438),
  _Drop(504, 210.938, -7.778, -7.778),
  _Drop(632, 363.375, -13.017, 5.154),
  _Drop(122, 131.625, -0.534, 16.992),
  _Drop(379, 218.25, 7.239, 3.406),
];

/// The big pieces (8 x 14); the rest are 5 x 9.
const _bigDrops = {3, 5, 11, 16, 19, 21, 22, 25};

/// One firework (Figma `FX · Fireworks`): a rocket rises [climb] to
/// [burst], then 12 sparks fly out.
class _Firework {
  const _Firework(this.burst, this.climb, this.start, this.firstColor);

  final Offset burst;
  final double climb;

  /// When the rocket leaves (ms).
  final double start;

  /// The first spark's colour in [AppColors.celebrationPieces].
  final int firstColor;
}

const _fireworks = [_Firework(Offset(121, 71), 330, 2598, 1), _Firework(Offset(561, 151), 250, 600, 3)];

/// Where each spark lands, from the burst.
const _sparks = [
  Offset(51.453, 24.43),
  Offset(45.902, 54.553),
  Offset(22.259, 80.367),
  Offset(-11.299, 69.741),
  Offset(-43.449, 63.181),
  Offset(-49.775, 30.694),
  Offset(-60.029, 1.832),
  Offset(-52.46, -32.346),
  Offset(-18.085, -39.923),
  Offset(13.038, -50.317),
  Offset(34.76, -25.345),
  Offset(58.071, -5.476),
];

class _EffectsPainter extends CustomPainter {
  _EffectsPainter(this.clock, this.mirrored, this.bleed) : super(repaint: clock);

  final Animation<double> clock;
  final bool mirrored;
  final EdgeInsets bleed;

  static const _pieces = AppColors.celebrationPieces;

  @override
  void paint(Canvas canvas, Size size) {
    final ms = CelebrationClock.msOf(clock);
    if (mirrored) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    _rain(canvas, ms);
    for (final firework in _fireworks) {
      _firework(canvas, firework, ms);
    }
  }

  void _rain(Canvas canvas, double ms) {
    final paint = Paint();
    final loop = CelebrationClock.loop.inMilliseconds;
    // On a taller screen the pieces fall the whole height, a bit faster.
    final stretch = (_Drop.wrap + bleed.vertical) / _Drop.wrap;
    for (var i = 0; i < _drops.length; i++) {
      final drop = _drops[i];
      final big = _bigDrops.contains(i);
      final fallen = (drop.fallen + ms * _Drop.speed / loop) % _Drop.wrap;
      final sway = _sways[i].at(ms);
      // Drops 1, 3, 5... turn a full turn back, the others a turn and a half on.
      final turn = (i.isEven ? -360 : 540) * ms / loop;
      final center = Offset(drop.left + 5 + sway, _Drop.top - bleed.top + 8 + fallen * stretch);
      paint.color = _pieces[i % _pieces.length].withValues(alpha: 0.9);
      canvas
        ..save()
        ..translate(center.dx, center.dy)
        ..rotate(turn * math.pi / 180)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: big ? 8 : 5, height: big ? 14 : 9),
            const Radius.circular(1.5),
          ),
          paint,
        )
        ..restore();
    }
  }

  static final _sways = [
    for (final drop in _drops)
      Track([
        for (var k = 0; k < 8; k++) Kf(CelebrationTracks._quarters[k], _swayStep(drop, k), cssEaseInOut),
        Kf(CelebrationClock.loop.inMilliseconds.toDouble(), drop.swayA),
      ]),
  ];

  static double _swayStep(_Drop drop, int k) => switch (k % 4) {
    0 => drop.swayA,
    1 => drop.swayB,
    2 => -drop.swayA,
    _ => -drop.swayB,
  };

  void _firework(Canvas canvas, _Firework f, double ms) {
    final t = ms - f.start;
    // The rocket and its trail climb for 450ms, eased out.
    if (t >= 12 && t <= 450) {
      final y = f.burst.dy + f.climb * (1 - cssEaseOut.transform(t / 450));
      canvas.drawCircle(Offset(f.burst.dx, y), 3, Paint()..color = AppColors.celebrationRocket);
      final trail = Rect.fromLTWH(f.burst.dx - 1, y + 3, 2, 22);
      canvas.drawRRect(
        RRect.fromRectAndRadius(trail, const Radius.circular(1)),
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.celebrationTrail, AppColors.celebrationTrail.withValues(alpha: 0)],
          ).createShader(trail),
      );
    }
    // Then the sparks fly out, shrink, and fade in their last 350ms.
    if (t < 462 || t > 1152) return;
    final out = cssEaseOut.transform(((t - 462) / 690).clamp(0, 1));
    final shrink = 1.4 - cssEaseIn.transform(((t - 450) / 702).clamp(0, 1));
    final fade = t <= 804 ? 1.0 : 1 - cssEaseIn.transform((t - 804) / 348);
    for (var i = 0; i < _sparks.length; i++) {
      final radius = (i % 3 == 0 ? 3.5 : 2.5) * shrink;
      final color = _pieces[(f.firstColor + i) % _pieces.length];
      canvas.drawCircle(f.burst + _sparks[i] * out, radius, Paint()..color = color.withValues(alpha: fade));
    }
  }

  @override
  bool shouldRepaint(_EffectsPainter old) => old.mirrored != mirrored || old.bleed != bleed;
}
