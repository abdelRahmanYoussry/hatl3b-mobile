import 'dart:io';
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
import 'package:hatl3ab/modules/game/engine/helpers/helper_strategy.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';

ContentBundle _buildBundle({int perValue = 4}) {
  final categories = List.generate(6, (c) {
    final id = 'cat_$c';
    return Category(
      id: id,
      name: 'Cat $c',
      image: 'media/$id.png',
      description: 'Desc',
      questions: [
        for (final pts in const [200, 400, 600])
          for (var i = 0; i < perValue; i++)
            Question(
              id: '${id}_${pts}_$i',
              points: pts,
              question: MediaSet(text: 'Q $id $pts #$i'),
              answer: MediaSet(text: 'A $id $pts #$i'),
            ),
      ],
    );
  });
  return ContentBundle(sections: [Section(id: 's', name: 'S', categories: categories)]);
}

void main() {
  final bundle = _buildBundle();
  const catIds = ['cat_0', 'cat_1', 'cat_2', 'cat_3', 'cat_4', 'cat_5'];

  Game createGame(
    GameEngine engine, {
    List<HelperId> helpersA = const [HelperId.callFriend, HelperId.ambush, HelperId.bounceBack],
    List<HelperId> helpersB = const [HelperId.benchPlayer, HelperId.twoAnswers, HelperId.bounceBack],
    List<Player> playersA = const [],
    List<Player> playersB = const [],
    Map<String, DateTime> usedHistory = const {},
  }) {
    return engine
        .create(
          id: 'game-1',
          name: 'Test Game',
          categoryIds: catIds,
          content: bundle,
          teamAName: 'Team A',
          teamBName: 'Team B',
          teamAHelpers: helpersA,
          teamBHelpers: helpersB,
          teamAPlayers: playersA,
          teamBPlayers: playersB,
          usedQuestionHistory: usedHistory,
        )
        .game;
  }

  /// The first open cell with [points].
  String cellWith(Game game, int points) =>
      game.currentRound.cells.firstWhere((c) => !c.isClosed && c.points == points).id;

  group('Helper guards', () {
    test('question helpers: not on the board, not by the other team, only picked ones, once each', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);

      expect(() => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend),
          throwsA(isA<GameEngineException>()), reason: 'question helper on the board');

      game = engine.selectCell(game, game.currentRound.cells[0].id);
      expect(() => engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.twoAnswers),
          throwsA(isA<GameEngineException>()), reason: 'not your turn');
      expect(() => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.twoAnswers),
          throwsA(isA<GameEngineException>()), reason: 'not picked');

      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend);
      expect(game.currentRound.teamA.usedHelpers, {HelperId.callFriend});
      expect(() => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend),
          throwsA(isA<GameEngineException>()), reason: 'used once only');
    });

    test('callFriend pauses the question timer and starts the 60s countdown', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.selectCell(game, game.currentRound.cells[0].id);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend);
      final active = game.currentRound.activeQuestion!;
      expect(active.isTimerPaused, isTrue);
      expect(active.callFriendRemainingSeconds, 60);
      expect(active.activeHelpers, [HelperId.callFriend]);
    });

    test('benchPlayer: the other team sits out a player of the asking team, by name when known', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(
        engine,
        helpersA: const [HelperId.benchPlayer, HelperId.ambush, HelperId.bounceBack],
        playersA: const [Player(name: 'كريم'), Player(name: 'منى')],
      );
      game = engine.selectCell(game, game.currentRound.cells[0].id);
      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.benchPlayer),
        throwsA(isA<GameEngineException>()),
        reason: 'not on the own question',
      );
      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.benchPlayer,
            input: const HelperActivationInput(targetPlayerName: 'مش موجود')),
        throwsA(isA<GameEngineException>()),
      );
      final bounced = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);
      expect(
        () => engine.activateHelper(bounced, actingTeam: TeamSide.b, helperId: HelperId.benchPlayer,
            input: const HelperActivationInput(targetPlayerName: 'منى')),
        throwsA(isA<GameEngineException>()),
        reason: 'team B answers it now',
      );
      final named = engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.benchPlayer,
          input: const HelperActivationInput(targetPlayerName: 'منى'));
      expect(named.currentRound.activeQuestion?.benchedPlayerName, 'منى');
      expect(named.currentRound.activeQuestion?.benchedTeam, TeamSide.a);
      expect(named.currentRound.activeQuestion?.benchedBy, TeamSide.b);
      expect(named.currentRound.teamB.usedHelpers, {HelperId.benchPlayer});
      expect(named.currentRound.teamA.usedHelpers, isEmpty);

      var generic = createGame(engine);
      generic = engine.selectCell(generic, generic.currentRound.cells[0].id);
      generic = engine.activateHelper(generic, actingTeam: TeamSide.b, helperId: HelperId.benchPlayer);
      expect(generic.currentRound.activeQuestion?.benchedPlayerName, isNull);
    });
  });

  group('ambush (spec v0.3, section 5)', () {
    test('armed on the board before choosing, applies to that question, never on the question screen', () {
      final engine = GameEngine(config: GameConfig(), random: Random(2));
      var game = createGame(engine);

      game = engine.selectCell(game, cellWith(game, 400));
      expect(() => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush),
          throwsA(isA<GameEngineException>()), reason: 'not on the question screen');
      game = engine.resolveActiveQuestion(game, const NoWinner()); // turn -> B

      expect(() => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush),
          throwsA(isA<GameEngineException>()), reason: 'only on your turn');
      game = engine.selectCell(game, cellWith(game, 200));
      game = engine.resolveActiveQuestion(game, const NoWinner()); // turn -> A

      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      expect(game.currentRound.pendingAmbush, TeamSide.a, reason: 'shown on the team card');
      expect(game.currentRound.teamA.usedHelpers, contains(HelperId.ambush), reason: 'used even if it misses');

      game = engine.selectCell(game, cellWith(game, 600));
      expect(game.currentRound.pendingAmbush, isNull);
      expect(game.currentRound.activeQuestion?.ambushBy, TeamSide.a);
    });

    test('if the ambushing team gets the points, the other team loses the same points', () {
      final engine = GameEngine(config: GameConfig(), random: Random(2));
      var game = createGame(engine);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      game = engine.selectCell(game, cellWith(game, 600));
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.a));
      expect((game.currentRound.teamA.score, game.currentRound.teamB.score), (600, -600));
    });

    test('if the other team or nobody gets the points, the ambush does nothing', () {
      final engine = GameEngine(config: GameConfig(), random: Random(2));

      var toB = createGame(engine);
      toB = engine.activateHelper(toB, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      toB = engine.selectCell(toB, cellWith(toB, 400));
      toB = engine.resolveActiveQuestion(toB, const AwardToTeam(TeamSide.b));
      expect((toB.currentRound.teamA.score, toB.currentRound.teamB.score), (0, 400));

      var nobody = createGame(engine);
      nobody = engine.activateHelper(nobody, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      nobody = engine.selectCell(nobody, cellWith(nobody, 400));
      nobody = engine.resolveActiveQuestion(nobody, const NoWinner());
      expect((nobody.currentRound.teamA.score, nobody.currentRound.teamB.score), (0, 0));
      expect(nobody.currentRound.teamA.usedHelpers, contains(HelperId.ambush));
    });

    test('negative scores are clamped when the config does not allow them', () {
      final engine = GameEngine(config: GameConfig(allowNegativeScore: false), random: Random(2));
      var game = createGame(engine);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      game = engine.selectCell(game, cellWith(game, 200));
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.a));
      expect(game.currentRound.teamB.score, 0);
    });
  });

  group('bounceBack', () {
    test('the other team answers: right -> gains, nobody -> loses (can go negative), the asking team cannot be awarded', () {
      final engine = GameEngine(config: GameConfig(), random: Random(4));
      var game = createGame(engine);
      game = engine.selectCell(game, cellWith(game, 400));
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);
      expect(game.currentRound.activeQuestion?.answeringTeam, TeamSide.b);
      expect(() => engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.a)),
          throwsA(isA<GameEngineException>()));

      final right = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect((right.currentRound.teamA.score, right.currentRound.teamB.score), (0, 400));

      final wrong = engine.resolveActiveQuestion(game, const NoWinner());
      expect((wrong.currentRound.teamA.score, wrong.currentRound.teamB.score), (0, -400));
      expect(wrong.currentRound.cells.firstWhere((c) => c.isClosed).awardedTo, isNull);
    });

    test('an ambush followed by bounceBack does nothing extra (the ambushing team did not answer)', () {
      final engine = GameEngine(config: GameConfig(), random: Random(4));
      var game = createGame(engine);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      game = engine.selectCell(game, cellWith(game, 200));
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect((game.currentRound.teamA.score, game.currentRound.teamB.score), (0, 200));
    });
  });

  group('Manual score adjust, finish, draw', () {
    test('+ / − change the score by 100 and negatives are allowed', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.adjustScore(game, team: TeamSide.a, steps: -2);
      game = engine.adjustScore(game, team: TeamSide.b, steps: 3);
      expect((game.currentRound.teamA.score, game.currentRound.teamB.score), (-200, 300));
      expect(identical(engine.adjustScore(game, team: TeamSide.a, steps: 0), game), isTrue);
    });

    test('the game finishes by itself when all 36 cells are closed, with a winner or a draw', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      for (var i = 0; i < 36; i++) {
        game = engine.selectCell(game, game.currentRound.cells.firstWhere((c) => !c.isClosed).id);
        game = engine.resolveActiveQuestion(game, const NoWinner());
      }
      expect(game.status, GameStatus.finished);
      expect(game.currentRound.isDraw, isTrue);
      expect(() => engine.selectCell(game, game.currentRound.cells[0].id), throwsA(isA<GameEngineException>()));
    });

    test('the End button finishes early, clears the open question and any armed ambush', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.selectCell(game, cellWith(game, 600));
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      game = engine.selectCell(game, cellWith(game, 200)); // B's question
      game = engine.resolveActiveQuestion(game, const NoWinner()); // turn -> A
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);

      final finished = engine.finishGame(game);
      expect(finished.status, GameStatus.finished);
      expect(finished.currentRound.winner, TeamSide.b);
      expect(finished.currentRound.pendingAmbush, isNull);
      expect(() => engine.finishGame(finished), throwsA(isA<GameEngineException>()));
    });
  });

  group('Play again & resume', () {
    test('"Play again" is a new game: new id, fresh unseen questions, same setup, scores from zero', () {
      final engine = GameEngine(config: GameConfig(), random: Random(5));
      var game = createGame(engine, playersA: const [Player(name: 'سارة')]);
      game = engine.adjustScore(game, team: TeamSide.a, steps: 5);
      final round1 = game.currentRound.cells.map((c) => c.questionId).toSet();
      expect(() => engine.replay(game, newId: 'game-2', content: bundle), throwsA(isA<GameEngineException>()));

      game = engine.finishGame(game);
      final history = {for (final id in round1) id: DateTime.utc(2026, 12, 1)};
      final result = engine.replay(game, newId: 'game-2', content: bundle, usedQuestionHistory: history);
      final replay = result.game;

      expect(replay.id, 'game-2');
      expect(replay.replayOf, 'game-1');
      expect(replay.status, GameStatus.inProgress);
      expect(replay.categoryIds, game.categoryIds);
      expect(replay.currentRound.teamA.name, 'Team A');
      expect(replay.currentRound.teamA.players, const [Player(name: 'سارة')]);
      expect(replay.currentRound.teamA.selectedHelpers, game.currentRound.teamA.selectedHelpers);
      expect(replay.currentRound.teamA.score, 0);
      expect(replay.currentRound.teamA.usedHelpers, isEmpty);
      expect(result.pickedQuestionIds.toSet().intersection(round1), isEmpty);
    });

    test('a game saved mid-question resumes with its timer, helpers and ambush', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      game = engine.selectCell(game, cellWith(game, 400));
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend);
      game = engine.updateActiveQuestionTimer(game, elapsedSeconds: 37, callFriendRemainingSeconds: 22);

      final restored = Game.fromJson(game.toJson());
      final active = restored.currentRound.activeQuestion!;
      expect((active.elapsedSeconds, active.callFriendRemainingSeconds, active.isTimerPaused), (37, 22, true));
      expect(active.ambushBy, TeamSide.a);

      var resumed = engine.updateActiveQuestionTimer(restored, isTimerPaused: false, clearCallFriend: true);
      expect(resumed.currentRound.activeQuestion?.isCallFriendActive, isFalse);
      resumed = engine.resolveActiveQuestion(resumed, const AwardToTeam(TeamSide.a));
      expect((resumed.currentRound.teamA.score, resumed.currentRound.teamB.score), (400, -400));
    });

    test('engine and game models contain zero Flutter imports', () {
      for (final dir in [Directory('lib/modules/game/models'), Directory('lib/modules/game/engine')]) {
        for (final entity in dir.listSync(recursive: true).whereType<File>()) {
          if (!entity.path.endsWith('.dart')) continue;
          expect(entity.readAsStringSync().contains('package:flutter/'), isFalse,
              reason: '${entity.path} must be pure Dart with no Flutter imports');
        }
      }
    });
  });
}
