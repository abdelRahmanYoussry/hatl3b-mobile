import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/theme/tokens/app_images.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../bloc/game_cubit.dart';
import 'celebration_loop.dart';

/// The end of the game (Figma S06 `Winner` / `Draw`): rays on the dark
/// stage, the winner's card, and «الرئيسية» / «العب تاني».
class ResultView extends StatelessWidget {
  const ResultView({super.key, required this.round, required this.onHome, required this.onPlayAgain});

  final Round round;
  final VoidCallback onHome;

  /// `null` hides «العب تاني».
  final VoidCallback? onPlayAgain;

  /// The Figma frame the scene is laid out on.
  static const frame = Size(844, 390);

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final a = round.teamA;
    final b = round.teamB;
    final draw = a.score == b.score;
    final winner = a.score > b.score ? a : b;
    final loser = identical(winner, a) ? b : a;
    final onDark = AppColors.textOnBrand;

    final card = Transform.rotate(
      // Tilted as in the Figma RTL frame, mirrored in Franco.
      angle: Directionality.of(context) == TextDirection.rtl ? 0.06 : -0.06,
      child: Container(
        width: 250,
        padding: const EdgeInsets.fromLTRB(16, 40, 16, 20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.accent, width: 4),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (draw)
                  const Icon3D(Icon3d.draw, size: 40)
                else
                  Icon3D(winner.side == TeamSide.a ? Icon3d.team1Avatar : Icon3d.team2Avatar, size: 40),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    draw ? loc.result_both : winner.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: styles.h2,
                  ),
                ),
              ],
            ),
            Text(
              '${winner.score}',
              style: styles.display.copyWith(color: AppColors.textBrand, fontSize: 40, fontWeight: FontWeight.w800),
            ),
            Text(loc.points_unit, style: styles.body.copyWith(color: AppColors.textMuted)),
          ],
        ),
      ),
    );

    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CelebrationClock(
      builder: (context, clock) => ColoredBox(
        color: AppColors.resultBackground,
        child: LayoutBuilder(
          builder: (context, box) {
            // The frame keeps its scale in the safe area, and the stage around
            // it grows to the whole screen, so the rays, the shade and the rain
            // reach every edge on any screen shape.
            final screen = box.biggest;
            final pad = MediaQuery.paddingOf(context);
            final safe = pad.deflateSize(screen);
            final scale = math.min(safe.width / frame.width, safe.height / frame.height);
            final left = (pad.left + (safe.width - frame.width * scale) / 2) / scale;
            final top = (pad.top + (safe.height - frame.height * scale) / 2) / scale;
            final stage = screen / scale;
            final bleed = EdgeInsets.fromLTRB(
              left,
              top,
              stage.width - left - frame.width,
              stage.height - top - frame.height,
            );
            final bleedStart = rtl ? bleed.right : bleed.left;
            return FittedBox(
              child: SizedBox.fromSize(
                size: stage,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: bleed.left,
                      top: bleed.top,
                      width: frame.width,
                      height: frame.height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: -400,
                            top: -435,
                            width: 1300,
                            height: 1300,
                            child: CelebrationSway(
                              clock: clock,
                              turn: CelebrationTracks.rays,
                              child: SvgPicture.asset(AppImages.resultRays),
                            ),
                          ),
                          // The glow behind the card.
                          PositionedDirectional(
                            end: -5,
                            top: -40,
                            width: 500,
                            height: 500,
                            child: CelebrationSway(
                              clock: clock,
                              scale: CelebrationTracks.glow,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    colors: [AppColors.resultGlow, AppColors.resultGlow.withValues(alpha: 0)],
                                    stops: const [0, 0.8],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Figma `FX · Fireworks` and `FX · Rain`, under the shade.
                          Positioned.fill(
                            child: CelebrationEffects(clock: clock, mirrored: !rtl, bleed: bleed),
                          ),
                          PositionedDirectional(
                            start: -bleedStart,
                            top: -bleed.top,
                            bottom: -bleed.bottom,
                            width: 470 + bleedStart,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.centerStart,
                                  end: AlignmentDirectional.centerEnd,
                                  colors: [AppColors.resultShade, AppColors.resultShade.withValues(alpha: 0)],
                                ),
                              ),
                            ),
                          ),
                          // The card side (the end side, as in the Figma RTL frame).
                          PositionedDirectional(
                            end: 45,
                            top: 0,
                            bottom: 0,
                            width: 400,
                            child: Center(
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.topCenter,
                                children: [
                                  Padding(padding: const EdgeInsets.only(top: 48), child: card),
                                  CelebrationSway(
                                    clock: clock,
                                    turn: CelebrationTracks.crownTurn,
                                    rise: CelebrationTracks.crownRise,
                                    child: Icon3D(draw ? Icon3d.draw : Icon3d.crown, size: 96),
                                  ),
                                  PositionedDirectional(
                                    start: -36,
                                    bottom: -40,
                                    child: CelebrationSway(
                                      clock: clock,
                                      turn: CelebrationTracks.trophy,
                                      child: const Icon3D(Icon3d.trophy, size: 88),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    end: -60,
                                    top: -20,
                                    child: CelebrationSway(
                                      clock: clock,
                                      scale: CelebrationTracks.star,
                                      child: const Icon3D(Icon3d.star, size: 28),
                                    ),
                                  ),
                                  PositionedDirectional(
                                    start: -40,
                                    top: -64,
                                    child: CelebrationSway(
                                      clock: clock,
                                      turn: CelebrationTracks.popper,
                                      child: const Icon3D(Icon3d.celebration, size: 64),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            start: 40,
                            top: 92,
                            width: 470,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  draw ? loc.result_draw_label : loc.result_winner,
                                  style: styles.h3.copyWith(color: onDark),
                                ),
                                Text(
                                  draw ? loc.result_draw_title : winner.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: styles.display.copyWith(
                                    color: AppColors.accent,
                                    fontSize: 40,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  draw
                                      ? loc.result_draw_body(a.score)
                                      : loc.result_win_body(winner.score, winner.score - loser.score),
                                  style: styles.bodyL.copyWith(color: onDark),
                                ),
                                const SizedBox(height: 32),
                                // The buttons are sized for the screen, and the scene is scaled
                                // again, so on a tablet they shrink to fit the column.
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppButton(
                                        label: loc.home,
                                        icon: Icon3d.home,
                                        size: AppButtonSize.medium,
                                        onPressed: onHome,
                                      ),
                                      if (onPlayAgain != null) ...[
                                        SizedBox(width: AppDimens.space12),
                                        AppButton(
                                          label: loc.play_again,
                                          icon: Icon3d.playAgain,
                                          variant: AppButtonVariant.soft,
                                          size: AppButtonSize.medium,
                                          onPressed: onPlayAgain,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
