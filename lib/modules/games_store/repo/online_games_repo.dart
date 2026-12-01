import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../game/models/online_game.dart';
import '../../game/models/online_game_requests.dart';
import '../models/game_balance.dart';
import '../models/game_summary.dart';

/// Games on the backend: start (uses the free game or 1 paid game), reload,
/// sync progress, "My games" and the games balance.
///
/// [SupabaseOnlineGamesRepo] talks to Supabase. The local [GamesRepo] keeps
/// working for offline saves until the screens move to this repo.
abstract interface class OnlineGamesRepo {
  /// Starts a game and returns it with all its questions and answers.
  Future<Either<Failure, OnlineGame>> startGame(StartGameRequest request);

  /// Reloads a game ("Continue", or another device). Free.
  Future<Either<Failure, OnlineGame>> getGame(String gameId);

  /// Saves scores, turn, helpers and cell results. Returns the server's
  /// `updated_at`.
  Future<Either<Failure, DateTime>> saveProgress(GameProgress progress);

  /// The user's games, newest first (`updatedAt` descending).
  Future<Either<Failure, List<GameSummary>>> listMyGames();

  Future<Either<Failure, GameBalance>> getBalance();
}
