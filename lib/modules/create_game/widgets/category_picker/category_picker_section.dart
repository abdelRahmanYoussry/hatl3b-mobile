import 'package:flutter/material.dart';

import '../../../../core/config/game_config.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/tokens/app_breakpoints.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../content/models/category.dart';
import '../../../content/repo/asset_content_repo.dart';
import '../../bloc/create_game_state.dart';

/// Category picker section for Create Game: search bar, random fill button,
/// selected tray (`x/6`), section grids (2 cols on phone, 4 on tablet),
/// info sheet `(i)`, and "games left" badge with disabled state at 0.
class CategoryPickerSection extends StatelessWidget {
  const CategoryPickerSection({
    super.key,
    required this.state,
    required this.config,
    required this.onSearchChanged,
    required this.onRandomFill,
    required this.onToggleCategory,
    required this.onRemoveCategory,
  });

  final CreateGameState state;
  final GameConfig config;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onRandomFill;
  final ValueChanged<String> onToggleCategory;
  final ValueChanged<String> onRemoveCategory;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final isTablet = context.isTablet;
    final sections = state.filteredSections;
    final selectedCount = state.selectedCategoryIds.length;
    final isFull = selectedCount >= config.categoriesPerGame;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.pick_categories_title, style: theme.textTheme.headlineMedium),
        SizedBox(height: AppDimens.spaceXXS),
        Text(
          loc.pick_categories_subtitle(config.categoriesPerTeam, config.categoriesPerGame),
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        SizedBox(height: AppDimens.spaceS),

        // Search + Random fill row
        Row(
          children: [
            Expanded(
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: loc.search_categories_hint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  contentPadding: EdgeInsetsDirectional.symmetric(
                    horizontal: AppDimens.spaceS,
                    vertical: AppDimens.spaceS,
                  ),
                ),
              ),
            ),
            SizedBox(width: AppDimens.spaceXS),
            SizedBox(
              height: AppDimens.minTapTarget + AppDimens.spaceXXS,
              child: ElevatedButton.icon(
                onPressed: isFull ? null : onRandomFill,
                icon: Icon(Icons.shuffle_rounded, size: AppDimens.iconM),
                label: Text(loc.random_fill),
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(0, AppDimens.minTapTarget),
                  padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.spaceM),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimens.spaceS),

        // Selected tray (x/6)
        _SelectedTray(
          selectedCategories: state.selectedCategories,
          totalRequired: config.categoriesPerGame,
          onRemove: onRemoveCategory,
        ),
        SizedBox(height: AppDimens.spaceM),

        if (sections.isEmpty)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: AppDimens.spaceL),
            child: Center(
              child: Text(
                loc.no_matching_categories,
                style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
            ),
          )
        else
          for (final section in sections) ...[
            Padding(
              padding: EdgeInsetsDirectional.only(
                top: AppDimens.spaceXS,
                bottom: AppDimens.spaceS,
              ),
              child: Text(section.name, style: theme.textTheme.titleLarge),
            ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: section.categories.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isTablet
                    ? AppDimens.tabletCategoryColumns
                    : AppDimens.phoneCategoryColumns,
                crossAxisSpacing: AppDimens.spaceS,
                mainAxisSpacing: AppDimens.spaceS,
                childAspectRatio: isTablet
                    ? AppDimens.tabletCategoryAspect
                    : AppDimens.phoneCategoryAspect,
              ),
              itemBuilder: (context, index) {
                final category = section.categories[index];
                final gamesLeft = state.gamesLeftByCategory[category.id] ?? 0;
                final isSelected = state.selectedCategoryIds.contains(category.id);
                return _CategoryCard(
                  category: category,
                  gamesLeft: gamesLeft,
                  isSelected: isSelected,
                  onTap: gamesLeft > 0 ? () => onToggleCategory(category.id) : null,
                  onInfoTap: () => _showCategoryInfoSheet(context, category, gamesLeft),
                );
              },
            ),
            const SizedBox(height: 12),
          ],
      ],
    );
  }

  void _showCategoryInfoSheet(BuildContext context, Category category, int gamesLeft) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimens.radiusS),
                    child: Image.asset(
                      AssetContentRepo.resolveMediaPath(category.image),
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: AppColors.surfaceVariant,
                        child: const Icon(Icons.category_rounded, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(
                          gamesLeft > 0
                              ? loc.games_left_badge(gamesLeft)
                              : loc.no_games_left,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: gamesLeft > 0 ? AppColors.primary : AppColors.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                category.description,
                style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectedTray extends StatelessWidget {
  const _SelectedTray({
    required this.selectedCategories,
    required this.totalRequired,
    required this.onRemove,
  });

  final List<Category> selectedCategories;
  final int totalRequired;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final isComplete = selectedCategories.length == totalRequired;

    return Container(
      padding: const EdgeInsetsDirectional.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        border: Border.all(
          color: isComplete ? AppColors.primary : AppColors.border,
          width: isComplete ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                loc.selected_count(selectedCategories.length, totalRequired),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isComplete ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              if (isComplete)
                const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 22),
            ],
          ),
          if (selectedCategories.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final cat in selectedCategories)
                  InputChip(
                    label: Text(cat.name),
                    onDeleted: () => onRemove(cat.id),
                    deleteIconColor: AppColors.onPrimary,
                    backgroundColor: AppColors.primary,
                    labelStyle: theme.textTheme.bodyMedium?.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    side: BorderSide.none,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.gamesLeft,
    required this.isSelected,
    required this.onTap,
    required this.onInfoTap,
  });

  final Category category;
  final int gamesLeft;
  final bool isSelected;
  final VoidCallback? onTap;
  final VoidCallback onInfoTap;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final disabled = gamesLeft <= 0;

    return Opacity(
      opacity: disabled ? 0.48 : 1.0,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimens.radiusM),
              border: Border.all(
                color: isSelected ? AppColors.accent : AppColors.border,
                width: isSelected ? 3 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        AssetContentRepo.resolveMediaPath(category.image),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppColors.dark,
                          child: const Icon(
                            Icons.category_rounded,
                            color: AppColors.accent,
                            size: 40,
                          ),
                        ),
                      ),
                      // Games left badge
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Container(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: disabled ? AppColors.error : AppColors.dark,
                            borderRadius: BorderRadius.circular(AppDimens.radiusS),
                          ),
                          child: Text(
                            disabled
                                ? loc.no_games_left
                                : loc.games_left_badge(gamesLeft),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: disabled ? AppColors.onState : AppColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      // Info button (44x44 touch target)
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: IconButton(
                          onPressed: onInfoTap,
                          tooltip: loc.category_info_title,
                          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: AppColors.dark.withValues(alpha: 0.72),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.onDark,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      if (isSelected)
                        PositionedDirectional(
                          bottom: 8,
                          end: 8,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.accent,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_rounded,
                              color: AppColors.dark,
                              size: 18,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 10, vertical: 10),
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  child: Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: isSelected ? AppColors.onPrimary : AppColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
