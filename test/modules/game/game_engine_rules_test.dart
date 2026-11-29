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
    ScoringMode scoringMode = ScoringMode.currentTeamOnly,
    int? timerSeconds = 60,
    List<HelperId> helpersA = const [
      HelperId.callFriend,
      HelperId.twoAnswers,
      HelperId.bounceBack,
    ],
    List<HelperId> helpersB = const [
      HelperId.benchPlayer,
      HelperId.twoAnswers,
      HelperId.bounceBack,
    ],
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
          timerSeconds: timerSeconds,
          scoringMode: scoringMode,
          usedQuestionHistory: usedHistory,
        )
        .game;
  }

  group('Helper guards & strategies', () {
    test('blocks helper on board (no active question), wrong team, unselected, and reuse', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);

      // Blocked on board (no active question)
      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.twoAnswers),
        throwsA(isA<GameEngineException>()),
      );

      // Open question (Team A's turn)
      game = engine.selectCell(game, game.currentRound.cells[0].id);

      // Blocked for wrong team (Team B cannot use helpers on Team A's turn)
      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.twoAnswers),
        throwsA(isA<GameEngineException>()),
      );

      // Blocked if team did not select that helper (Team A did not pick benchPlayer)
      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.benchPlayer),
        throwsA(isA<GameEngineException>()),
      );

      // Valid use of twoAnswers by Team A
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.twoAnswers);
      expect(game.currentRound.activeQuestion?.activeHelpers, [HelperId.twoAnswers]);
      expect(game.currentRound.teamA.usedHelpers, contains(HelperId.twoAnswers));

      // Resolve, advance through Team B's turn, back to Team A -> reuse blocked
      game = engine.resolveActiveQuestion(game, const WrongAnswer());
      game = engine.selectCell(game, game.currentRound.cells[1].id);
      game = engine.resolveActiveQuestion(game, const WrongAnswer());
      game = engine.selectCell(game, game.currentRound.cells[2].id);

      expect(
        () => engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.twoAnswers),
        throwsA(isA<GameEngineException>()),
      );
    });

    test('callFriend pauses main timer and starts config.callFriendSeconds countdown', () {
      final config = GameConfig(callFriendSeconds: 45);
      final engine = GameEngine(config: config, random: Random(1));
      var game = createGame(engine);

      game = engine.selectCell(game, game.currentRound.cells[0].id);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend);

      final active = game.currentRound.activeQuestion!;
      expect(active.isTimerPaused, isTrue);
      expect(active.callFriendRemainingSeconds, 45);
      expect(active.activeHelpers, contains(HelperId.callFriend));
    });

    test('benchPlayer picks opposing player when players exist, or uses generic banner otherwise', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));

      // Case 1: opposing team has players
      var withPlayers = createGame(
        engine,
        helpersA: const [HelperId.benchPlayer, HelperId.callFriend, HelperId.twoAnswers],
        playersB: const [Player(name: 'أحمد'), Player(name: 'مريم')],
      );
      withPlayers = engine.selectCell(withPlayers, withPlayers.currentRound.cells[0].id);

      // Missing player name rejected
      expect(
        () => engine.activateHelper(
          withPlayers,
          actingTeam: TeamSide.a,
          helperId: HelperId.benchPlayer,
        ),
        throwsA(isA<GameEngineException>()),
      );

      // Unknown player name rejected
      expect(
        () => engine.activateHelper(
          withPlayers,
          actingTeam: TeamSide.a,
          helperId: HelperId.benchPlayer,
          input: const HelperActivationInput(targetPlayerName: 'غير موجود'),
        ),
        throwsA(isA<GameEngineException>()),
      );

      // Valid player name accepted
      withPlayers = engine.activateHelper(
        withPlayers,
        actingTeam: TeamSide.a,
        helperId: HelperId.benchPlayer,
        input: const HelperActivationInput(targetPlayerName: 'مريم'),
      );
      expect(withPlayers.currentRound.activeQuestion?.benchedPlayerName, 'مريم');

      // Case 2: opposing team has no players -> generic banner (null name)
      var withoutPlayers = createGame(
        engine,
        helpersA: const [HelperId.benchPlayer, HelperId.callFriend, HelperId.twoAnswers],
      );
      withoutPlayers = engine.selectCell(withoutPlayers, withoutPlayers.currentRound.cells[0].id);
      withoutPlayers = engine.activateHelper(
        withoutPlayers,
        actingTeam: TeamSide.a,
        helperId: HelperId.benchPlayer,
      );
      expect(withoutPlayers.currentRound.activeQuestion?.benchedPlayerName, isNull);
      expect(withoutPlayers.currentRound.activeQuestion?.activeHelpers, contains(HelperId.benchPlayer));
    });
  });

  group('bounceBack in both scoring modes', () {
    test('currentTeamOnly: opponent gains points if correct, loses points (can go negative) if wrong', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));

      // Correct case
      var g1 = createGame(engine, scoringMode: ScoringMode.currentTeamOnly);
      final cell400 = g1.currentRound.cells.firstWhere((c) => c.points == 400);
      g1 = engine.selectCell(g1, cell400.id);
      g1 = engine.activateHelper(g1, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);
      expect(g1.currentRound.activeQuestion?.isBouncedBack, isTrue);
      expect(g1.currentRound.activeQuestion?.answeringTeam, TeamSide.b);

      g1 = engine.resolveActiveQuestion(g1, const CorrectAnswer());
      expect(g1.currentRound.teamA.score, 0);
      expect(g1.currentRound.teamB.score, 400);
      expect(g1.currentRound.currentTurn, TeamSide.b);

      // Wrong case -> Team B loses 400 (goes to -400)
      var g2 = createGame(engine, scoringMode: ScoringMode.currentTeamOnly);
      g2 = engine.selectCell(g2, cell400.id);
      g2 = engine.activateHelper(g2, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);
      g2 = engine.resolveActiveQuestion(g2, const WrongAnswer());
      expect(g2.currentRound.teamA.score, 0);
      expect(g2.currentRound.teamB.score, -400);
      expect(g2.currentRound.currentTurn, TeamSide.b);
    });

    test('anyTeam: opponent gains on AwardToTeam(opponent), loses on NoWinner, blocks awarding asking team', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine, scoringMode: ScoringMode.anyTeam);
      final cell600 = game.currentRound.cells.firstWhere((c) => c.points == 600);

      game = engine.selectCell(game, cell600.id);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.bounceBack);

      // Cannot award Team A when Team A bounced it to Team B
      expect(
        () => engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.a)),
        throwsA(isA<GameEngineException>()),
      );

      // Awarding Team B gives +600
      final won = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.b));
      expect(won.currentRound.teamB.score, 600);
      expect(won.currentRound.teamA.score, 0);

      // NoWinner deducts -600 from Team B
      final lost = engine.resolveActiveQuestion(game, const NoWinner());
      expect(lost.currentRound.teamB.score, -600);
      expect(lost.currentRound.teamA.score, 0);
    });
  });

  group('Manual score adjust, negatives, finish, draw, auto-finish', () {
    test('manual adjust uses config.scoreStep and respects allowNegativeScore', () {
      final allowNegEngine = GameEngine(config: GameConfig(allowNegativeScore: true), random: Random(1));
      var g1 = createGame(allowNegEngine);
      g1 = allowNegEngine.adjustScore(g1, team: TeamSide.a, steps: -1);
      expect(g1.currentRound.teamA.score, -100);
      g1 = allowNegEngine.adjustScore(g1, team: TeamSide.a, steps: 3);
      expect(g1.currentRound.teamA.score, 200);

      final clampEngine = GameEngine(config: GameConfig(allowNegativeScore: false), random: Random(1));
      var g2 = createGame(clampEngine);
      g2 = clampEngine.adjustScore(g2, team: TeamSide.a, steps: -2);
      expect(g2.currentRound.teamA.score, 0);
    });

    test('auto-finishes when all 36 cells are resolved and detects winner or draw', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine, scoringMode: ScoringMode.currentTeamOnly);

      // Resolve all 36 cells as Wrong -> 0 vs 0 -> draw
      for (final cell in List.of(game.currentRound.cells)) {
        game = engine.selectCell(game, cell.id);
        game = engine.resolveActiveQuestion(game, const WrongAnswer());
      }

      expect(game.status, GameStatus.finished);
      expect(game.currentRound.allCellsClosed, isTrue);
      expect(game.currentRound.winner, isNull);
      expect(game.currentRound.isDraw, isTrue);

      // Further actions blocked once finished
      expect(() => engine.finishGame(game), throwsA(isA<GameEngineException>()));
      expect(
        () => engine.adjustScore(game, team: TeamSide.a, steps: 1),
        throwsA(isA<GameEngineException>()),
      );
    });

    test('manual finishGame clears activeQuestion and determines winner', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.adjustScore(game, team: TeamSide.b, steps: 2);
      game = engine.selectCell(game, game.currentRound.cells[0].id);

      game = engine.finishGame(game);
      expect(game.status, GameStatus.finished);
      expect(game.currentRound.activeQuestion, isNull);
      expect(game.currentRound.winner, TeamSide.b);
      expect(game.currentRound.isDraw, isFalse);
    });
  });

  group('Replay & resume mid-question', () {
    test('replay picks new unseen questions, resets scores/helpers, keeps setup, increments timesPlayed', () {
      final engine = GameEngine(config: GameConfig(), random: Random(7));
      final round1 = engine.create(
        id: 'g-replay',
        name: 'سهرة',
        categoryIds: catIds,
        content: bundle,
        teamAName: 'الأول',
        teamBName: 'التاني',
        teamAHelpers: const [HelperId.callFriend, HelperId.twoAnswers, HelperId.bounceBack],
        teamBHelpers: const [HelperId.benchPlayer, HelperId.twoAnswers, HelperId.bounceBack],
        teamAPlayers: const [Player(name: 'علي')],
        teamBPlayers: const [Player(name: 'نور')],
        timerSeconds: 90,
      );

      var game = round1.game;
      final round1Ids = round1.pickedQuestionIds.toSet();
      final history = {
        for (final qId in round1Ids) qId: DateTime.utc(2026, 11, 29, 10, 0),
      };

      // Use a helper, score points, finish
      game = engine.selectCell(game, game.currentRound.cells[0].id);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.twoAnswers);
      game = engine.resolveActiveQuestion(game, const CorrectAnswer());

      // Replaying an in-progress game must throw
      expect(
        () => engine.replay(game, content: bundle, usedQuestionHistory: history),
        throwsA(isA<GameEngineException>()),
      );

      game = engine.finishGame(game);

      final replayed = engine.replay(game, content: bundle, usedQuestionHistory: history);
      final g2 = replayed.game;

      expect(g2.id, game.id);
      expect(g2.name, game.name);
      expect(g2.categoryIds, game.categoryIds);
      expect(g2.timerSeconds, 90);
      expect(g2.timesPlayed, 2);
      expect(g2.status, GameStatus.inProgress);
      expect(g2.currentRound.roundNumber, 2);
      expect(g2.currentRound.teamA.score, 0);
      expect(g2.currentRound.teamB.score, 0);
      expect(g2.currentRound.teamA.usedHelpers, isEmpty);
      expect(g2.currentRound.teamB.usedHelpers, isEmpty);
      expect(g2.currentRound.teamA.players, const [Player(name: 'علي')]);
      expect(g2.currentRound.teamB.players, const [Player(name: 'نور')]);
      expect(g2.currentRound.currentTurn, TeamSide.a);

      // All 36 questions in round 2 should be unseen (zero overlap with round 1)
      expect(replayed.pickedQuestionIds.toSet().intersection(round1Ids), isEmpty);
    });

    test('can persist and resume mid-question without losing timer or helper state', () {
      final engine = GameEngine(config: GameConfig(), random: Random(1));
      var game = createGame(engine);
      game = engine.selectCell(game, game.currentRound.cells[0].id);
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.callFriend);
      game = engine.updateActiveQuestionTimer(
        game,
        remainingSeconds: 37,
        isTimerPaused: true,
        callFriendRemainingSeconds: 22,
      );

      // Simulate persistence round-trip
      final restored = Game.fromJson(game.toJson());
      expect(restored.currentRound.activeQuestion?.remainingSeconds, 37);
      expect(restored.currentRound.activeQuestion?.callFriendRemainingSeconds, 22);
      expect(restored.currentRound.activeQuestion?.isTimerPaused, isTrue);

      // Close callFriend, resume timer, then resolve
      var resumed = engine.updateActiveQuestionTimer(
        restored,
        isTimerPaused: false,
        clearCallFriend: true,
      );
      expect(resumed.currentRound.activeQuestion?.isCallFriendActive, isFalse);
      expect(resumed.currentRound.activeQuestion?.isTimerPaused, isFalse);

      resumed = engine.resolveActiveQuestion(resumed, const CorrectAnswer());
      expect(resumed.currentRound.activeQuestion, isNull);
      expect(resumed.currentRound.teamA.score, game.currentRound.cells[0].points);
    });

    test('engine and game models contain zero Flutter imports', () {
      final dirs = [
        Directory('lib/modules/game/models'),
        Directory('lib/modules/game/engine'),
      ];
      for (final dir in dirs) {
        for (final entity in dir.listSync(recursive: true).whereType<File>()) {
          if (!entity.path.endsWith('.dart')) continue;
          final source = entity.readAsStringSync();
          expect(
            source.contains('package:flutter/'),
            isFalse,
            reason: '${entity.path} must be pure Dart with no Flutter imports',
          );
        }
      }
    });
  });
}
