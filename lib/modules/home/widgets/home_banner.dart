import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/theme/tokens/app_images.dart';
import '../../../core/widgets/icons/icon_3d.dart';

/// How much decor a [HomeBanner] shows.
enum BannerDecor {
  /// The home: 3D question and crown, sparks and dots.
  home,

  /// The account pages: only a white spark and two dots (Figma `Stage`).
  plain,

  /// [plain] with the two yellow sparks (birthday, forgot password).
  sparks,
}

/// The purple home card (Figma `Home Banner`): radial glow, a slowly turning
/// sunburst, waves and floating 3D decor, with a 3D edge. [child] goes on top.
/// The account pages use it too, with less [decor].
class HomeBanner extends StatefulWidget {
  const HomeBanner({super.key, required this.child, this.decor = BannerDecor.home});

  /// Figma size; the decor is laid out on it and scaled to the real height.
  static const Size designSize = Size(812, 358);

  final Widget child;
  final BannerDecor decor;

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 60));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _spin.stop();
    } else if (!_spin.isAnimating) {
      _spin.repeat();
    }
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.radius24);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [BoxShadow(color: AppColors.actionSecondaryEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: LayoutBuilder(
          builder: (context, box) {
            final size = box.biggest;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  // Figma: centered at x 135 of 812 (behind the cards), an
                  // ellipse 451 x 112 wide.
                  center: const AlignmentDirectional(.667, 0),
                  radius: 111.87 / HomeBanner.designSize.height,
                  colors: AppColors.homeBannerGradient,
                  stops: AppColors.homeBannerGradientStops,
                  transform: _StretchX(
                    center: const AlignmentDirectional(.667, 0),
                    factor: (451.11 / HomeBanner.designSize.width * size.width) /
                        (111.87 / HomeBanner.designSize.height * size.height),
                  ),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Decor(size: size, spin: _spin, decor: widget.decor),
                  widget.child,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Widens a radial gradient around its own center into an ellipse.
class _StretchX extends GradientTransform {
  const _StretchX({required this.center, required this.factor});

  final AlignmentGeometry center;
  final double factor;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final c = center.resolve(textDirection).withinRect(bounds);
    return Matrix4.identity()
      ..translateByDouble(c.dx, c.dy, 0, 1)
      ..scaleByDouble(factor, 1, 1, 1)
      ..translateByDouble(-c.dx, -c.dy, 0, 1);
  }
}

/// The background pieces, in Figma coordinates scaled by the banner height
/// and mirrored in Franco.
class _Decor extends StatelessWidget {
  const _Decor({required this.size, required this.spin, required this.decor});

  final Size size;
  final Animation<double> spin;
  final BannerDecor decor;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final k = size.height / HomeBanner.designSize.height;

    Widget at(double left, double top, double w, double h, Widget child) => Positioned(
          left: rtl ? left * k : size.width - (left + w) * k,
          top: top * k,
          width: w * k,
          height: h * k,
          child: child,
        );
    Widget dot(Color color) => DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle));

    return IgnorePointer(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          at(150, -340, 900, 900, RotationTransition(turns: spin, child: SvgPicture.asset(AppImages.homeSunburst))),
          at(-240, 276, 1300, 260, SvgPicture.asset(AppImages.homeWave, fit: BoxFit.fill)),
          at(-300, 288, 900, 200, SvgPicture.asset(AppImages.homeWaveLight, fit: BoxFit.fill)),
          if (decor == BannerDecor.home) ...[
            at(365.48, 35, 72.73, 72.73, Icon3D(Icon3d.question, size: 72.73 * k)),
            at(-3.64, 260, 66.42, 66.42, Icon3D(Icon3d.crown, size: 66.42 * k)),
          ],
          if (decor != BannerDecor.plain) at(150, 39, 18, 18, SvgPicture.asset(AppImages.sparkYellow)),
          at(520, 288, 14, 14, SvgPicture.asset(AppImages.sparkWhite)),
          if (decor != BannerDecor.plain) at(250, 308, 12, 12, SvgPicture.asset(AppImages.sparkYellow)),
          at(110, 109, 8, 8, dot(AppColors.orange500)),
          at(340, 139, 6, 6, dot(AppColors.yellow500)),
        ],
      ),
    );
  }
}

/// Top start of the home: «سجّل دخول» for guests, the first name when signed
/// in (Figma `Profile Chip`).
class ProfileChip extends StatelessWidget {
  const ProfileChip({super.key, required this.label, required this.signedIn, required this.onPressed});

  final String label;
  final bool signedIn;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).label.copyWith(color: AppColors.textOnBrand);
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          height: AppDimens.pill40,
          padding: EdgeInsetsDirectional.only(start: AppDimens.space8, end: AppDimens.space12),
          decoration: BoxDecoration(
            color: AppColors.onBrandTint,
            borderRadius: BorderRadius.circular(AppDimens.radius12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppDimens.icon24,
                height: AppDimens.icon24,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radius8),
                ),
                child: Icon3D(signedIn ? Icon3d.team1Avatar : Icon3d.profile, size: AppDimens.icon24),
              ),
              SizedBox(width: AppDimens.space8),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: AppDimens.chipTextMaxWidth),
                child: Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The logo as the home shows it: turned 4°.
class HomeLogo extends StatelessWidget {
  const HomeLogo({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: directionalAngle(context, 4),
        child: Image.asset(AppImages.logo, width: width, fit: BoxFit.contain),
      );
}

/// Turns a Figma (Arabic) angle in degrees for the current direction.
double directionalAngle(BuildContext context, double degrees) =>
    (Directionality.of(context) == TextDirection.rtl ? degrees : -degrees) * math.pi / 180;
