import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/gen/loc.dart';
import '../../../../core/navigation/nav.dart';
import '../../../../core/theme/extensions/app_text_styles.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../game/models/game_models.dart';
import '../../../game/widgets/helper_presentation.dart';
import '../../bloc/new_game_cubit.dart';
import 'split_teams_dialog.dart';

/// Step 2 (Figma S02 `Teams & lifelines`): the game name, «قسّملي الفرق»,
/// each team's name and helpers, and «ابدأ اللعب».
class TeamsStep extends StatefulWidget {
  const TeamsStep({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  State<TeamsStep> createState() => _TeamsStepState();
}

class _TeamsStepState extends State<TeamsStep> {
  /// The «قسّم الفرق» dice (it flies into the split popup).
  final _dice = GlobalKey();

  late final TextEditingController _game;
  late final TextEditingController _teamA;
  late final TextEditingController _teamB;

  @override
  void initState() {
    super.initState();
    final state = context.read<NewGameCubit>().state;
    _game = TextEditingController(text: state.gameName);
    _teamA = TextEditingController(text: state.teamAName);
    _teamB = TextEditingController(text: state.teamBName);
  }

  @override
  void dispose() {
    _game.dispose();
    _teamA.dispose();
    _teamB.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<NewGameCubit>();

    return BlocBuilder<NewGameCubit, NewGameState>(
      builder: (context, state) => SingleChildScrollView(
        padding: EdgeInsets.only(bottom: AppDimens.space8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(loc.cg_game_name, style: styles.label),
                SizedBox(width: AppDimens.space12),
                Expanded(
                  child: AppTextField(
                    label: '',
                    icon: Icon3d.edit,
                    small: true,
                    controller: _game,
                    onChanged: cubit.setGameName,
                  ),
                ),
                SizedBox(width: AppDimens.space12),
                AppButton(
                  label: loc.split_teams_title,
                  icon: Icon3d.shuffleTeams,
                  variant: AppButtonVariant.soft,
                  size: AppButtonSize.small,
                  iconKey: _dice,
                  onPressed: () {
                    final dice = _dice.currentContext;
                    final from = dice == null ? null : PopupIconMotion.rectOf(dice);
                    Nav.splitTeams.dialog<bool>(
                      context,
                      args: SplitTeamsParams(cubit: cubit, flyFrom: from),
                      ownMotion: from != null,
                    );
                  },
                ),
              ],
            ),
            SizedBox(height: AppDimens.space16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _TeamPanel(
                      team: TeamSide.a,
                      label: loc.team_a_label,
                      controller: _teamA,
                      onName: cubit.setTeamAName,
                      picked: state.teamAHelpers,
                      state: state,
                    ),
                  ),
                  SizedBox(width: AppDimens.space16),
                  Expanded(
                    child: _TeamPanel(
                      team: TeamSide.b,
                      label: loc.team_b_label,
                      controller: _teamB,
                      onName: cubit.setTeamBName,
                      picked: state.teamBHelpers,
                      state: state,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: AppDimens.space16),
            AppButton(
              label: loc.cg_start,
              icon: Icon3d.newGame,
              expand: true,
              loading: state.start.loading,
              onPressed: state.isFormComplete && !state.start.loading ? widget.onStart : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// One team (Figma `Team · …`): its label beside the name field, then its
/// five helpers. Each team picks 3: all five are active until 3 are picked,
/// then the other two are disabled until one is unpicked.
class _TeamPanel extends StatelessWidget {
  const _TeamPanel({
    required this.team,
    required this.label,
    required this.controller,
    required this.onName,
    required this.picked,
    required this.state,
  });

  final TeamSide team;
  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onName;
  final List<HelperId> picked;
  final NewGameState state;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final config = state.config;
    final isA = team == TeamSide.a;
    final helpers = config?.availableHelpers ?? const <HelperId>[];
    final full = picked.length >= (config?.helpersPerTeam ?? 0);

    return Container(
      padding: EdgeInsets.all(AppDimens.teamCardPadding),
      decoration: BoxDecoration(
        color: isA ? AppColors.teamASoft : AppColors.teamBSoft,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        boxShadow: [
          BoxShadow(color: isA ? AppColors.cardEdge : AppColors.orange100, offset: Offset(0, AppDimens.edge3d)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(label, style: styles.label.copyWith(color: AppColors.textPrimary)),
              SizedBox(width: AppDimens.space12),
              Expanded(
                child: AppTextField(
                  label: '',
                  icon: Icon3d.edit,
                  small: true,
                  controller: controller,
                  onChanged: onName,
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimens.teamCardGap),
          Row(
            children: [
              for (final (i, helper) in helpers.indexed) ...[
                if (i > 0) SizedBox(width: AppDimens.space8),
                Expanded(
                  child: HelperPickTile(
                    helper: helper,
                    team: team,
                    selected: picked.contains(helper),
                    onTap: !picked.contains(helper) && full
                        ? null
                        : () => context.read<NewGameCubit>().toggleHelper(team, helper),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// A helper to pick (Figma `Lifeline Tile`): its 3D icon in the team's
/// colour and its name. Picked = a ring and a check in the team's colour;
/// disabled (the team already has 3) = faded.
class HelperPickTile extends StatelessWidget {
  const HelperPickTile({
    super.key,
    required this.helper,
    required this.team,
    required this.selected,
    this.faded = false,
    this.onTap,
  });

  final HelperId helper;
  final TeamSide team;
  final bool selected;

  /// Not available now, though a tap still does something (says why).
  final bool faded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final loc = Loc.of(context);
    final isA = team == TeamSide.a;
    final color = isA ? AppColors.teamA : AppColors.teamB;
    final soft = isA ? AppColors.borderBrandSoft : AppColors.orange100;
    final disabled = onTap == null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      label: helper.localizedName(loc),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Opacity(
          opacity: disabled || faded ? 0.45 : 1,
          child: Stack(
            // All as wide as their place, whatever the name.
            fit: StackFit.passthrough,
            clipBehavior: Clip.none,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                height: AppDimens.helperTileHeight,
                padding: EdgeInsets.all(AppDimens.space4 / 2),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.helperTileRadius),
                  border: Border.all(
                    color: selected ? color : soft,
                    width: selected ? AppDimens.cardBorder : AppDimens.borderMedium,
                  ),
                  boxShadow: [BoxShadow(color: soft, offset: Offset(0, AppDimens.edge3d))],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon3D(helper.icon3dFor(team), size: AppDimens.icon32),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        helper.tileName(loc),
                        maxLines: 1,
                        style: styles.caption.copyWith(color: AppColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                PositionedDirectional(
                  top: -AppDimens.space4,
                  end: -AppDimens.space4,
                  child: Container(
                    width: AppDimens.helperCheck,
                    height: AppDimens.helperCheck,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: color, width: AppDimens.borderMedium),
                    ),
                    child: Icon3D(isA ? Icon3d.check : Icon3d.checkOrange, size: AppDimens.icon16 - AppDimens.space4),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
