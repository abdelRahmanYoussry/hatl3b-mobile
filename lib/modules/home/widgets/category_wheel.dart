import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/localization/app_locales.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/theme/tokens/app_images.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../content/models/home_category.dart';
import 'category_art.dart';

/// The home stage (Figma `Showcase A` + `Category Wheel`): a light beam, a
/// round stage and five fanned category cards.
///
/// Drag sideways to turn the wheel; tap a side card to bring it to the front,
/// and the front card to play it ([onOpen]).
/// Laid out on the 420 x 320 Figma box; the parent scales it to fit.
class CategoryWheel extends StatefulWidget {
  const CategoryWheel({super.key, required this.categories, this.showNewBadge = false, this.ribbon, this.onOpen});

  static const Size designSize = Size(420, 320);

  final List<HomeCategory> categories;

  /// Shows the «فئات جديدة» ribbon over the front card.
  final bool showNewBadge;

  /// Another text for the ribbon (the free-game gate: «أول جيم مجاني»).
  final String? ribbon;

  /// The front card was tapped (the home starts a new game with it).
  final ValueChanged<HomeCategory>? onOpen;

  @override
  State<CategoryWheel> createState() => _CategoryWheelState();
}

/// One place in the fan: card center (Figma, Arabic layout), scale and tilt.
typedef _Slot = ({Offset center, double scale, double degrees});

class _CategoryWheelState extends State<CategoryWheel> with TickerProviderStateMixin {
  /// Front, then the slots towards the next cards (left in Arabic), then the
  /// slots towards the previous ones (right).
  static const _Slot front = (center: Offset(205.13, 162.75), scale: 1, degrees: 3);
  static const List<_Slot> nextSide = [
    (center: Offset(116.98, 169.7), scale: .743, degrees: -10),
    (center: Offset(58.86, 191.07), scale: .6, degrees: -18),
  ];
  static const List<_Slot> previousSide = [
    (center: Offset(301.45, 169.76), scale: .743, degrees: 10),
    (center: Offset(357.04, 193.03), scale: .6, degrees: 18),
  ];

  /// Figma: two legs of 220 ms, ease in-out.
  static const Duration moveDuration = Duration(milliseconds: 440);

  late final AnimationController _move = AnimationController(vsync: this, duration: moveDuration);
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  double _from = 0;
  double _to = 0;
  double _dragDx = 0;

  double get _pos => _from + (_to - _from) * Curves.easeInOut.transform(_move.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _move.dispose();
    _float.dispose();
    super.dispose();
  }

