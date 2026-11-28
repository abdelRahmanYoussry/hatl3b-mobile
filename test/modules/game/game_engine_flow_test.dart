import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/game/engine/answer_resolution.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/engine/game_engine_exception.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';

ContentBundle _bundle() {
  final categories = List.generate(6, (c) {
    final id = 'cat_$c';
    return Category(
      id: id,
      name: 'Cat $c',
      image: 'media/$id.png',
      description: 'Desc',
      questions: [
        for (final pts in const [200, 400, 600])
          for (var i = 0; i < 4; i++)
            Question(
              id: '${id}_${pts}_$i',
              points: pts,
              question: MediaSet(text: 'Q'),
              answer: MediaSet(text: 'A'),
            ),
      ],
    );
  });
  return ContentBundle(sections: [Section(id: 's', name: 'S', categories: categories)]);
}

void main() {
  group('GameEngine selectCell & resolveActiveQuestion', () {
    final config = GameConfig();
    final bundle = _bundle();
    const cats = ['cat_0', 'cat_1', 'cat_2', 'cat_3', 'cat_4', 'cat_5'];
    const helpers = [HelperId.callFriend, HelperId.twoAnswers, HelperId.benchPlayer];

    Game newGame(GameEngine engine, {ScoringMode scoringMode = ScoringMode.currentTeamOnly}) {
      return engine
          .create(
            id: 'g',
            name: 'Test',
            categoryIds: cats,
            content: bundle,
            teamAName: 'A',
            teamBName: 'B',
            teamAHelpers: helpers,
            teamBHelpers: helpers,
            timerSeconds: 60,
            scoringMode: scoringMode,
          )
          .game;
    }

    test('currentTeamOnly: awards points on Correct, 0 on Wrong, alternates turn every time', () {
      final engine = GameEngine(config: config, random: Random(1));
      var game = newGame(engine, scoringMode: ScoringMode.currentTeamOnly);
      expect(game.currentRound.currentTurn, TeamSide.a);

      // Turn 1: Team A answers 200 correctly
      final c1 = game.currentRound.cells[0];
      game = engine.selectCell(game, c1.id);
      expect(game.currentRound.activeQuestion?.askingTeam, TeamSide.a);
      expect(game.currentRound.activeQuestion?.remainingSeconds, 60);

      game = engine.resolveActiveQuestion(game, const CorrectAnswer());
      expect(game.currentRound.teamA.score, c1.points);
      expect(game.currentRound.teamB.score, 0);
      expect(game.currentRound.cellById(c1.id)?.isClosed, isTrue);
      expect(game.currentRound.activeQuestion, isNull);
      expect(game.currentRound.currentTurn, TeamSide.b);

      // Cannot reopen closed cell
      expect(() => engine.selectCell(game, c1.id), throwsA(isA<GameEngineException>()));

      // Turn 2: Team B answers Wrong -> 0 points, cell closes, turn goes back to A
      final c2 = game.currentRound.cells[1];
      game = engine.selectCell(game, c2.id);
      game = engine.resolveActiveQuestion(game, const WrongAnswer());
      expect(game.currentRound.teamB.score, 0);
      expect(game.currentRound.cellById(c2.id)?.isClosed, isTrue);
      expect(game.currentRound.currentTurn, TeamSide.a);
    });

    test('anyTeam: can award either team or nobody, turn still alternates', () {
      final engine = GameEngine(config: config, random: Random(1));
      var game = newGame(engine, scoringMode: ScoringMode.anyTeam);

      // Team A's turn, but Team B gets the points
      final c1 = game.currentRound.cells[0];
      game = engine.selectCell(game, c1.id);
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect(game.currentRound.teamA.score, 0);
      expect(game.currentRound.teamB.score, c1.points);
      expect(game.currentRound.currentTurn, TeamSide.b);

      // Team B's turn, Nobody gets the points
      final c2 = game.currentRound.cells[1];
      game = engine.selectCell(game, c2.id);
      game = engine.resolveActiveQuestion(game, const NoWinner());
      expect(game.currentRound.teamA.score, 0);
      expect(game.currentRound.teamB.score, c1.points);
      expect(game.currentRound.cellById(c2.id)?.isClosed, isTrue);
      expect(game.currentRound.currentTurn, TeamSide.a);
    });
  });
}
