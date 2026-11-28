import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';

void main() {
  group('Game models JSON round-trip', () {
    test('round-trips full Game including ActiveQuestion, Teams, Players, Helpers, BoardCells', () {
      final created = DateTime.utc(2026, 11, 29, 10, 0, 0);
      final updated = DateTime.utc(2026, 11, 29, 10, 15, 0);

      final game = Game(
        id: 'game-1',
        name: 'سهرة الجمعة',
        categoryIds: const ['egypt_history', 'egypt_geo', 'egypt_food', 'science', 'football', 'cinema'],
        timerSeconds: 60,
        scoringMode: ScoringMode.currentTeamOnly,
        timesPlayed: 2,
        createdAt: created,
        updatedAt: updated,
        currentRound: Round(
          roundNumber: 2,
          teamA: Team(
            side: TeamSide.a,
            name: 'الأبطال',
            score: 400,
            players: const [Player(name: 'أحمد'), Player(name: 'سارة')],
            selectedHelpers: const [HelperId.callFriend, HelperId.twoAnswers, HelperId.bounceBack],
            usedHelpers: const {HelperId.callFriend},
          ),
          teamB: Team(
            side: TeamSide.b,
            name: 'النجوم',
            score: -200,
            players: const [Player(name: 'كريم')],
            selectedHelpers: const [HelperId.benchPlayer, HelperId.twoAnswers, HelperId.bounceBack],
            usedHelpers: const {},
          ),
          cells: const [
            BoardCell(
              id: 'egypt_history_200_0',
              categoryId: 'egypt_history',
              questionId: 'egypt_history_001',
              points: 200,
              slotIndex: 0,
              isClosed: true,
              awardedTo: TeamSide.a,
            ),
            BoardCell(
              id: 'egypt_history_400_0',
              categoryId: 'egypt_history',
              questionId: 'egypt_history_005',
              points: 400,
              slotIndex: 0,
            ),
          ],
          currentTurn: TeamSide.b,
          activeQuestion: ActiveQuestion(
            cellId: 'egypt_history_400_0',
            categoryId: 'egypt_history',
            questionId: 'egypt_history_005',
            points: 400,
            askingTeam: TeamSide.b,
            answeringTeam: TeamSide.a,
            remainingSeconds: 42,
            isTimerPaused: true,
            activeHelpers: const [HelperId.bounceBack, HelperId.benchPlayer],
            callFriendRemainingSeconds: 30,
            benchedPlayerName: 'أحمد',
            isBouncedBack: true,
          ),
          status: GameStatus.inProgress,
        ),
      );

      final json = game.toJson();
      final decoded = Game.fromJson(json);

      expect(decoded, game);
      expect(decoded.currentRound.teamA.hasHelperAvailable(HelperId.callFriend), isFalse);
      expect(decoded.currentRound.teamA.hasHelperAvailable(HelperId.twoAnswers), isTrue);
      expect(decoded.currentRound.activeQuestion?.isBouncedBack, isTrue);
      expect(decoded.currentRound.activeQuestion?.benchedPlayerName, 'أحمد');
    });

    test('round-trips no-limit timer and finished draw game', () {
      final now = DateTime.utc(2026, 11, 29, 12, 0, 0);
      final game = Game(
        id: 'game-2',
        name: 'بدون وقت',
        categoryIds: const ['a', 'b', 'c', 'd', 'e', 'f'],
        timerSeconds: null,
        scoringMode: ScoringMode.anyTeam,
        timesPlayed: 1,
        createdAt: now,
        updatedAt: now,
        currentRound: Round(
          roundNumber: 1,
          teamA: Team(side: TeamSide.a, name: 'A', score: 600),
          teamB: Team(side: TeamSide.b, name: 'B', score: 600),
          cells: const [],
          currentTurn: TeamSide.a,
          status: GameStatus.finished,
          winner: null,
        ),
      );

      final decoded = Game.fromJson(game.toJson());
      expect(decoded, game);
      expect(decoded.timerSeconds, isNull);
      expect(decoded.currentRound.isDraw, isTrue);
    });
  });
}
