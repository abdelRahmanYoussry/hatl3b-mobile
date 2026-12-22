import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/localization/app_locales.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/loading/waiting.dart';
import '../../home/widgets/category_art.dart';
import '../bloc/game_cubit.dart';
import '../engine/online_game_mapper.dart';
import '../models/pending_move.dart';

/// The board (Figma S03 `Board`): the 6 categories in 2 rows of 3, each with
/// its two cells of every value. Tap an open cell to play it.
class BoardGrid extends StatelessWidget {
  const BoardGrid({super.key});

  static const perRow = 3;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GameCubit, GameState>(
      builder: (context, state) {
        final ids = state.game.data!.categoryIds;
        final rows = [for (var i = 0; i < ids.length; i += perRow) ids.skip(i).take(perRow).toList()];
        final grid = Column(
          children: [
            for (final (r, row) in rows.indexed) ...[
              if (r > 0) SizedBox(height: AppDimens.space8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (c, id) in row.indexed) ...[
                      if (c > 0) SizedBox(width: AppDimens.space8),
                      Expanded(
                        child: _CategoryCard(categoryId: id, index: r * perRow + c, state: state),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
        // In an online room only the owner picks.
        return IgnorePointer(ignoring: !state.canAct, child: grid);
      },
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.categoryId, required this.index, required this.state});

  final String categoryId;
  final int index;
  final GameState state;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final franco = Localizations.localeOf(context).isFranco;
    final info = state.content?.category(categoryId);
    final name = info?.name.pick(franco: franco) ?? '';
    final cells = state.round!.cells.where((c) => c.categoryId == categoryId).toList();
    final values = (cells.map((c) => c.points).toSet().toList()..sort());
    final radius = Radius.circular(AppDimens.radius20);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(radius),
        border: Border.all(color: AppColors.borderBrandSoft),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(vertical: AppDimens.space4),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(topLeft: radius, topRight: radius),
            ),
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: styles.label.copyWith(color: AppColors.textOnBrand),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppDimens.space12,
                AppDimens.space4,
                AppDimens.space12,
                AppDimens.space8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.boardCategoryTints[index % AppColors.boardCategoryTints.length],
                        borderRadius: BorderRadius.circular(AppDimens.radius12),
                      ),
                      child: CategoryArt(
                        imageUrl: info?.imageUrl ?? '',
                        index: index,
                        size: AppDimens.boardCategoryIcon,
                      ),
                    ),
                  ),
                  for (final points in values) ...[
                    SizedBox(width: AppDimens.space12),
                    // Shrinks on short screens instead of overflowing.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        children: [
                          for (final (i, cell)
                              in (cells.where((c) => c.points == points).toList()
                                    ..sort((a, b) => a.slotIndex.compareTo(b.slotIndex)))
                                  .indexed) ...[
                            if (i > 0) SizedBox(height: AppDimens.space8),
                            _Cell(cell: cell, categoryName: name),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A value on the board: white while open, grey once played.
class _Cell extends StatelessWidget {
  const _Cell({required this.cell, required this.categoryName});

  final BoardCell cell;
  final String categoryName;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final open = !cell.isClosed;
    return Semantics(
      button: open,
      enabled: open,
      label: Loc.of(context).game_cell(categoryName, cell.points),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open ? () => context.read<GameCubit>().selectCell(cell.id) : null,
        child: Container(
          width: AppDimens.boardCell,
          height: AppDimens.boardCell,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: open ? AppColors.surface : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppDimens.radius12),
            border: open ? Border.all(color: AppColors.borderBrandSoft) : null,
            boxShadow: [if (open) BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
          ),
          child: Waiting(
            active: context.select((GameCubit c) => c.state.waitsFor(MoveKind.cell, OnlineGameMapper.slotOf(cell.id))),
            color: AppColors.textBrand,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              // 16 (the heading font of the buttons): 20 crowded the 40 cell.
              child: Text(
                '${cell.points}',
                style: styles.button.copyWith(
                  color: open ? AppColors.textBrand : AppColors.textMuted.withValues(alpha: 0.6),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
