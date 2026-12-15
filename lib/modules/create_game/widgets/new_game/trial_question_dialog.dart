import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/app_locales.dart';
import '../../../../core/localization/failure_message.dart';
import '../../../../core/localization/gen/loc.dart';
import '../../../../core/theme/extensions/app_text_styles.dart';
import '../../../../core/theme/tokens/app_colors.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/buttons/app_link_button.dart';
import '../../../../core/widgets/icons/icon_3d.dart';
import '../../../../core/widgets/loading/app_loader.dart';
import '../../../content/models/catalog_category.dart';
import '../../bloc/new_game_cubit.dart';
import 'catalog_category_card.dart';

class TrialQuestionParams {
  const TrialQuestionParams({required this.cubit, required this.category, required this.index});

  final NewGameCubit cubit;
  final CatalogCategory category;
  final int index;
}

/// «سؤال تجريبي» (Figma S02 `Trial question`): the category's free question,
/// «اظهر الإجابة», then «اختار الفئة دي» (or «شيل» when it is picked).
class TrialQuestionDialog extends StatefulWidget {
  const TrialQuestionDialog({super.key, required this.category, required this.index});

  final CatalogCategory category;
  final int index;

  @override
  State<TrialQuestionDialog> createState() => _TrialQuestionDialogState();
}

class _TrialQuestionDialogState extends State<TrialQuestionDialog> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final category = widget.category;

    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: BorderSide(color: AppColors.focus, width: AppDimens.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.trialDialogWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimens.space20),
          child: BlocBuilder<NewGameCubit, NewGameState>(
            builder: (context, state) {
              final selected = state.selectedCategoryIds.contains(category.id);
              final full = state.selectedCategoryIds.length >= (state.config?.categoriesPerGame ?? 0);
              final canPick = selected || (!full && state.gamesLeft(category.id) > 0);
              void pick() {
                context.read<NewGameCubit>().toggleCategory(category.id);
                Navigator.of(context).pop();
              }

              final pickButton = AppButton(
                label: selected ? loc.trial_unpick : loc.trial_pick,
                icon: _revealed && !selected ? Icon3d.check : null,
                variant: _revealed ? AppButtonVariant.primary : AppButtonVariant.soft,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: canPick ? pick : null,
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: AppDimens.trialCategoryWidth,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        FittedBox(
                          child: CatalogCategoryCard(
                            category: category,
                            index: widget.index,
                            gamesLeft: state.gamesLeft(category.id),
                            selected: false,
                          ),
                        ),
                        SizedBox(height: AppDimens.space8),
                        Text(
                          category.description.pick(franco: franco),
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: styles.caption.copyWith(color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: AppDimens.space24),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _Pill(
                              text: loc.trial_chip,
                              color: AppColors.brandSoft,
                              style: styles.label.copyWith(color: AppColors.textBrand),
                            ),
                            SizedBox(width: AppDimens.space8),
                            _Pill(
                              text: '${state.config?.pointValues.first ?? ''}',
                              color: AppColors.accent,
                              edge: AppColors.actionPrimaryEdge,
                              style: styles.h3.copyWith(color: AppColors.textOnYellow),
                            ),
                            const Spacer(),
                            IconButton(
                              tooltip: loc.close,
                              onPressed: () => Navigator.of(context).pop(),
                              icon: Icon3D(Icon3d.close, size: AppDimens.icon32),
                            ),
                          ],
                        ),
                        SizedBox(height: AppDimens.space12),
                        ..._question(context, state, franco),
                        SizedBox(height: AppDimens.space16),
                        if (_revealed || state.preview.data == null)
                          pickButton
                        else
                          Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: loc.trial_reveal,
                                  icon: Icon3d.eye,
                                  size: AppButtonSize.medium,
                                  expand: true,
                                  onPressed: () => setState(() => _revealed = true),
                                ),
                              ),
                              SizedBox(width: AppDimens.space12),
                              Expanded(child: pickButton),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _question(BuildContext context, NewGameState state, bool franco) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final preview = state.preview;
    if (preview.loading) return [const Center(child: AppLoader())];
    if (preview.failure != null || preview.data == null) {
      return [
        Text(preview.failure?.localized(context) ?? '', style: styles.body.copyWith(color: AppColors.textSecondary)),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppLinkButton(
            label: loc.retry,
            onPressed: () => context.read<NewGameCubit>().loadPreview(widget.category.id),
          ),
        ),
      ];
    }
    final question = preview.data!;
    final image = question.question.image;
    return [
      if (image != null && image.isNotEmpty) ...[
        SizedBox(
          height: AppDimens.welcomeIcon,
          child: CachedNetworkImage(
            imageUrl: image,
            fit: BoxFit.contain,
            placeholder: (_, _) => const Center(child: AppLoader()),
          ),
        ),
        SizedBox(height: AppDimens.space8),
      ],
      Text(question.question.textFor(franco: franco), style: styles.h2),
      SizedBox(height: AppDimens.space12),
      if (_revealed)
        Container(
          padding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space12),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppDimens.radius16),
          ),
          child: Row(
            children: [
              Text(loc.trial_answer, style: styles.caption.copyWith(color: AppColors.textMuted)),
              SizedBox(width: AppDimens.space8),
              Expanded(
                child: Text(
                  question.answer.textFor(franco: franco),
                  style: styles.h2.copyWith(color: AppColors.textBrand),
                ),
              ),
            ],
          ),
        )
      else
        Text(loc.trial_note, style: styles.caption.copyWith(color: AppColors.textMuted)),
    ];
  }
}

/// A small rounded label («سؤال تجريبي», the points).
class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.color, required this.style, this.edge});

  final String text;
  final Color color;
  final Color? edge;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDimens.radius12),
        boxShadow: [if (edge != null) BoxShadow(color: edge!, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Text(text, style: style),
    );
  }
}
