import 'dart:math';

import '../../../core/config/game_config.dart';
import '../../content/models/category.dart';
import '../../content/models/question.dart';
import '../models/board_cell.dart';
import 'game_engine_exception.dart';

/// Selects board questions for categories, preferring unseen questions and
/// recycling least-recently-used (LRU) questions when the bank runs low.
class QuestionPicker {
  const QuestionPicker();

  /// Picks `config.questionsPerValue` questions for each point tier in [category].
  List<BoardCell> pickCellsForCategory({
    required Category category,
    required GameConfig config,
    required Map<String, DateTime> usedHistory,
    Random? random,
  }) {
    final rng = random ?? Random();
    final cells = <BoardCell>[];

    for (final points in config.pointValues) {
      final pool = category.questions.where((q) => q.points == points).toList();
      if (pool.length < config.questionsPerValue) {
        throw GameEngineException(
          'Category "${category.id}" has only ${pool.length} questions for $points points '
          '(need ${config.questionsPerValue}).',
        );
      }

      final unused = <Question>[];
      final used = <Question>[];
      for (final q in pool) {
        if (usedHistory.containsKey(q.id)) {
          used.add(q);
        } else {
          unused.add(q);
        }
      }

      unused.shuffle(rng);
      used.sort((a, b) {
        final cmp = usedHistory[a.id]!.compareTo(usedHistory[b.id]!);
        if (cmp != 0) return cmp;
        return a.id.compareTo(b.id);
      });

      final picked = <Question>[
        ...unused.take(config.questionsPerValue),
      ];
      if (picked.length < config.questionsPerValue) {
        final needed = config.questionsPerValue - picked.length;
        picked.addAll(used.take(needed));
      }

      for (var slot = 0; slot < picked.length; slot++) {
        final q = picked[slot];
        cells.add(
          BoardCell(
            id: '${category.id}_${points}_$slot',
            categoryId: category.id,
            questionId: q.id,
            points: points,
            slotIndex: slot,
          ),
        );
      }
    }

    return cells;
  }
}
