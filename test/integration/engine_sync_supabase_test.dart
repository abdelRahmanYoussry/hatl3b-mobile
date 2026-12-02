// The engine plays a real server game and syncs it (LOCAL Supabase only: it
// creates and deletes a user).
//
//   flutter test test/integration --dart-define-from-file=env/local.json
@Tags(['supabase'])
library;

import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/game/engine/answer_resolution.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/engine/online_game_mapper.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/game/models/online_game_requests.dart';
import 'package:hatl3ab/modules/games_store/repo/supabase_online_games_repo.dart';
import 'package:supabase/supabase.dart';

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost'));

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

void main() {
  test('engine plays a server game with ambush and bounceBack, saves, and "Continue" restores it', () async {
    final client = SupabaseClient(SupabaseConfig.url, SupabaseConfig.publishableKey,
        authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit));
    final gateway = SupabaseClientGateway(client);
    final account = SupabaseAccountRepo(gateway: gateway);
    final catalog = SupabaseCatalogRepo(gateway: gateway);
    final games = SupabaseOnlineGamesRepo(gateway: gateway);
    final stamp = DateTime.now().millisecondsSinceEpoch;
    valueOf(await account.signUp(SignUpRequest(
      firstName: 'Engine', lastName: 'Sync', email: 'engine_$stamp@example.com', password: 'enginepass1',
      countryCode: '+20', phone: '12${stamp.toString().substring(5)}', birthDate: DateTime(1990, 1, 1), termsAccepted: true,
    )));

    try {
      final config = valueOf(await catalog.getSettings()).toGameConfig();
      final engine = GameEngine(config: config, random: Random(1));
      final categories = [for (final s in valueOf(await catalog.getSections())) ...s.categories];
      final online = valueOf(await games.startGame(StartGameRequest(
        categoryIds: categories.take(config.categoriesPerGame).map((c) => c.id).toList(),
        name: 'Engine night', team1Name: 'A', team2Name: 'B',
        team1Helpers: const ['ambush', 'callFriend', 'twoAnswers'],
        team2Helpers: const ['bounceBack', 'benchPlayer', 'ambush'],
      )));

      var game = OnlineGameMapper.toGame(online);
      final cells = game.currentRound.cells;
      final p0 = cells[0].points, p1 = cells[1].points;

      // A arms an ambush and gets the points: B loses the same.
      game = engine.activateHelper(game, actingTeam: TeamSide.a, helperId: HelperId.ambush);
      game = engine.selectCell(game, cells[0].id);
      game = engine.resolveActiveQuestion(game, const AwardToTeam(TeamSide.a));
      // B bounces the question back to A, and A misses: A loses the points.
      game = engine.selectCell(game, cells[1].id);
      game = engine.activateHelper(game, actingTeam: TeamSide.b, helperId: HelperId.bounceBack);
      game = engine.resolveActiveQuestion(game, const NoWinner());
      // A opens the next question (left open when "saving").
      game = engine.selectCell(game, cells[2].id);

      valueOf(await games.saveProgress(OnlineGameMapper.toProgress(game)));

      final restored = OnlineGameMapper.toGame(valueOf(await games.getGame(game.id)));
      final round = restored.currentRound;
      expect((round.teamA.score, round.teamB.score), (p0 - p1, -p0));
      expect(round.teamA.usedHelpers, {HelperId.ambush});
      expect(round.teamB.usedHelpers, {HelperId.bounceBack});
      expect(round.currentTurn, TeamSide.a);
      expect(round.cells.take(2).map((c) => (c.isClosed, c.awardedTo)), [(true, TeamSide.a), (true, null)]);
      expect(round.activeQuestion?.cellId, cells[2].id);

      // Finish: the server closes the game too.
      valueOf(await games.saveProgress(OnlineGameMapper.toProgress(engine.finishGame(restored))));
      expect(OnlineGameMapper.toGame(valueOf(await games.getGame(game.id))).status, GameStatus.finished);
    } finally {
      valueOf(await account.deleteAccount());
      await client.dispose();
    }
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
