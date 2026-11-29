import 'package:flutter/material.dart';

import '../../../../core/config/game_config.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_breakpoints.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../game/widgets/helper_presentation.dart';
import '../section_card.dart';

/// Each team picks `config.helpersPerTeam` of `config.availableHelpers`.
class HelperPickerSection extends StatelessWidget {
  const HelperPickerSection({
    super.key,
    required this.config,
    required this.teamAName,
    required this.teamBName,
    required this.teamAHelpers,
    required this.teamBHelpers,
    required this.onToggle,
  });

  final GameConfig config;
  final String teamAName;
  final String teamBName;
  final List<HelperId> teamAHelpers;
  final List<HelperId> teamBHelpers;
  final void Function(TeamSide team, HelperId helper) onToggle;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final teamA = _TeamHelpers(
      teamName: teamAName.trim().isEmpty ? loc.team_a_label : teamAName,
      teamColor: AppColors.teamA,
      selected: teamAHelpers,
      config: config,
      onToggle: (h) => onToggle(TeamSide.a, h),
    );
    final teamB = _TeamHelpers(
      teamName: teamBName.trim().isEmpty ? loc.team_b_label : teamBName,
      teamColor: AppColors.teamB,
      selected: teamBHelpers,
      config: config,
      onToggle: (h) => onToggle(TeamSide.b, h),
    );

    return SectionCard(
      title: loc.helpers_section_title,
      subtitle: loc.helpers_pick_hint(config.helpersPerTeam, config.availableHelpers.length),
      child: context.isTablet
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: teamA),
                SizedBox(width: AppDimens.spaceM),
                Expanded(child: teamB),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [teamA, SizedBox(height: AppDimens.spaceM), teamB],
            ),
    );
  }
}

class _TeamHelpers extends StatelessWidget {
  const _TeamHelpers({
    required this.teamName,
    required this.teamColor,
    required this.selected,
    required this.config,
    required this.onToggle,
  });

  final String teamName;
  final Color teamColor;
  final List<HelperId> selected;
  final GameConfig config;
  final ValueChanged<HelperId> onToggle;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final isFull = selected.length >= config.helpersPerTeam;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: teamColor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                teamName,
                style: theme.textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${selected.length}/${config.helpersPerTeam}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: isFull ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final helper in config.availableHelpers)
          Padding(
            padding: const EdgeInsetsDirectional.only(bottom: 8),
            child: _HelperTile(
              icon: helper.icon,
              name: helper.localizedName(loc),
              description: helper.localizedDescription(loc, config),
              selected: selected.contains(helper),
              enabled: selected.contains(helper) || !isFull,
              color: teamColor,
              onTap: () => onToggle(helper),
            ),
          ),
      ],
    );
  }
}

class _HelperTile extends StatelessWidget {
  const _HelperTile({
    required this.icon,
    required this.name,
    required this.description,
    required this.selected,
    required this.enabled,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final String description;
  final bool selected;
  final bool enabled;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: selected ? color.withValues(alpha: 0.08) : AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusS),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppDimens.radiusS),
          onTap: enabled ? onTap : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusS),
              border: Border.all(color: selected ? color : AppColors.border, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: selected ? color : AppColors.surfaceVariant,
                  child: Icon(icon, size: 20, color: selected ? AppColors.onPrimary : color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleMedium),
                      Text(
                        description,
                        style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                  color: selected ? color : AppColors.textDisabled,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
