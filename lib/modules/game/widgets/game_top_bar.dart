import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/loading/waiting.dart';
import '../../../core/widgets/name_text.dart';
import '../bloc/game_cubit.dart';
import '../models/pending_move.dart';
import 'helper_presentation.dart';
import 'helper_reveal.dart';

/// The game's top bar (Figma `Top Bar`): «خروج» (door), the scoreboard, and
/// «أنهي الجيم» (X).
class GameTopBar extends StatelessWidget {
  const GameTopBar({super.key, required this.onExit, required this.onEnd, this.center});

  /// Get the tapped button (its icon flies into the confirm).
  final ValueChanged<Rect?> onExit;
  final ValueChanged<Rect?> onEnd;

  /// Between the two teams, in place of the star and «VS».
  final Widget? center;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final canAct = context.select((GameCubit c) => c.state.canAct);
    return Row(
      children: [
        Builder(
          builder: (button) => AppIconButton(
            icon: Icon3d.exit,
            tooltip: loc.game_exit,
            small: true,
            onPressed: () => onExit(PopupIconMotion.rectOf(button, iconSize: AppDimens.icon24)),
          ),
        ),
        SizedBox(width: AppDimens.space8),
        Expanded(child: _Scoreboard(center: center)),
        SizedBox(width: AppDimens.space8),
        Builder(
          builder: (button) => AppIconButton(
            icon: Icon3d.close,
            tooltip: loc.game_end,
            small: true,
            onPressed: canAct ? () => onEnd(PopupIconMotion.rectOf(button, iconSize: AppDimens.icon24)) : null,
          ),
        ),
      ],
    );
  }
}

/// The two teams, and [center] between them (Figma `Scoreboard`). The team
/// boxes have a fixed width: a wider screen gives the rest to the middle, and
/// one too narrow for the design shrinks the whole scoreboard.
class _Scoreboard extends StatelessWidget {
  const _Scoreboard({this.center});

  final Widget? center;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: math.max(constraints.maxWidth, AppDimens.scoreboardMinWidth),
          height: AppDimens.scoreboardHeight,
          child: _bar(context),
        ),
      ),
    );
  }

  Widget _bar(BuildContext context) {
    final styles = AppTextStyles.of(context);
    // Not a Container: its border would take room from the team boxes.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        border: Border.all(color: AppColors.borderBrandSoft),
        boxShadow: [
          BoxShadow(
            color: AppColors.softCardShadow,
            offset: Offset(0, AppDimens.space8),
            blurRadius: AppDimens.space12,
          ),
        ],
      ),
      // The team boxes fill the height: 8 from the scoreboard's edge on
      // every side.
      child: Padding(
        padding: EdgeInsets.all(AppDimens.space8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TeamScore(side: TeamSide.a),
            Expanded(
              child: Center(
                child:
                    center ??
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon3D(Icon3d.star, size: AppDimens.icon32),
                        Text(Loc.of(context).game_vs, style: styles.label.copyWith(color: AppColors.textMuted)),
                      ],
                    ),
              ),
            ),
            const _TeamScore(side: TeamSide.b),
          ],
        ),
      ),
    );
  }
}

/// One team on the scoreboard: − score + and its helpers, with its face on
/// the top edge. The team whose turn it is gets its colour, and the face
/// moves into a tag with its name; the other team's helpers are faded.
class _TeamScore extends StatelessWidget {
  const _TeamScore({required this.side});

  final TeamSide side;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final round = state.round!;
        final team = round.team(side);
        final isA = side == TeamSide.a;
        final color = isA ? AppColors.teamA : AppColors.teamB;
        final soft = isA ? AppColors.teamASoft : AppColors.teamBSoft;
        final turn = round.currentTurn == side && !state.isFinished;
        final cubit = context.read<GameCubit>();

