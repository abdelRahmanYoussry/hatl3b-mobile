import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../game/models/game.dart';

/// Persistence contract for saved games and device-local used-question history.
///
/// Offline v1 uses [LocalGamesRepo]; a future backend implementation can
/// replace it via DI without touching cubits or screens.
abstract interface class GamesRepo {
  /// Inserts or updates [game] by its `id`.
  Future<Either<Failure, void>> saveGame(Game game);

  /// Loads a single saved game by [gameId], or `null` if not found (or it is
  /// another account's online game).
  Future<Either<Failure, Game?>> loadGame(String gameId);

  /// Lists the saved games of the current account (and the offline ones),
  /// newest first (`updatedAt` descending).
  Future<Either<Failure, List<Game>>> listGames();

  /// Deletes a saved game by [gameId].
  Future<Either<Failure, void>> deleteGame(String gameId);

  /// Returns the map of `questionId -> lastUsedAt (UTC)`.
  Future<Either<Failure, Map<String, DateTime>>> loadUsedQuestionHistory();

  /// Records [questionIds] as used at [usedAt] (defaults to `DateTime.now().toUtc()`).
  Future<Either<Failure, void>> recordUsedQuestions(
    Iterable<String> questionIds, {
    DateTime? usedAt,
  });
}
