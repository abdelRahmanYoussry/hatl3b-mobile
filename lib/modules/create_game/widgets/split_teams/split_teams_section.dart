import 'package:flutter/material.dart';

import '../../../../core/config/game_config.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_breakpoints.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../game/models/player.dart';

/// Optional, collapsible "Split the teams for me" tool:
/// players count stepper (`config.splitPlayersMin..Max`), name inputs,
/// "Split" action, and random team assignment preview.
class SplitTeamsSection extends StatelessWidget {
  const SplitTeamsSection({
    super.key,
    required this.config,
    required this.teamAName,
    required this.teamBName,
    required this.playerCount,
    required this.playerNames,
    required this.teamAPlayers,
    required this.teamBPlayers,
    required this.canSplit,
    required this.onCountChanged,
    required this.onPlayerNameChanged,
    required this.onSplit,
  });

  final GameConfig config;
  final String teamAName;
  final String teamBName;
  final int playerCount;
  final List<String> playerNames;
  final List<Player> teamAPlayers;
  final List<Player> teamBPlayers;
  final bool canSplit;
  final ValueChanged<int> onCountChanged;
  final void Function(int index, String value) onPlayerNameChanged;
  final VoidCallback onSplit;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final isTablet = context.isTablet;

    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        side: const BorderSide(color: AppColors.border, width: AppDimens.borderThin),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsetsDirectional.symmetric(
            horizontal: AppDimens.spaceM,
            vertical: AppDimens.spaceXXS,
          ),
          childrenPadding: EdgeInsetsDirectional.fromSTEB(
            AppDimens.spaceM,
            0,
            AppDimens.spaceM,
            AppDimens.spaceM,
          ),
          leading: const Icon(Icons.shuffle_on_rounded, color: AppColors.primary),
          title: Text(loc.split_teams_title, style: theme.textTheme.titleLarge),
          subtitle: Text(
            loc.split_teams_subtitle,
            style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
          children: [
            // Stepper row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(loc.players_count_label, style: theme.textTheme.titleMedium),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.filledTonal(
                      onPressed: playerCount > config.splitPlayersMin
                          ? () => onCountChanged(playerCount - 1)
                          : null,
                      constraints: const BoxConstraints(
                        minWidth: AppDimens.minTapTarget,
                        minHeight: AppDimens.minTapTarget,
                      ),
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.spaceM),
                      child: Text(
                        '$playerCount',
                        style: theme.textTheme.titleLarge?.copyWith(color: AppColors.primary),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: playerCount < config.splitPlayersMax
                          ? () => onCountChanged(playerCount + 1)
                          : null,
                      constraints: const BoxConstraints(
                        minWidth: AppDimens.minTapTarget,
                        minHeight: AppDimens.minTapTarget,
                      ),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: AppDimens.spaceS),

            // Player name fields (2 columns on tablet, 1 on phone)
            if (isTablet)
              Wrap(
                spacing: AppDimens.spaceS,
                runSpacing: AppDimens.spaceXS,
                children: [
                  for (var i = 0; i < playerCount; i++)
                    SizedBox(
                      width: AppDimens.tabletActionMaxWidth / 2 - AppDimens.spaceS,
                      child: _PlayerNameField(
                        index: i,
                        initialValue: i < playerNames.length ? playerNames[i] : '',
                        hint: loc.player_n_hint(i + 1),
                        onChanged: (v) => onPlayerNameChanged(i, v),
                      ),
                    ),
                ],
              )
            else
              Column(
                children: [
                  for (var i = 0; i < playerCount; i++) ...[
                    _PlayerNameField(
                      index: i,
                      initialValue: i < playerNames.length ? playerNames[i] : '',
                      hint: loc.player_n_hint(i + 1),
                      onChanged: (v) => onPlayerNameChanged(i, v),
                    ),
                    if (i < playerCount - 1) SizedBox(height: AppDimens.spaceXS),
                  ],
                ],
              ),
            SizedBox(height: AppDimens.spaceS),

            if (!canSplit)
              Padding(
                padding: EdgeInsetsDirectional.only(bottom: AppDimens.spaceXS),
                child: Text(
                  loc.split_need_more_players,
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                ),
              ),

            SizedBox(
              width: double.infinity,
              height: AppDimens.minTapTarget,
              child: ElevatedButton.icon(
                onPressed: canSplit ? onSplit : null,
                icon: const Icon(Icons.groups_rounded),
                label: Text(loc.split_now_button),
              ),
            ),

            if (teamAPlayers.isNotEmpty || teamBPlayers.isNotEmpty) ...[
              SizedBox(height: AppDimens.spaceM),
              Text(loc.split_result_title, style: theme.textTheme.titleMedium),
              SizedBox(height: AppDimens.spaceXS),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _TeamRosterCard(
                      teamName: teamAName.trim().isEmpty ? loc.team_a_label : teamAName,
                      color: AppColors.teamA,
                      players: teamAPlayers,
                    ),
                  ),
                  SizedBox(width: AppDimens.spaceS),
                  Expanded(
                    child: _TeamRosterCard(
                      teamName: teamBName.trim().isEmpty ? loc.team_b_label : teamBName,
                      color: AppColors.teamB,
                      players: teamBPlayers,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlayerNameField extends StatefulWidget {
  const _PlayerNameField({
    required this.index,
    required this.initialValue,
    required this.hint,
    required this.onChanged,
  });

  final int index;
  final String initialValue;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  State<_PlayerNameField> createState() => _PlayerNameFieldState();
}

class _PlayerNameFieldState extends State<_PlayerNameField> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      key: ValueKey('split_player_${widget.index}'),
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: const Icon(Icons.person_outline_rounded),
        contentPadding: EdgeInsetsDirectional.symmetric(
          horizontal: AppDimens.spaceS,
          vertical: AppDimens.spaceS,
        ),
      ),
    );
  }
}

class _TeamRosterCard extends StatelessWidget {
  const _TeamRosterCard({
    required this.teamName,
    required this.color,
    required this.players,
  });

  final String teamName;
  final Color color;
  final List<Player> players;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsetsDirectional.all(AppDimens.spaceS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppDimens.radiusS),
        border: Border.all(color: color, width: AppDimens.borderThin),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            teamName,
            style: theme.textTheme.titleMedium?.copyWith(color: color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: AppDimens.spaceXS),
          for (final player in players)
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: AppDimens.spaceXXS),
              child: Text('• ${player.name}', style: theme.textTheme.bodyMedium),
            ),
        ],
      ),
    );
  }
}