        final stepper = Row(
          // «+» on the right and «−» on the left, also in Franco (Figma).
          textDirection: TextDirection.rtl,
          mainAxisSize: MainAxisSize.min,
          children: [
            _RoundButton(
              icon: isA ? Icon3d.plus : Icon3d.plusOrange,
              tooltip: loc.game_score_plus(team.name),
              onTap: state.isFinished || !state.canAct ? null : () => cubit.adjustScore(side, 1),
            ),
            SizedBox(width: AppDimens.space8),
            SizedBox(
              width: AppDimens.scoreBoxWidth,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(
                  label: loc.game_score(team.name, team.score),
                  excludeSemantics: true,
                  // Even leading, no extra space above / below, and half
                  // the buttons' 3D edge lower: the digits sit on the − / +
                  // centre line (digits have no descenders, so they ride high).
                  child: Transform.translate(
                    offset: Offset(0, AppDimens.edge3d / 2),
                    child: Text(
                      '${team.score}',
                      textHeightBehavior: const TextHeightBehavior(
                        applyHeightToFirstAscent: false,
                        applyHeightToLastDescent: false,
                        leadingDistribution: TextLeadingDistribution.even,
                      ),
                      style: styles.score.copyWith(color: AppColors.textPrimary, fontSize: AppDimens.scoreSize),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: AppDimens.space8),
            _RoundButton(
              icon: isA ? Icon3d.minus : Icon3d.minusOrange,
              tooltip: loc.game_score_minus(team.name),
              onTap: state.isFinished || !state.canAct ? null : () => cubit.adjustScore(side, -1),
            ),
          ],
        );
        final chips = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (i, helper) in team.selectedHelpers.indexed) ...[
              if (i > 0) SizedBox(width: AppDimens.space4),
              _HelperChip(side: side, helper: helper, state: state, turn: turn),
            ],
          ],
        );

        return SizedBox(
          width: AppDimens.teamBoxWidth,
          child: Stack(
            clipBehavior: Clip.none,
            // The box takes the scoreboard's height.
            fit: StackFit.expand,
            children: [
              IgnorePointer(
                // In an online room only the owner's buttons work.
                ignoring: !state.canAct,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: turn ? soft : null,
                    borderRadius: BorderRadius.circular(AppDimens.radius16),
                    border: turn ? Border.all(color: color, width: AppDimens.cardBorder) : null,
                  ),
                  child: Padding(
                    // The tag and the face hang over the top: the content is
                    // centred in what is left under them.
                    padding: EdgeInsets.only(
                      left: AppDimens.space8,
                      right: AppDimens.space8,
                      top: AppDimens.teamBoxTopInset,
                    ),
                    child: Align(
                      alignment: isA ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
                      // Only more helpers than the design's three shrink the row.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: isA
                              ? [stepper, SizedBox(width: AppDimens.space8), chips]
                              : [chips, SizedBox(width: AppDimens.space8), stepper],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                // Centred on the top border line.
                top: -(turn ? AppDimens.turnTagHeight : AppDimens.teamFace) / 2,
                start: 0,
                end: 0,
                child: Center(
                  child: turn ? _TurnTag(side: side, name: team.name) : _TeamFace(side: side),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The name of the team whose turn it is, after its face, in its colour.
class _TurnTag extends StatelessWidget {
  const _TurnTag({required this.side, required this.name});

  final TeamSide side;
  final String name;

  @override
  Widget build(BuildContext context) {
    final isA = side == TeamSide.a;
    return Container(
      height: AppDimens.turnTagHeight,
      padding: EdgeInsetsDirectional.only(start: AppDimens.space4, end: AppDimens.space8),
      decoration: BoxDecoration(
        color: isA ? AppColors.teamA : AppColors.teamB,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
        boxShadow: [
          BoxShadow(
            color: isA ? AppColors.actionSecondaryEdge : AppColors.actionAlertEdge,
            offset: Offset(0, AppDimens.edge3d),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _TeamFace(side: side, inTag: true),
          SizedBox(width: AppDimens.space4),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppDimens.turnTagNameWidth),
            child: NameText(
              name,
              textHeightBehavior: const TextHeightBehavior(
                applyHeightToFirstAscent: false,
                applyHeightToLastDescent: false,
              ),
              style: AppTextStyles.of(context).caption.copyWith(color: isA ? AppColors.onTeamA : AppColors.onTeamB),
            ),
          ),
        ],
      ),
    );
  }
}

/// The team's face in its white circle: alone on the box's edge, or smaller
/// [inTag].
class _TeamFace extends StatelessWidget {
  const _TeamFace({required this.side, this.inTag = false});

  final TeamSide side;
  final bool inTag;

  @override
  Widget build(BuildContext context) {
    final size = inTag ? AppDimens.turnTagFace : AppDimens.teamFace;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
      foregroundDecoration: inTag
          ? null
          : BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.borderBrandSoft),
            ),
      child: Icon3D(
        side == TeamSide.a ? Icon3d.team1Avatar : Icon3d.team2Avatar,
        size: inTag ? AppDimens.turnTagFaceIcon : AppDimens.teamFaceIcon,
      ),
    );
  }
}

/// The white round − / + of the scoreboard.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, this.onTap});

  final Icon3d icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: onTap != null,
        label: tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Container(
            width: AppDimens.lifelineChip,
            height: AppDimens.lifelineChip,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
            ),
            child: Opacity(
              opacity: onTap == null ? AppDimens.disabledOpacity : 1,
              child: Icon3D(icon, size: AppDimens.icon16),
            ),
          ),
        ),
      ),
    );
  }
}