  /// Turns the wheel by [steps] cards (positive = the next cards come forward).
  void _turn(int steps) {
    if (steps == 0 || widget.categories.length < 2) return;
    _from = _pos;
    _to = _to.roundToDouble() + steps;
    _move.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final count = widget.categories.length;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _dragDx = 0,
      onHorizontalDragUpdate: (d) => _dragDx += d.delta.dx,
      onHorizontalDragEnd: (d) {
        final dx = _dragDx + d.velocity.pixelsPerSecond.dx / 10;
        if (dx.abs() < 12) return;
        // The cards follow the finger: dragging towards the next cards' side
        // pulls the following ones to the front.
        final towardsPrevious = rtl ? dx > 0 : dx < 0;
        _turn(towardsPrevious ? 1 : -1);
      },
      child: SizedBox.fromSize(
        size: CategoryWheel.designSize,
        child: AnimatedBuilder(
          animation: Listenable.merge([_move, _float]),
          builder: (context, _) {
            final cards = <(double, Widget)>[];
            if (count > 0) {
              final pos = _pos;
              for (var i = 0; i < count; i++) {
                final r = _wrap(i - pos, count);
                if (r.abs() >= 3) continue;
                cards.add((r.abs(), _card(i, r, rtl)));
              }
              // Far cards first, the front card on top.
              cards.sort((a, b) => b.$1.compareTo(a.$1));
            }
            return Stack(
              clipBehavior: Clip.none,
              children: [
                const _Stage(),
                for (final c in cards) c.$2,
                if (widget.ribbon != null || widget.showNewBadge)
                  _NewRibbon(rtl: rtl, label: widget.ribbon ?? Loc.of(context).home_new_categories),
                _place(
                  rtl,
                  left: 262,
                  top: 43.35,
                  size: const Size.square(37.95),
                  child: const Icon3D(Icon3d.star, size: 37.95),
                ),
                // In the same box as the star and the cards (Figma: the banner's
                // (365.48, 35) less the showcase's (12, 19)), so the two keep
                // their gap on every screen.
                _place(
                  rtl,
                  left: 353.48,
                  top: 16,
                  size: const Size.square(72.73),
                  child: const Icon3D(Icon3d.question, size: 72.73),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// [i] - pos folded into -count/2 .. count/2, so the wheel loops.
  static double _wrap(double r, int count) {
    if (count < 2) return r;
    final half = count / 2;
    var v = (r + half) % count;
    if (v < 0) v += count;
    return v - half;
  }

  /// The slot at fractional place [r] (0 = front, + = next side).
  static _Slot _slotAt(double r) {
    final side = r >= 0 ? nextSide : previousSide;
    final d = r.abs();
    final slots = [front, ...side];
    if (d >= 2) {
      // Past the last slot: keep moving out the same way (it fades away).
      final a = slots[1];
      final b = slots[2];
      final t = d - 1;
      return (
        center: Offset.lerp(a.center, b.center, t)!,
        scale: a.scale + (b.scale - a.scale) * t,
        degrees: a.degrees + (b.degrees - a.degrees) * t,
      );
    }
    final a = slots[d.floor()];
    final b = slots[d.floor() + 1];
    final t = d - d.floor();
    return (
      center: Offset.lerp(a.center, b.center, t)!,
      scale: a.scale + (b.scale - a.scale) * t,
      degrees: a.degrees + (b.degrees - a.degrees) * t,
    );
  }

  Widget _card(int index, double r, bool rtl) {
    final slot = _slotAt(r);
    final bob = MediaQuery.disableAnimationsOf(context)
        ? 0.0
        : 4 * math.sin(2 * math.pi * (_float.value + index * .23));
    final x = rtl ? slot.center.dx : CategoryWheel.designSize.width - slot.center.dx;
    final degrees = rtl ? slot.degrees : -slot.degrees;
    const size = ShowcaseCard.designSize;
    final steps = r.round();
    final category = widget.categories[index];
    final onOpen = widget.onOpen;
    return Positioned(
      left: x - size.width / 2,
      top: slot.center.dy - size.height / 2 + bob,
      width: size.width,
      height: size.height,
      child: Opacity(
        opacity: (3 - r.abs()).clamp(0.0, 1.0),
        child: Transform.rotate(
          angle: degrees * math.pi / 180,
          child: Transform.scale(
            scale: slot.scale,
            child: GestureDetector(
              onTap: steps != 0 ? () => _turn(steps) : (onOpen == null ? null : () => onOpen(category)),
              child: ShowcaseCard(category: category, index: index),
            ),
          ),
        ),
      ),
    );
  }
}

/// Places a child given in Figma (Arabic) coordinates, mirrored in Franco.
Widget _place(bool rtl, {required double left, required double top, required Size size, required Widget child}) =>
    Positioned(
      left: rtl ? left : CategoryWheel.designSize.width - left - size.width,
      top: top,
      width: size.width,
      height: size.height,
      child: child,
    );

/// The light beam and the round stage under the cards.
class _Stage extends StatelessWidget {
  const _Stage();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 88.76,
          top: 60,
          width: 242.49,
          height: 240,
          child: Transform.rotate(angle: math.pi, child: SvgPicture.asset(AppImages.homeStageBeam)),
        ),
        // The yellow rim under the stage (a drop shadow in Figma).
        const Positioned(
          left: 50,
          top: 258,
          width: 320,
          height: 56,
          child: DecoratedBox(
            decoration: ShapeDecoration(color: AppColors.yellow500, shape: OvalBorder()),
          ),
        ),
        Positioned(left: 50, top: 252, width: 320, height: 62, child: SvgPicture.asset(AppImages.homeStage)),
      ],
    );
  }
}

/// «فئات جديدة»: a tilted yellow pill over the front card.
class _NewRibbon extends StatelessWidget {
  const _NewRibbon({required this.rtl, required this.label});

  final bool rtl;
  final String label;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).label
        .copyWith(fontSize: 14, height: 20 / 14, color: AppColors.textOnYellow);
    // Figma: centered at (213.4, 58.2), turned -6°.
    final cx = rtl ? 213.4 : CategoryWheel.designSize.width - 213.4;
    return Positioned(
      left: cx - 100,
      top: 58.2 - 17.5,
      width: 200,
      height: 35,
      child: Center(
        child: Transform.rotate(
          angle: (rtl ? -6 : 6) * math.pi / 180,
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: const BoxDecoration(
              color: AppColors.actionPrimary,
              borderRadius: BorderRadius.all(Radius.circular(AppDimens.radiusFull)),
              boxShadow: [BoxShadow(color: AppColors.actionPrimaryEdge, offset: Offset(0, 3))],
            ),
            child: Text(label, style: style),
          ),
        ),
      ),
    );
  }
}

/// A category "playing card" (Figma `Showcase Card`): coloured art with the
/// category image on a light burst, a white frame, the name and a 3D edge.
/// Drawn at the front-card size; the wheel scales it for the other slots.
class ShowcaseCard extends StatelessWidget {
  const ShowcaseCard({super.key, required this.category, required this.index});

  static const Size designSize = Size(140, 182.42);

  final HomeCategory category;

  /// Picks the colours (and the fallback icon) in turn.
  final int index;

  @override
  Widget build(BuildContext context) {
    final (top, bottom, edge) = AppColors.showcasePalettes[index % AppColors.showcasePalettes.length];
    final franco = Localizations.localeOf(context).isFranco;
    final name = category.name.pick(franco: franco);
    final style = AppTextStyles.of(context).button.copyWith(fontSize: 16.97, height: 1.5, color: AppColors.textPrimary);

    return Container(
      padding: const EdgeInsets.all(8.49),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.all(Radius.circular(21.21)),
        boxShadow: [
          const BoxShadow(color: AppColors.showcaseCardShadow, offset: Offset(0, 12.73), blurRadius: 21.21),
          BoxShadow(color: edge, offset: const Offset(0, 6.36)),
        ],
      ),
      // The art fills the card's width (Figma: 8 around it), whatever the
      // icon's size.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(12.73)),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [top, bottom],
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: -44.55,
                      top: -50.91,
                      width: 212.12,
                      height: 212.12,
                      child: SvgPicture.asset(AppImages.homeCardBurst),
                    ),
                    CategoryArt(imageUrl: category.imageUrl, index: index, size: 84.85),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8.49),
          Text(name, style: style, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
