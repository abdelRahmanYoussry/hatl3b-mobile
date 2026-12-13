import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/modules/content/models/game_settings.dart';
import 'package:hatl3ab/modules/game/engine/answer_resolution.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/engine/online_game_mapper.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';

/// A server game payload like `start_game` returns (6 categories x 6 cells).
Map<String, dynamic> serverPayload({Map<String, dynamic> state = const {}, String status = 'active'}) {
  final cells = <Map<String, dynamic>>[];
  for (var c = 0; c < 6; c++) {
    for (final value in const [200, 400, 600]) {
      for (var i = 0; i < 2; i++) {
        cells.add({
          'slot': cells.length,
          'category_id': 'cat-$c',
          'value': value,
          'question_id': 'q-$c-$value-$i',
          'question_text': 'سؤال',
          'question_media_type': 'none',
          'answer_text': 'إجابة',
          'answer_media_type': 'none',
          'answered_by': cells.isEmpty ? 'team2' : null,
        });
      }
    }
  }
  return {
    'game': {
      'id': 'server-game-1', 'name': 'سهرة', 'team1_name': 'الأسود', 'team2_name': 'النسور',
      'team1_score': 0, 'team2_score': 200, 'turn': 'team1', 'status': status, 'is_free': true,
      'team1_helpers': ['callFriend', 'ambush', 'twoAnswers'], 'team2_helpers': ['benchPlayer', 'bounceBack', 'ambush'],
      'team1_used_helpers': <String>[], 'team2_used_helpers': ['bounceBack'], 'pending_ambush': null,
      'state': state, 'updated_at': '2026-12-02T10:00:00Z',
    },
    'categories': [for (var c = 5; c >= 0; c--) {'position': c, 'id': 'cat-$c', 'name_ar': 'فئة $c', if (c == 2) 'mode': 'acting'}],
    'cells': cells.reversed.toList(),
  };
}

void main() {
  test('a server game knows which categories are acting', () {
    final online = OnlineGame.fromJson(serverPayload());
    final acting = online.categories.where((c) => c.mode == CategoryMode.acting).map((c) => c.id);
    expect(acting, ['cat-2']);
    expect(online.categories.where((c) => c.mode.isActing), hasLength(1));
  });

  test('a server game becomes an engine game the engine can play', () {
    final game = OnlineGameMapper.toGame(OnlineGame.fromJson(serverPayload()));

    expect(game.id, 'server-game-1');
    expect(game.isOnline, isTrue);
    expect(game.categoryIds, ['cat-0', 'cat-1', 'cat-2', 'cat-3', 'cat-4', 'cat-5']);
    final round = game.currentRound;
    expect(round.cells, hasLength(36));
    expect(round.cells.first.id, 'slot-0');
    expect((round.cells.first.isClosed, round.cells.first.awardedTo), (true, TeamSide.b));
    expect(round.cells.where((c) => c.categoryId == 'cat-0' && c.points == 200).map((c) => c.slotIndex), [0, 1]);
    expect((round.teamA.name, round.teamB.score), ('الأسود', 200));
    expect(round.teamA.selectedHelpers, [HelperId.callFriend, HelperId.ambush, HelperId.twoAnswers]);
    expect(round.teamB.usedHelpers, {HelperId.bounceBack});
    expect(round.currentTurn, TeamSide.a);

    final engine = GameEngine(config: GameConfig(), random: Random(1));
    var played = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
    played = engine.selectCell(played, 'slot-5');
    played = engine.resolveActiveQuestion(played, const AwardToTeam(TeamSide.a));
    expect((played.currentRound.teamA.score, played.currentRound.teamB.score), (600, -400));
  });

  test('progress sent to the server, and "Continue" restores players and the open question', () {
    final engine = GameEngine(config: GameConfig(), random: Random(1));
    var game = OnlineGameMapper.toGame(OnlineGame.fromJson(serverPayload()));
    game = game.copyWith(
      currentRound: game.currentRound.copyWith(
        teamA: game.currentRound.teamA.copyWith(players: const [Player(name: 'سارة')]),
      ),
    );
    game = engine.selectCell(game, 'slot-1');
    game = engine.resolveActiveQuestion(game, const NoWinner()); // turn -> B
    game = engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.ambush);
    game = engine.selectCell(game, 'slot-7');

    final progress = OnlineGameMapper.toProgress(game);
    final params = progress.toParams();
    expect(params['p_game_id'], 'server-game-1');
    expect(params['p_turn'], 'team2');
    expect(params['p_team2_used_helpers'], ['ambush', 'bounceBack']);
    expect(params['p_pending_ambush'], isNull, reason: 'the ambush moved to the open question');
    expect(params['p_answers'], [
      {'slot': 0, 'answered_by': 'team2'},
      {'slot': 1, 'answered_by': 'nobody'},
    ]);
    expect(params['p_finish'], isFalse);

    // The server returns what we saved; the snapshot brings back the rest.
    final payload = serverPayload(state: progress.state!);
    final restored = OnlineGameMapper.toGame(OnlineGame.fromJson(payload));
    expect(restored.currentRound.teamA.players, const [Player(name: 'سارة')]);
    expect(restored.currentRound.activeQuestion?.cellId, 'slot-7');
    expect(restored.currentRound.activeQuestion?.ambushBy, TeamSide.b);
  });

  test('a finished game is sent with finish = true and restored with its winner', () {
    final engine = GameEngine(config: GameConfig(), random: Random(1));
    final finished = engine.finishGame(OnlineGameMapper.toGame(OnlineGame.fromJson(serverPayload())));
    expect(OnlineGameMapper.toProgress(finished).finish, isTrue);

    final restored = OnlineGameMapper.toGame(OnlineGame.fromJson(serverPayload(status: 'finished')));
    expect(restored.status, GameStatus.finished);
    expect(restored.currentRound.winner, TeamSide.b);
  });

  test('server settings become the engine config', () {
    final config = GameSettings.fromRows([
      {'key': 'available_helpers', 'value': ['callFriend', 'ambush', 'newHelperTheAppDoesNotKnow']},
      {'key': 'helpers_per_team', 'value': 2},
      {'key': 'score_step', 'value': 50},
      {'key': 'starting_team', 'value': 'team2'},
      {'key': 'call_friend_seconds', 'value': 45},
      {'key': 'question_warn_seconds', 'value': 90},
    ]).toGameConfig();

    expect(config.availableHelpers, [HelperId.callFriend, HelperId.ambush]);
    expect(config.helpersPerTeam, 2);
    expect(config.scoreStep, 50);
    expect(config.startingTeam, TeamSide.b);
    expect(config.callFriendSeconds, 45);
    expect(config.questionWarnSeconds, 90);
    expect(config.totalQuestionsPerGame, 36);
    expect(GameSettings.fromRows(const []).toGameConfig().questionWarnSeconds, 60,
        reason: 'an older server without the key keeps the 60-second default');
  });
}
