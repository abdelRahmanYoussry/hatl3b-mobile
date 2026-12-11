import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';

void main() {
  group('GameConfig', () {
    final config = GameConfig();

    test('matches spec v0.3 defaults', () {
      expect(config.categoriesPerGame, 6);
      expect(config.categoriesPerTeam, 3);
      expect(config.pointValues, [200, 400, 600]);
      expect(config.questionsPerValue, 2);
      expect(config.helpersPerTeam, 3);
      expect(config.availableHelpers, [
        HelperId.callFriend,
        HelperId.ambush,
        HelperId.twoAnswers,
        HelperId.benchPlayer,
        HelperId.bounceBack,
      ]);
      expect(config.availableHelpers.map((h) => h.name),
          ['callFriend', 'ambush', 'twoAnswers', 'benchPlayer', 'bounceBack'],
          reason: 'must match the backend helper ids');
      expect(HelperId.values.where((h) => h.isUsedOnBoard), [HelperId.ambush]);
      expect(config.callFriendSeconds, 60);
      expect(config.questionWarnSeconds, 60);
      expect(config.scoreStep, 100);
      expect(config.allowNegativeScore, isTrue);
      expect(config.startingTeam, TeamSide.a);
      expect(config.splitPlayersMin, 2);
      expect(config.splitPlayersMax, 20);
    });

    test('computes derived board totals', () {
      expect(config.cellsPerCategory, 6);
      expect(config.totalQuestionsPerGame, 36);
    });

    test('the question timer turns red at questionWarnSeconds', () {
      expect(config.isQuestionOverTime(0), isFalse);
      expect(config.isQuestionOverTime(59), isFalse);
      expect(config.isQuestionOverTime(60), isTrue);
      expect(config.isQuestionOverTime(125), isTrue);
      expect(GameConfig(questionWarnSeconds: 30).isQuestionOverTime(30), isTrue);
      expect(() => GameConfig(questionWarnSeconds: 0), throwsA(isA<AssertionError>()));
    });

    test('TeamSide.other flips between a and b', () {
      expect(TeamSide.a.other, TeamSide.b);
      expect(TeamSide.b.other, TeamSide.a);
    });

    test('asserts reject invalid configurations', () {
      expect(
        () => GameConfig(helpersPerTeam: 6),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => GameConfig(categoriesPerGame: 5, categoriesPerTeam: 3),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => GameConfig(pointValues: const []),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => GameConfig(pointValues: const [400, 200, 600]),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => GameConfig(splitPlayersMin: 10, splitPlayersMax: 5),
        throwsA(isA<AssertionError>()),
      );
    });
  });
}
