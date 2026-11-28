import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/engine/game_engine_exception.dart';

ContentBundle _buildTestBundle({int categoriesCount = 6, int perValue = 4}) {
  final categories = List.generate(categoriesCount, (cIdx) {
    final catId = 'cat_$cIdx';
    final questions = <Question>[];
    for (final pts in const [200, 400, 600]) {
      for (var i = 0; i < perValue; i++) {
        questions.add(
          Question(
            id: '${catId}_${pts}_$i',
            points: pts,
            question: MediaSet(text: 'Q $catId $pts #$i'),
            answer: MediaSet(text: 'A $catId $pts #$i'),
          ),
        );
      }
    }
    return Category(
      id: catId,
      name: 'Category $cIdx',
      image: 'media/$catId.png',
      description: 'Desc $cIdx',
      questions: questions,
    );
  });

  return ContentBundle(
    sections: [Section(id: 'sec_1', name: 'Section 1', categories: categories)],
  );
}

void main() {
  group('GameEngine.create', () {
    final config = GameConfig();
    final bundle = _buildTestBundle();
    const catIds = ['cat_0', 'cat_1', 'cat_2', 'cat_3', 'cat_4', 'cat_5'];
    const helpersA = [HelperId.callFriend, HelperId.twoAnswers, HelperId.benchPlayer];
    const helpersB = [HelperId.callFriend, HelperId.twoAnswers, HelperId.bounceBack];

    test('creates a 36-cell board with unused questions preferred', () {
      final engine = GameEngine(
        config: config,
        clock: () => DateTime.utc(2026, 11, 29, 10, 0),
        random: Random(1),
      );

      // Mark 2 questions per value in cat_0 as already used.
      final usedHistory = {
        'cat_0_200_0': DateTime.utc(2026, 11, 1),
        'cat_0_200_1': DateTime.utc(2026, 11, 2),
        'cat_0_400_0': DateTime.utc(2026, 11, 1),
        'cat_0_400_1': DateTime.utc(2026, 11, 2),
        'cat_0_600_0': DateTime.utc(2026, 11, 1),
        'cat_0_600_1': DateTime.utc(2026, 11, 2),
      };

      final result = engine.create(
        id: 'g1',
        name: 'ليلة الخميس',
        categoryIds: catIds,
        content: bundle,
        teamAName: 'الفريق الأول',
        teamBName: 'الفريق الثاني',
        teamAHelpers: helpersA,
        teamBHelpers: helpersB,
        timerSeconds: 60,
        usedQuestionHistory: usedHistory,
      );

      expect(result.game.currentRound.cells, hasLength(36));
      expect(result.pickedQuestionIds, hasLength(36));
      expect(result.game.currentRound.currentTurn, TeamSide.a);

      final cat0Picked = result.game.currentRound
          .cellsForCategory('cat_0')
          .map((c) => c.questionId)
          .toSet();
      expect(cat0Picked, containsAll(['cat_0_200_2', 'cat_0_200_3', 'cat_0_400_2', 'cat_0_400_3', 'cat_0_600_2', 'cat_0_600_3']));
    });

    test('recycles least-recently-used questions when unused pool is insufficient', () {
      final engine = GameEngine(
        config: config,
        clock: () => DateTime.utc(2026, 11, 29, 10, 0),
        random: Random(1),
      );

      // All 4 questions of 200pts in cat_0 are used; #1 is oldest, #3 is second oldest.
      final usedHistory = {
        'cat_0_200_0': DateTime.utc(2026, 11, 10),
        'cat_0_200_1': DateTime.utc(2026, 11, 1), // LRU #1
        'cat_0_200_2': DateTime.utc(2026, 11, 20),
        'cat_0_200_3': DateTime.utc(2026, 11, 5), // LRU #2
      };

      final result = engine.create(
        id: 'g2',
        name: 'إعادة',
        categoryIds: catIds,
        content: bundle,
        teamAName: 'A',
        teamBName: 'B',
        teamAHelpers: helpersA,
        teamBHelpers: helpersB,
        timerSeconds: null,
        usedQuestionHistory: usedHistory,
      );

      final cat0_200 = result.game.currentRound
          .cellsForCategory('cat_0')
          .where((c) => c.points == 200)
          .map((c) => c.questionId)
          .toList();
      expect(cat0_200, ['cat_0_200_1', 'cat_0_200_3']);
    });

    test('validates category count, helper count, and timer option', () {
      final engine = GameEngine(config: config);

      expect(
        () => engine.create(
          id: 'bad1',
          name: 'Test',
          categoryIds: const ['cat_0', 'cat_1'],
          content: bundle,
          teamAName: 'A',
          teamBName: 'B',
          teamAHelpers: helpersA,
          teamBHelpers: helpersB,
          timerSeconds: 60,
        ),
        throwsA(isA<GameEngineException>()),
      );

      expect(
        () => engine.create(
          id: 'bad2',
          name: 'Test',
          categoryIds: catIds,
          content: bundle,
          teamAName: 'A',
          teamBName: 'B',
          teamAHelpers: const [HelperId.callFriend],
          teamBHelpers: helpersB,
          timerSeconds: 60,
        ),
        throwsA(isA<GameEngineException>()),
      );

      expect(
        () => engine.create(
          id: 'bad3',
          name: 'Test',
          categoryIds: catIds,
          content: bundle,
          teamAName: 'A',
          teamBName: 'B',
          teamAHelpers: helpersA,
          teamBHelpers: helpersB,
          timerSeconds: 45,
        ),
        throwsA(isA<GameEngineException>()),
      );
    });
  });
}
