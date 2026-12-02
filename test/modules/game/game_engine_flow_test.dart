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
  final bundle = _bundle();
  const catIds = ['cat_0', 'cat_1', 'cat_2', 'cat_3', 'cat_4', 'cat_5'];

  group('GameEngine selectCell & resolveActiveQuestion (spec v0.3, section 4)', () {
    late GameEngine engine;
    late Game game;

    setUp(() {
      engine = GameEngine(config: GameConfig(), random: Random(3), clock: () => DateTime.utc(2026, 12, 2));
      game = engine
          .create(
            id: 'g',
            name: 'Game',
            categoryIds: catIds,
            content: bundle,
            teamAName: 'A',
            teamBName: 'B',
            teamAHelpers: const [HelperId.callFriend, HelperId.ambush, HelperId.twoAnswers],
            teamBHelpers: const [HelperId.benchPlayer, HelperId.bounceBack, HelperId.ambush],
          )
          .game;
    });

    test('team A starts, the question timer starts at 00:00, and the turn alternates whoever wins', () {
      expect(game.currentRound.currentTurn, TeamSide.a);
      final cells = game.currentRound.cells;

      game = engine.selectCell(game, cells[0].id);
      expect(game.currentRound.activeQuestion?.elapsedSeconds, 0);
      expect(game.currentRound.activeQuestion?.askingTeam, TeamSide.a);
      // Team B answers better: B gets the points even though it was A's turn.
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect((game.currentRound.teamA.score, game.currentRound.teamB.score), (0, cells[0].points));
      expect(game.currentRound.currentTurn, TeamSide.b);

      game = engine.selectCell(game, cells[1].id);
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect(game.currentRound.currentTurn, TeamSide.a);

      game = engine.selectCell(game, cells[2].id);
      game = engine.resolveActiveQuestion(game, const NoWinner());
      expect(game.currentRound.currentTurn, TeamSide.b);
      expect(game.currentRound.teamB.score, cells[0].points + cells[1].points);

      final closed = game.currentRound.cells.take(3).toList();
      expect(closed.map((c) => (c.isClosed, c.awardedTo)), [
        (true, TeamSide.b),
        (true, TeamSide.b),
        (true, null),
      ]);
    });

    test('a closed cell cannot be opened again, and only one question at a time', () {
      final cell = game.currentRound.cells[0];
      game = engine.selectCell(game, cell.id);
      expect(() => engine.selectCell(game, game.currentRound.cells[1].id), throwsA(isA<GameEngineException>()));
      game = engine.resolveActiveQuestion(game, const NoWinner());
      expect(() => engine.selectCell(game, cell.id), throwsA(isA<GameEngineException>()));
      expect(() => engine.resolveActiveQuestion(game, const NoWinner()), throwsA(isA<GameEngineException>()));
    });

    test('the question timer counts up and never closes the question', () {
      game = engine.selectCell(game, game.currentRound.cells[0].id);
      game = engine.updateActiveQuestionTimer(game, elapsedSeconds: 3600);
      expect(game.currentRound.activeQuestion?.elapsedSeconds, 3600);
      expect(game.currentRound.activeQuestion, isNotNull);
      game = engine.updateActiveQuestionTimer(game, elapsedSeconds: -5);
      expect(game.currentRound.activeQuestion?.elapsedSeconds, 0);
    });
  });
}
