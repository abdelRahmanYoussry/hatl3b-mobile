import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/sound/sound_player.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_images.dart';
import '../../core/widgets/icons/icon_3d.dart';

/// S00 · Splash: the logo bounces in over a purple burst, the 3D icons pop
/// around it and the progress bar fills, then the home opens.
///
/// Laid out on the 844 x 390 Figma frame and scaled to fit the screen; the
/// background (gradient, rays, waves) covers the whole screen. Timings follow
/// the Figma motion (`get_motion_context` on 620:10725).
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  /// The whole intro; the home opens right after.
  static const Duration duration = Duration(milliseconds: 2700);

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: SplashPage.duration);

  @override
  void initState() {
    super.initState();
    _controller.forward().whenComplete(() {
      if (mounted) Nav.home.replaceAll(context);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The music starts with the home, not during the intro.
    return MusicMute(
      child: Scaffold(
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              colors: AppColors.splashGradient,
              stops: AppColors.splashGradientStops,
              radius: .5,
              transform: _ScreenEllipse(),
            ),
          ),
          child: SizedBox.expand(
            child: FittedBox(
              clipBehavior: Clip.none,
              child: SizedBox(
                width: _SplashScene.width,
                height: _SplashScene.height,
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => _SplashScene(ms: _controller.value * SplashPage.duration.inMilliseconds),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Stretches the radial gradient into an ellipse that touches the screen
/// edges (Figma: rx = width / 2, ry = height / 2).
class _ScreenEllipse extends GradientTransform {
  const _ScreenEllipse();

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final side = bounds.shortestSide;
    if (side == 0) return null;
    final c = bounds.center;
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(bounds.width / side, bounds.height / side, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

/// A floating 3D icon: Figma position, size, entry time and lean direction.
typedef _Float = ({Icon3d icon, double left, double top, double size, int start, double lean});

/// A spark: shape, size and where it flies to from the center.
typedef _Spark = ({String asset, double size, Offset to, double spin});

class _SplashScene extends StatelessWidget {
  const _SplashScene({required this.ms});

  static const double width = 844;
  static const double height = 390;

  /// Milliseconds since the start.
  final double ms;

  static const List<_Float> floats = [
    (icon: Icon3d.question, left: 150, top: 70, size: 64, start: 552, lean: 1),
    (icon: Icon3d.crown, left: 640, top: 60, size: 58, start: 630, lean: -1),
    (icon: Icon3d.music, left: 90, top: 230, size: 56, start: 708, lean: 1),
    (icon: Icon3d.trophy, left: 690, top: 215, size: 62, start: 792, lean: -1),
    (icon: Icon3d.celebration, left: 250, top: 20, size: 48, start: 870, lean: 1),
    (icon: Icon3d.energy, left: 570, top: 300, size: 44, start: 948, lean: -1),
    (icon: Icon3d.team1Avatar, left: 30, top: 120, size: 44, start: 1032, lean: 1),
    (icon: Icon3d.team2Avatar, left: 760, top: 120, size: 44, start: 1110, lean: -1),
  ];

  static const List<_Spark> sparks = [
    (asset: AppImages.sparkYellow, size: 16, to: Offset(150, 0), spin: 1),
    (asset: AppImages.sparkWhite, size: 10, to: Offset(155.885, 67.5), spin: -1),
    (asset: AppImages.sparkOrange, size: 10, to: Offset(105, 136.399), spin: 1),
    (asset: AppImages.sparkYellow, size: 16, to: Offset(0, 112.5), spin: -1),
    (asset: AppImages.sparkWhite, size: 10, to: Offset(-90, 116.913), spin: 1),
    (asset: AppImages.sparkOrange, size: 10, to: Offset(-181.865, 78.75), spin: -1),
    (asset: AppImages.sparkYellow, size: 16, to: Offset(-150, 0), spin: 1),
    (asset: AppImages.sparkWhite, size: 10, to: Offset(-155.885, -67.5), spin: -1),
    (asset: AppImages.sparkOrange, size: 10, to: Offset(-105, -136.399), spin: 1),
    (asset: AppImages.sparkYellow, size: 16, to: Offset(0, -112.5), spin: -1),
    (asset: AppImages.sparkWhite, size: 10, to: Offset(90, -116.913), spin: 1),
    (asset: AppImages.sparkOrange, size: 10, to: Offset(181.865, -78.75), spin: -1),
  ];

  static const double _deg = math.pi / 180;

  /// Progress of [ms] between [from] and [to] (0..1) through [curve].
  double _t(double from, double to, [Curve curve = Curves.linear]) {
    if (ms <= from) return 0;
    if (ms >= to) return 1;
    return curve.transform((ms - from) / (to - from));
  }

  /// Keyframes: (time, value) pairs, each segment eased with [curve].
  double _keys(List<(double, double)> keys, [Curve curve = Curves.easeInOut]) {
    if (ms <= keys.first.$1) return keys.first.$2;
    for (var i = 1; i < keys.length; i++) {
      final (t0, v0) = keys[i - 1];
      final (t1, v1) = keys[i];
      if (ms <= t1) return v0 + (v1 - v0) * _t(t0, t1, curve);
    }
    return keys.last.$2;
  }

  @override
  Widget build(BuildContext context) {
    final text = AppTextStyles.of(context).label.copyWith(color: AppColors.textOnBrandSoft);
    const center = Offset(422, 180);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Rays: fade in, grow from 0.6 and turn 30°.
        _place(
          left: -128,
          top: -355,
          width: 1100,
          height: 1100,
          child: Opacity(
            opacity: _t(0, 500, Curves.easeOut),
            child: Transform.rotate(
              angle: 30 * _deg * _t(0, 3000, Curves.easeOut),
              child: Transform.scale(
                scale: .6 + .4 * _t(0, 800, Curves.easeOut),
                child: SvgPicture.asset(AppImages.splashSunburst, fit: BoxFit.fill),
              ),
            ),
          ),
        ),
        // Glow behind the logo: pops to 1.35, settles, breathes once.
        _place(
          left: 242,
          top: 5,
          width: 360,
          height: 360,
          child: Opacity(
            opacity: _t(100, 400, Curves.easeOut),
            child: Transform.scale(
              scale: _keys([(100, .3), (450, 1.35), (1000, 1), (1800, 1.08), (2600, 1)]),
              child: SvgPicture.asset(AppImages.splashGlow),
            ),
          ),
        ),
        // Waves rise from below.
        _place(
          left: -228,
          top: 300 + 120 * (1 - _t(0, 600, Curves.easeOutBack)),
          width: 1300,
          height: 260,
          child: SvgPicture.asset(AppImages.splashWave, fit: BoxFit.fill),
        ),
        _place(
          left: -288,
          top: 316 + 120 * (1 - _t(80, 700, Curves.easeOutBack)),
          width: 900,
          height: 200,
          child: SvgPicture.asset(AppImages.splashWaveLight, fit: BoxFit.fill),
        ),
        for (final f in floats) _float(f),
        for (final s in sparks) _spark(s, center),
        // Logo: bounces in tilted, settles, then a small lift.
        _place(
          left: 281.3,
          top: 67 + _keys([(1000, 0), (1700, -6), (2400, 0)]),
          width: 281.4,
          height: 210,
          child: Opacity(
            opacity: _t(200, 300, Curves.easeOut),
            child: Transform.rotate(
              angle: _deg * _keys([(200, 14), (480, -4), (950, 0), (1600, 2), (2400, 0)]),
              child: Transform.scale(
                scale: _keys([(200, 0), (480, 1.22), (620, .93), (950, 1), (1700, 1.04), (2400, 1)]),
                child: Image.asset(AppImages.logo, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
        // Progress bar.
        Positioned(
          left: 332,
          top: 318,
          child: Opacity(
            opacity: _t(600, 800, Curves.easeOut),
            child: Stack(
              children: [
                Container(width: 180, height: 8, decoration: _bar(AppColors.progressTrack)),
                Container(
                  width: _keys([(700, 8), (1300, 70), (1700, 110), (2450, 180)]),
                  height: 8,
                  decoration: _bar(AppColors.accent),
                ),
              ],
            ),
          ),
        ),
        // «بنجهّز الملعب…»
        Positioned(
          left: 0,
          right: 0,
          top: 334 + 8 * (1 - _t(750, 1000, Curves.easeOutBack)),
          child: Opacity(
            opacity: _t(750, 950, Curves.easeOut),
            child: Text(Loc.of(context).splash_loading, style: text, textAlign: TextAlign.center),
          ),
        ),
      ],
    );
  }

  static BoxDecoration _bar(Color color) =>
      BoxDecoration(color: color, borderRadius: const BorderRadius.all(Radius.circular(4)));

  Widget _place({
    required double left,
    required double top,
    required double width,
    required double height,
    required Widget child,
  }) => Positioned(left: left, top: top, width: width, height: height, child: child);

  /// Pops in with a spring and a lean, then floats up 10px and back to 2px.
  Widget _float(_Float f) {
    final s = f.start.toDouble();
    return _place(
      left: f.left,
      top: f.top + _keys([(s + 500, 0), (s + 1100, -10), (2700, -2)]),
      width: f.size,
      height: f.size,
      child: Opacity(
        opacity: _t(s, s + 150, Curves.easeOut),
        child: Transform.rotate(
          angle: f.lean * _deg * _keys([(s, 30), (s + 500, 0), (s + 1100, -6), (2700, 4)]),
          child: Transform.scale(
            scale: _t(s, s + 500, Curves.easeOutBack),
            child: Icon3D(f.icon, size: f.size),
          ),
        ),
      ),
    );
  }

  /// Bursts out of the logo center, spins half a turn and fades.
  Widget _spark(_Spark s, Offset center) {
    final fly = _t(480, 1280, Curves.easeOut);
    final visible = ms >= 492 && ms < 1380;
    return _place(
      left: center.dx - s.size / 2 + s.to.dx * fly,
      top: center.dy - s.size / 2 + s.to.dy * fly,
      width: s.size,
      height: s.size,
      child: Opacity(
        opacity: visible ? 1 - _t(1032, 1380, Curves.easeIn) : 0,
        child: Transform.rotate(
          angle: s.spin * math.pi * _t(480, 1380, Curves.easeOut),
          child: SvgPicture.asset(s.asset),
        ),
      ),
    );
  }
}
