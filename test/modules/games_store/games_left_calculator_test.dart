import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/games_store/games_left_calculator.dart';

Category _makeCategory(String id, Map<int, int> countByPoints) {
  final questions = <Question>[];
  for (final entry in countByPoints.entries) {
    for (var i = 0; i < entry.value; i++) {
      questions.add(
        Question(
          id: '${id}_${entry.key}_$i',
          points: entry.key,
          question: const MediaSet(text: 'Q'),
          answer: const MediaSet(text: 'A'),
        ),
      );
    }
  }
  return Category(
    id: id,
    name: id,
    image: 'media/$id.png',
    description: 'desc',
    questions: questions,
  );
}

void main() {
  const calculator = GamesLeftCalculator();
  final config = GameConfig();

  group('GamesLeftCalculator', () {
    test('computes min over pointValues of floor(unused / questionsPerValue)', () {
      final cat = _makeCategory('geo', {200: 4, 400: 4, 600: 4});

      // All unused -> floor(4/2) = 2
      expect(
        calculator.gamesLeftForCategory(category: cat, config: config, usedQuestionIds: const {}),
        2,
      );

      // 2 used in 200 -> min(floor(2/2), 2, 2) = 1
      expect(
        calculator.gamesLeftForCategory(
          category: cat,
          config: config,
          usedQuestionIds: const {'geo_200_0', 'geo_200_1'},
        ),
        1,
      );

      // 3 used in 600 (only 1 left) -> floor(1/2) = 0
      expect(
        calculator.gamesLeftForCategory(
          category: cat,
          config: config,
          usedQuestionIds: const {'geo_600_0', 'geo_600_1', 'geo_600_2'},
        ),
        0,
      );
    });

    test('handles odd counts and maps all categories in a ContentBundle', () {
      final catA = _makeCategory('a', {200: 5, 400: 5, 600: 5}); // floor(5/2) = 2
      final catB = _makeCategory('b', {200: 2, 400: 1, 600: 6}); // min = floor(1/2) = 0
      final bundle = ContentBundle(
        sections: [
          Section(id: 's1', name: 'S1', categories: [catA, catB]),
        ],
      );

      final result = calculator.gamesLeftByCategory(
        content: bundle,
        config: config,
        usedQuestionIds: const {},
      );
      expect(result, {'a': 2, 'b': 0});
    });

    test('respects custom GameConfig.questionsPerValue', () {
      final customConfig = GameConfig(questionsPerValue: 3);
      final cat = _makeCategory('c', {200: 6, 400: 5, 600: 9}); // min(2, 1, 3) = 1
      expect(
        calculator.gamesLeftForCategory(
          category: cat,
          config: customConfig,
          usedQuestionIds: const {},
        ),
        1,
      );
    });
  });
}
