import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/sound/sound_player.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/extensions/app_text_styles.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_icon_button.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../game/models/game_models.dart';
import '../../bloc/new_game_cubit.dart';

class SplitTeamsParams {
  const SplitTeamsParams({required this.cubit, this.flyFrom});

  final NewGameCubit cubit;

  /// The «قسّم الفرق» dice: it flies into the header (Figma `Dice roll`).
  final Rect? flyFrom;
}

/// «قسّملي الفرق» (Figma S02 `Split teams`): the number of players and their
/// names, then the random split with «اتفقنا» or «قسّم تاني». Pops `true`
/// when the players agree.
class SplitTeamsDialog extends StatefulWidget {
  const SplitTeamsDialog({super.key, this.iconKey, this.hideIcon = false});

  /// For the dice flying in: where it lands, and the header dice hidden
  /// until it does.
  final GlobalKey? iconKey;
  final bool hideIcon;

  @override
  State<SplitTeamsDialog> createState() => _SplitTeamsDialogState();
}

class _SplitTeamsDialogState extends State<SplitTeamsDialog> {
  final _names = <TextEditingController>[];
  bool _split = false;

  /// Every split rolls the dice on «قسّم تاني» (Figma `Dice roll` 3, 4).
  int _rolls = 0;

  @override
  void initState() {
    super.initState();
    _syncNames(context.read<NewGameCubit>().state.splitPlayerNames);
  }

  /// One controller per player, keeping what was typed.
  void _syncNames(List<String> names) {
    while (_names.length > names.length) {
      _names.removeLast().dispose();
    }
    for (var i = _names.length; i < names.length; i++) {
      _names.add(TextEditingController(text: names[i]));
    }
  }

  @override
  void dispose() {
    for (final c in _names) {
      c.dispose();
    }
    super.dispose();
  }

  void _splitNow() {
    SoundPlayer.playEffect(SoundEffect.shuffle);
    context.read<NewGameCubit>().splitTeams();
    setState(() {
      _split = true;
      _rolls++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: BorderSide(color: AppColors.focus, width: AppDimens.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.splitDialogWidth),
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: AppDimens.splitAvatar,
                    height: AppDimens.splitAvatar,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
                    child: Opacity(
                      key: widget.iconKey,
                      opacity: widget.hideIcon ? 0 : 1,
                      child: Icon3D(Icon3d.shuffleTeams, size: AppDimens.icon32),
                    ),
                  ),
                  SizedBox(width: AppDimens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(loc.split_teams_title, style: styles.h3),
                        Text(loc.split_body, style: styles.caption.copyWith(color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: loc.close,
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: Icon3D(Icon3d.close, size: AppDimens.icon32),
                  ),
                ],
              ),
              Divider(height: AppDimens.space24, color: AppColors.border),
              Flexible(
                child: SingleChildScrollView(
                  child: BlocBuilder<NewGameCubit, NewGameState>(
                    builder: (context, state) => _split ? _result(context, state) : _form(context, state),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _form(BuildContext context, NewGameState state) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<NewGameCubit>();
    final config = state.config;
    final count = state.splitPlayerCount;
    _syncNames(state.splitPlayerNames);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(loc.players_count_label, style: styles.label)),
            AppIconButton(
              icon: Icon3d.plus,
              tooltip: loc.increase,
              small: true,
              onPressed: config != null && count < config.splitPlayersMax
                  ? () => cubit.setSplitPlayerCount(count + 1)
                  : null,
            ),
            SizedBox(
              width: AppDimens.buttonM,
              child: Text('$count', textAlign: TextAlign.center, style: styles.h2),
            ),
            AppIconButton(
              icon: Icon3d.minus,
              tooltip: loc.decrease,
              small: true,
              onPressed: config != null && count > config.splitPlayersMin
                  ? () => cubit.setSplitPlayerCount(count - 1)
                  : null,
            ),
          ],
        ),
        SizedBox(height: AppDimens.space12),
        Text(loc.split_names, style: styles.label),
        SizedBox(height: AppDimens.space8),
        LayoutBuilder(
          builder: (context, box) {
            const perRow = 4;
            final gap = AppDimens.space8;
            final width = (box.maxWidth - gap * (perRow - 1)) / perRow;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (var i = 0; i < count; i++)
                  SizedBox(
                    width: width,
                    child: AppTextField(
                      key: ValueKey('player-$i'),
                      label: '',
                      hint: loc.split_player(i + 1),
                      small: true,
                      controller: _names[i],
                      textInputAction: i == count - 1 ? TextInputAction.done : TextInputAction.next,
                      onChanged: (value) => cubit.setSplitPlayerName(i, value),
                    ),
                  ),
              ],
            );
          },
        ),
        SizedBox(height: AppDimens.space16),
        AppButton(
          label: loc.split_action,
          icon: Icon3d.shuffleTeams,
          // Yellow once every player is named; until then the light purple
          // face stays with a faded label and does nothing.
          variant: state.canSplit ? AppButtonVariant.primary : AppButtonVariant.soft,
          keepFaceWhenDisabled: true,
          size: AppButtonSize.medium,
          expand: true,
          onPressed: state.canSplit ? _splitNow : null,
        ),
        if (!state.canSplit) ...[
          SizedBox(height: AppDimens.space4),
          Text(
            loc.split_need_all_names,
            textAlign: TextAlign.center,
            style: styles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ],
    );
  }

  Widget _result(BuildContext context, NewGameState state) {
    final loc = Loc.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _TeamBox(
                  name: state.teamAName,
                  players: state.teamAPlayers,
                  icon: Icon3d.team1Avatar,
                  color: AppColors.teamA,
                  soft: AppColors.teamASoft,
                ),
              ),
              SizedBox(width: AppDimens.space12),
              Expanded(
                child: _TeamBox(
                  name: state.teamBName,
                  players: state.teamBPlayers,
                  icon: Icon3d.team2Avatar,
                  color: AppColors.teamB,
                  soft: AppColors.teamBSoft,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppDimens.space16),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: loc.split_agree,
                icon: Icon3d.check,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
            SizedBox(width: AppDimens.space12),
            Expanded(
              child: AppButton(
                label: loc.split_again,
                icon: Icon3d.shuffleTeams,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.medium,
                expand: true,
                iconShake: _rolls,
                onPressed: _splitNow,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One team of the split (Figma `Split teams — Result`).
class _TeamBox extends StatelessWidget {
  const _TeamBox({
    required this.name,
    required this.players,
    required this.icon,
    required this.color,
    required this.soft,
  });

  final String name;
  final List<Player> players;
  final Icon3d icon;
  final Color color;
  final Color soft;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Container(
      padding: EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(AppDimens.radius16),
        border: Border.all(color: color, width: AppDimens.borderMedium),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon3D(icon, size: AppDimens.icon32),
              SizedBox(width: AppDimens.space8),
              Expanded(
                child: Text(name, style: styles.label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          SizedBox(height: AppDimens.space8),
          Wrap(
            spacing: AppDimens.space8,
            runSpacing: AppDimens.space8,
            children: [
              for (final player in players)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                  ),
                  child: Text(player.name, style: styles.body),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
