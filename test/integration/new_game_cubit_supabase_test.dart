// Runs AccountCubit and NewGameCubit against a LOCAL Supabase with the seed
// data: a new player signs up, gets the catalog, starts their free game and
// deletes the account. It creates (and deletes) a real user, so never point
// it at the cloud.
//
//   flutter test test/integration --dart-define-from-file=env/local.json
@Tags(['supabase'])
library;

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/content/repo/supabase_catalog_repo.dart';
import 'package:hatl3ab/modules/create_game/bloc/new_game_cubit.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/games_store/bloc/my_games_cubit.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/supabase_online_games_repo.dart';
import 'package:supabase/supabase.dart';

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost'));

/// Keeps saved games in memory (the device store is tested elsewhere).
class MemoryGamesRepo implements GamesRepo {
  final saved = <Game>[];

  @override
  Future<Either<Failure, void>> saveGame(Game game) async {
    saved.add(game);
    return const Right(null);
  }

  @override
  Future<Either<Failure, Game?>> loadGame(String gameId) async =>
      Right(saved.where((g) => g.id == gameId).lastOrNull);

  @override
  Future<Either<Failure, List<Game>>> listGames() async => Right(List.of(saved.reversed));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  test('sign up, load the catalog, start the free game, delete the account', () async {
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.publishableKey,
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    final gateway = SupabaseClientGateway(client);
    final account = AccountCubit(accountRepo: SupabaseAccountRepo(gateway: gateway));
    final games = MemoryGamesRepo();
    final newGame = NewGameCubit(
      catalogRepo: SupabaseCatalogRepo(gateway: gateway),
      onlineGamesRepo: SupabaseOnlineGamesRepo(gateway: gateway),
      gamesRepo: games,
    );
    final stamp = DateTime.now().millisecondsSinceEpoch;

    try {
      await account.restore();
      expect(account.state.isSignedIn, isFalse);

      expect(
        await account.signUp(SignUpRequest(
          firstName: 'Cubit',
          lastName: 'Player',
          email: 'newgame_$stamp@example.com',
          password: 'cubitpass1',
          countryCode: '+20',
          phone: '14${stamp.toString().substring(5)}',
          birthDate: DateTime(1996, 5, 6),
          termsAccepted: true,
        )),
        isTrue,
        reason: '${account.state.actionOf(AccountAction.signUp).failure}',
      );
      expect(account.state.me!.firstName, 'Cubit');

      await newGame.load();
      final s = newGame.state;
      expect(s.isLoaded, isTrue, reason: '${s.sections.failure}');
      expect(s.sections.data, isNotEmpty);
      expect(s.balance.data!.freeGames, greaterThan(0));

      newGame
        ..fillRandomCategories()
        ..setGameName('Cubit night')
        ..seedDefaultTeamNames(teamA: 'Lions', teamB: 'Eagles');
      expect(newGame.state.selectedCategoryIds, hasLength(s.config!.categoriesPerGame));
      expect(newGame.state.canStart, isTrue);

      final game = await newGame.startGame();
      expect(game, isNotNull, reason: '${newGame.state.start.failure}');
      expect(game!.isOnline, isTrue);
      expect(game.currentRound.cells, hasLength(s.config!.categoriesPerGame * 6));
      expect(games.saved.single.id, game.id);

      // The free game is used: the balance refreshes by itself.
      final deadline = DateTime.now().add(const Duration(seconds: 5));
      while (newGame.state.balance.data!.freeGames != 0 && DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      expect(newGame.state.balance.data!.freeGames, 0);

      // "My games" lists it from the server and opens it.
      final myGames = MyGamesCubit(
        onlineGamesRepo: SupabaseOnlineGamesRepo(gateway: gateway),
        gamesRepo: MemoryGamesRepo(),
      );
      await myGames.load();
      expect(myGames.state.games.data.single.id, game.id, reason: '${myGames.state.games.failure}');
      final opened = await myGames.openGame(game.id);
      expect(opened!.currentRound.cells, hasLength(game.currentRound.cells.length));
      await myGames.close();
    } finally {
      // Needs the delete-account Edge Function (edge runtime on); without it
      // the user just stays in the local database.
      await account.deleteAccount();
      await newGame.close();
      await account.close();
      await client.dispose();
    }
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
