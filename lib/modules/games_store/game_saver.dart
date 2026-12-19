import 'package:dartz/dartz.dart';

import '../../core/cache/cache_helper.dart';
import '../../core/constants/cache_keys.dart';
import '../../core/remote/failure.dart';
import '../../core/remote/backend_error.dart';
import '../game/engine/online_game_mapper.dart';
import '../game/models/game.dart';
import '../game/models/game_status.dart';
import 'repo/games_repo.dart';
import 'repo/online_games_repo.dart';

/// Saves a game after every step (spec v0.3, rule 8): on the device first,
/// then, for online games, on the server. When the server can't be reached
/// the game is remembered and sent again by [syncPending], so playing never
/// waits for the internet.
class GameSaver {
  GameSaver({required this.gamesRepo, required this.cacheHelper, this.onlineGamesRepo});

  final GamesRepo gamesRepo;
  final CacheHelper cacheHelper;

  /// `null` when the app runs without Supabase (offline build).
  final OnlineGamesRepo? onlineGamesRepo;

  /// Saves [game]. Left only when the device save fails. Right(true) when the
  /// server has it too (or it is an offline game), Right(false) when it is
  /// waiting to sync.
  Future<Either<Failure, bool>> save(Game game) async {
    final local = await gamesRepo.saveGame(game);
    if (local.isLeft()) return local.map((_) => false);
    if (!game.isOnline || onlineGamesRepo == null) return const Right(true);
    return Right(await _sync(game));
  }

  /// Sends every game still waiting to sync. Returns how many were synced.
  /// Call it on app start and when the internet comes back.
  ///
  /// A game the repo does not give back belongs to another account on this
  /// device (or no one is signed in): it stays waiting until that account
  /// signs in again.
  Future<int> syncPending() async {
    var synced = 0;
    for (final id in _pendingIds()) {
      final loaded = await gamesRepo.loadGame(id);
      final game = loaded.getOrElse(() => null);
      if (game == null) continue;
      if (await _sync(game)) synced++;
    }
    return synced;
  }

  /// Ids of games waiting to sync.
  Set<String> get pendingGameIds => _pendingIds();

  Future<bool> _sync(Game game) async {
    final result = await onlineGamesRepo!.saveProgress(OnlineGameMapper.toProgress(game));
    final done = result.fold(
      // The server already has the final version of a finished game: nothing
      // left to send. Any other failure is retried later.
      (failure) => failure is BackendFailure &&
          failure.error == BackendError.gameFinished &&
          game.status == GameStatus.finished,
      (_) => true,
    );
    await _setPending(game.id, pending: !done);
    return done;
  }

  Set<String> _pendingIds() {
    final raw = cacheHelper.get(CacheKeys.unsyncedGames);
    return raw is List ? raw.map((e) => e.toString()).toSet() : <String>{};
  }

  Future<void> _setPending(String id, {required bool pending}) async {
    final ids = _pendingIds();
    final changed = pending ? ids.add(id) : ids.remove(id);
    if (changed) await cacheHelper.put(CacheKeys.unsyncedGames, ids.toList());
  }
}
