import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locales.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/navigation/nav.dart';
import '../../../../core/theme/extensions/app_text_styles.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/forms/app_text_field.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../content/models/catalog_category.dart';
import '../../../content/models/catalog_section.dart';
import '../../../content/models/category_mode.dart';
import '../../bloc/new_game_cubit.dart';
import '../../../home/widgets/category_art.dart';
import 'catalog_category_card.dart';
import 'category_fly.dart';
import 'trial_question_dialog.dart';

/// Step 1 (Figma S02 `Picking`): search, «عشوائي», and the sections of
/// categories. Tap a card to pick it, «جرّب» for the free trial question.
class CategoriesStep extends StatelessWidget {
  const CategoriesStep({super.key, required this.indexOf});

  /// The category's place in the whole catalog (keeps its fallback icon).
  final int Function(CatalogCategory) indexOf;

  static Future<void> openTrial(BuildContext context, CatalogCategory category, int index) {
    final cubit = context.read<NewGameCubit>()..loadPreview(category.id);
    return Nav.trialQuestion.dialog<void>(
      context,
      args: TrialQuestionParams(cubit: cubit, category: category, index: index),
    );
  }

  /// The page's [CategoryFly], when there is one.
  static CategoryFly? flyOf(BuildContext context) {
    try {
      return context.read<CategoryFly>();
    } on ProviderNotFoundException {
      return null;
    }
  }

  /// A card tapped: picks or drops it; a pick flies its picture to the rail.
  static void toggle(BuildContext context, CatalogCategory category, int index) {
    final cubit = context.read<NewGameCubit>();
    final fly = flyOf(context);
    final before = cubit.state.selectedCategoryIds.contains(category.id);
    final from = fly?.from(category.id);
    cubit.toggleCategory(category.id);
    if (fly == null || before || !cubit.state.selectedCategoryIds.contains(category.id)) return;
    fly.pick(context, categoryId: category.id, from: from, art: _art(category, index, from));
  }

  /// «عشوائي»: every picked card's picture flies to the rail.
  void _fillRandom(BuildContext context) {
    final cubit = context.read<NewGameCubit>();
    final fly = flyOf(context);
    final before = cubit.state.selectedCategoryIds.toSet();
    final shown = [for (final s in cubit.state.filteredSections) ...s.categories];
    final from = {for (final c in shown) c.id: fly?.from(c.id)};
    cubit.fillRandomCategories();
    if (fly == null) return;
    for (final c in shown) {
      if (before.contains(c.id) || !cubit.state.selectedCategoryIds.contains(c.id)) continue;
      fly.pick(context, categoryId: c.id, from: from[c.id], art: _art(c, indexOf(c), from[c.id]));
    }
  }

  static Widget _art(CatalogCategory category, int index, Rect? from) =>
      CategoryArt(imageUrl: category.imageUrl, index: index, size: from?.width ?? 0);

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final cubit = context.read<NewGameCubit>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: '',
                hint: loc.cg_search,
                icon: Icon3d.search,
                small: true,
                textInputAction: TextInputAction.search,
                onChanged: cubit.setSearchQuery,
              ),
            ),
            SizedBox(width: AppDimens.space8),
            BlocSelector<NewGameCubit, NewGameState, bool>(
              selector: (s) => s.selectedCategoryIds.length < (s.config?.categoriesPerGame ?? 0),
              builder: (context, hasRoom) => AppButton(
                label: loc.random_fill,
                icon: Icon3d.randomPick,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.small,
                onPressed: hasRoom ? () => _fillRandom(context) : null,
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimens.space12),
        Expanded(
          child: BlocBuilder<NewGameCubit, NewGameState>(
            builder: (context, state) {
              final sections = state.filteredSections;
              if (sections.isEmpty) {
                return Center(child: Text(loc.no_matching_categories, style: AppTextStyles.of(context).body));
              }
              return ListView.separated(
                padding: EdgeInsets.only(bottom: AppDimens.space24),
                itemCount: sections.length,
                separatorBuilder: (_, _) => SizedBox(height: AppDimens.space12),
                itemBuilder: (context, i) =>
                    _SectionBox(key: ValueKey(sections[i].id), section: sections[i], state: state, indexOf: indexOf),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// One section (Figma `Section`): icon, name and count, a chevron to fold it,
/// and its cards.
class _SectionBox extends StatefulWidget {
  const _SectionBox({super.key, required this.section, required this.state, required this.indexOf});

  final CatalogSection section;
  final NewGameState state;
  final int Function(CatalogCategory) indexOf;

  @override
  State<_SectionBox> createState() => _SectionBoxState();
}

class _SectionBoxState extends State<_SectionBox> {
  bool _open = true;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final section = widget.section;
    final state = widget.state;
    final fly = CategoriesStep.flyOf(context);

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppDimens.space20,
        AppDimens.space12,
        AppDimens.space20,
        AppDimens.space20,
      ),
      decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(AppDimens.radius24)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon3D(Icon3d.randomPick, size: AppDimens.newGameSectionIcon),
              SizedBox(width: AppDimens.space8),
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        section.name.pick(franco: franco),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: styles.h3,
                      ),
                    ),
                    SizedBox(width: AppDimens.space8),
                    Text(
                      loc.cg_section_count(section.categories.length),
                      style: styles.caption.copyWith(color: AppColors.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: _open ? loc.cg_collapse : loc.cg_expand,
                onPressed: () => setState(() => _open = !_open),
                icon: AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Icon3D(Icon3d.chevronDown, size: AppDimens.icon24),
                ),
              ),
            ],
          ),
          if (_open) ...[
            SizedBox(height: AppDimens.space16),
            Wrap(
              spacing: AppDimens.space20,
              runSpacing: AppDimens.space16,
              children: [
                for (final category in section.categories)
                  CatalogCategoryCard(
                    category: category,
                    index: widget.indexOf(category),
                    gamesLeft: state.gamesLeft(category.id),
                    offlineOnly: state.online && category.mode == CategoryMode.acting,
                    selected: state.selectedCategoryIds.contains(category.id),
                    artKey: fly?.artKey(category.id),
                    onTap: () => CategoriesStep.toggle(context, category, widget.indexOf(category)),
                    onTry: () => CategoriesStep.openTrial(context, category, widget.indexOf(category)),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
