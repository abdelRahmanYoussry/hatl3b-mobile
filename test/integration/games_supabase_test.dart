// Runs SupabaseOnlineGamesRepo against a LOCAL Supabase with the seed data.
// It creates (and deletes) a real user, so never point it at the cloud.
//
//   flutter test test/integration --dart-define-from-file=env/local.json
@Tags(['supabase'])
library;

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/game/models/game_status.dart';
import 'package:hatl3ab/modules/game/models/online_game_requests.dart';
import 'package:hatl3ab/modules/games_store/repo/supabase_online_games_repo.dart';
import 'package:supabase/supabase.dart';

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost'));

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

void main() {
  test('free game: start, save with ambush, continue, finish; then no balance', () async {
    // Plain Dart client: no async storage, so use the implicit flow (the app's
    // supabase_flutter client has storage and the default flow).
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.publishableKey,
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    final gateway = SupabaseClientGateway(client);
    final account = SupabaseAccountRepo(gateway: gateway);
    final catalog = SupabaseCatalogRepo(gateway: gateway);
    final games = SupabaseOnlineGamesRepo(gateway: gateway);

    final stamp = DateTime.now().millisecondsSinceEpoch;
    valueOf(await account.signUp(SignUpRequest(
      firstName: 'Game',
      lastName: 'Tester',
      email: 'game_$stamp@example.com',
      password: 'gamepass1',
      countryCode: '+20',
      phone: '11${stamp.toString().substring(5)}',
      birthDate: DateTime(1995, 3, 4),
      termsAccepted: true,
    )));

    try {
      expect(valueOf(await games.getBalance()).freeGames, 1);

      final settings = valueOf(await catalog.getSettings());
      final helpers = settings.availableHelpers;
      final categoryIds = [
        for (final section in valueOf(await catalog.getSections())) ...section.categories.map((c) => c.id),
      ].take(settings.categoriesPerGame).toList();
      final request = StartGameRequest(
        categoryIds: categoryIds,
        name: 'Integration night',
        team1Name: 'Team A',
        team2Name: 'Team B',
        team1Helpers: ['ambush', helpers[0], helpers[2]],
        team2Helpers: [helpers[3], helpers[4], 'ambush'],
        state: const {'source': 'integration'},
      );

      // Start: the free game, 36 cells with answers, first turn from settings.
      final game = valueOf(await games.startGame(request));
      expect(game.isFree, isTrue);
      expect(game.cells, hasLength(settings.categoriesPerGame * settings.pointValues.length * settings.questionsPerValue));
      expect(game.cells.every((c) => c.question.text.isNotEmpty && c.answer.text.isNotEmpty), isTrue);
      expect(game.categories.map((c) => c.id), categoryIds);
      expect(game.turn, settings.startingTeam == 'team2' ? TeamSide.b : TeamSide.a);
      expect(valueOf(await games.getBalance()).freeGames, 0);

      // Save: team A armed an ambush, two cells closed.
      valueOf(await games.saveProgress(GameProgress(
        gameId: game.id,
        team1Score: 200,
        team2Score: -100,
        turn: TeamSide.b,
        team1UsedHelpers: const ['ambush'],
        team2UsedHelpers: const [],
        pendingAmbush: TeamSide.a,
        state: const {'round': 2},
        cells: [
          CellResult(slot: game.cells[0].slot, isClosed: true, awardedTo: TeamSide.a),
          CellResult(slot: game.cells[1].slot, isClosed: true),
        ],
      )));

      // A helper the team did not pick is rejected.
      expect(
        errorOf(await games.saveProgress(GameProgress(
          gameId: game.id,
          team1Score: 200,
          team2Score: -100,
          turn: TeamSide.b,
          team1UsedHelpers: [helpers[3]],
          team2UsedHelpers: const [],
        ))),
        BackendError.invalidHelperUsage,
      );

      // Continue: everything came back.
      final reloaded = valueOf(await games.getGame(game.id));
      expect(reloaded.team1Score, 200);
      expect(reloaded.team2Score, -100);
      expect(reloaded.turn, TeamSide.b);
      expect(reloaded.pendingAmbush, TeamSide.a);
      expect(reloaded.state, {'round': 2});
      expect((reloaded.cells[0].isClosed, reloaded.cells[0].awardedTo), (true, TeamSide.a));
      expect((reloaded.cells[1].isClosed, reloaded.cells[1].awardedTo), (true, null));
      expect(reloaded.cells[2].isClosed, isFalse);

      // No balance left for a second game; "play again" needs a finished game.
      expect(errorOf(await games.startGame(request)), BackendError.insufficientBalance);
      final replay = StartGameRequest(
        categoryIds: request.categoryIds,
        name: request.name,
        team1Name: request.team1Name,
        team2Name: request.team2Name,
        team1Helpers: request.team1Helpers,
        team2Helpers: request.team2Helpers,
        replayOf: game.id,
      );
      expect(errorOf(await games.startGame(replay)), BackendError.invalidReplay);

      // Finish, then it can't be saved again; it shows in "My games".
      valueOf(await games.saveProgress(GameProgress(
        gameId: game.id,
        team1Score: 200,
        team2Score: -100,
        turn: TeamSide.b,
        team1UsedHelpers: const ['ambush'],
        team2UsedHelpers: const [],
        finish: true,
      )));
      expect(
        errorOf(await games.saveProgress(GameProgress(
          gameId: game.id,
          team1Score: 0,
          team2Score: 0,
          turn: TeamSide.a,
          team1UsedHelpers: const ['ambush'],
          team2UsedHelpers: const [],
        ))),
        BackendError.gameFinished,
      );
      // "Play again" on the finished game is a paid game: no balance.
      expect(errorOf(await games.startGame(replay)), BackendError.insufficientBalance);

      final mine = valueOf(await games.listMyGames());
      expect(mine.single.id, game.id);
      expect(mine.single.status, GameStatus.finished);
    } finally {
      valueOf(await account.deleteAccount());
      await client.dispose();
    }
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
