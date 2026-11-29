import 'package:flutter/material.dart';

import '../../../../core/config/game_config.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../section_card.dart';

/// Per-question countdown duration selector driven by `config.timerOptions`.
class TimerPickerSection extends StatelessWidget {
  const TimerPickerSection({
    super.key,
    required this.config,
    required this.selectedSeconds,
    required this.onSelected,
  });

  final GameConfig config;
  final int? selectedSeconds;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);

    return SectionCard(
      title: loc.timer_section_title,
      child: Wrap(
        spacing: AppDimens.spaceXS,
        runSpacing: AppDimens.spaceXS,
        children: [
          for (final option in config.timerOptions)
            _TimerChip(
              label: option == null ? loc.timer_no_limit : loc.timer_seconds_label(option),
              selected: option == selectedSeconds,
              icon: option == null ? Icons.all_inclusive_rounded : Icons.timer_outlined,
              theme: theme,
              onTap: () => onSelected(option),
            ),
        ],
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({
    required this.label,
    required this.selected,
    required this.icon,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final IconData icon;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surfaceVariant,
      borderRadius: BorderRadius.circular(AppDimens.radiusS),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusS),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppDimens.minTapTarget),
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppDimens.spaceM,
            vertical: AppDimens.spaceXS,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusS),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? AppDimens.borderMedium : AppDimens.borderThin,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: AppDimens.iconS,
                color: selected ? AppColors.accent : AppColors.primary,
              ),
              SizedBox(width: AppDimens.spaceXXS),
              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: selected ? AppColors.onPrimary : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
