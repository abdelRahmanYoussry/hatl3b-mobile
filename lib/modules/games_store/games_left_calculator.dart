import '../../core/config/game_config.dart';
import '../content/models/category.dart';
import '../content/models/content_bundle.dart';

/// Computes how many fresh (non-repeating) games remain for each category.
///
/// Formula: `min over pointValues of floor(unusedCount(value) / questionsPerValue)`.
class GamesLeftCalculator {
  const GamesLeftCalculator();

  /// Returns the number of full unseen games left for [category].
  int gamesLeftForCategory({
    required Category category,
    required GameConfig config,
    required Set<String> usedQuestionIds,
  }) {
    if (config.pointValues.isEmpty || config.questionsPerValue <= 0) return 0;

    int? minGames;
    for (final value in config.pointValues) {
      var unusedCount = 0;
      for (final q in category.questions) {
        if (q.points == value && !usedQuestionIds.contains(q.id)) {
          unusedCount++;
        }
      }
      final gamesForTier = unusedCount ~/ config.questionsPerValue;
      if (minGames == null || gamesForTier < minGames) {
        minGames = gamesForTier;
      }
    }
    return minGames ?? 0;
  }

  /// Returns a map of `categoryId -> gamesLeft` for every category in [content].
  Map<String, int> gamesLeftByCategory({
    required ContentBundle content,
    required GameConfig config,
    required Set<String> usedQuestionIds,
  }) {
    return {
      for (final category in content.allCategories)
        category.id: gamesLeftForCategory(
          category: category,
          config: config,
          usedQuestionIds: usedQuestionIds,
        ),
    };
  }
}
