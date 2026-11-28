import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';

void main() {
  group('GameConfig', () {
    final config = GameConfig();

    test('matches v1 rule defaults', () {
      expect(config.categoriesPerGame, 6);
      expect(config.categoriesPerTeam, 3);
      expect(config.pointValues, [200, 400, 600]);
      expect(config.questionsPerValue, 2);
      expect(config.helpersPerTeam, 3);
      expect(config.availableHelpers, [
        HelperId.callFriend,
        HelperId.twoAnswers,
        HelperId.benchPlayer,
        HelperId.bounceBack,
      ]);
      expect(config.callFriendSeconds, 60);
      expect(config.timerOptions, [30, 60, 90, 120, null]);
      expect(config.defaultTimer, 60);
      expect(config.scoreStep, 100);
      expect(config.allowNegativeScore, isTrue);
      expect(config.startingTeam, TeamSide.a);
      expect(config.scoringMode, ScoringMode.currentTeamOnly);
      expect(config.splitPlayersMin, 2);
      expect(config.splitPlayersMax, 20);
    });

    test('computes derived board totals', () {
      expect(config.cellsPerCategory, 6);
      expect(config.totalQuestionsPerGame, 36);
    });

    test('TeamSide.other flips between a and b', () {
      expect(TeamSide.a.other, TeamSide.b);
      expect(TeamSide.b.other, TeamSide.a);
    });

    test('asserts reject invalid configurations', () {
      expect(
        () => GameConfig(defaultTimer: 45),
        throwsA(isA<AssertionError>()),
      );
      expect(
        () => GameConfig(helpersPerTeam: 5),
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