/// A team's helper on the scoreboard: faded while it is not the team's
/// [turn], more and with an X once used, yellow while the ambush is armed. On
/// the board, the team whose turn it is arms «الكمين» from here.
class _HelperChip extends StatelessWidget {
  const _HelperChip({required this.side, required this.helper, required this.state, required this.turn});

  final TeamSide side;
  final HelperId helper;
  final GameState state;
  final bool turn;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final round = state.round!;
    final used = round.team(side).usedHelpers.contains(helper);
    final armed = helper == HelperId.ambush && round.pendingAmbush == side;
    final crossed = used && !armed;
    // In an online room only the owner's phone offers it.
    final canArm = state.canAct && helper == HelperId.ambush && round.currentTurn == side && state.canUse(helper);
    final name = helper.localizedName(loc);

    return Semantics(
      button: canArm,
      label: canArm ? loc.game_ambush_arm : (used ? loc.game_helper_used(name) : name),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: canArm
            ? () async {
                final cubit = context.read<GameCubit>();
                if (await confirmHelper(context, side: side, helper: helper)) cubit.armAmbush();
              }
            : null,
        child: Opacity(
          opacity: crossed
              ? AppDimens.helperUsedOpacity
              : turn
              ? 1
              : AppDimens.helperWaitingOpacity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: AppDimens.lifelineChip,
                height: AppDimens.lifelineChip,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: armed ? AppColors.accent : AppColors.surface,
                  shape: BoxShape.circle,
                  // The ambush the team can arm now wears the team's colour.
                  border: canArm
                      ? Border.all(
                          color: side == TeamSide.a ? AppColors.teamA : AppColors.teamB,
                          width: AppDimens.cardBorder,
                        )
                      : null,
                  boxShadow: [
                    BoxShadow(
                      color: armed ? AppColors.actionPrimaryEdge : AppColors.cardEdge,
                      offset: Offset(0, AppDimens.edge3d),
                    ),
                  ],
                ),
                child: Waiting(
                  active: canArm && state.waitsFor(MoveKind.helper, helper),
                  size: AppDimens.icon16,
                  color: AppColors.textBrand,
                  child: Icon3D(helper.icon3dFor(side), size: AppDimens.icon16),
                ),
              ),
              if (crossed)
                PositionedDirectional(
                  start: -AppDimens.helperUsedMarkOverhang,
                  bottom: 0,
                  child: Icon3D(Icon3d.close, size: AppDimens.icon16),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
