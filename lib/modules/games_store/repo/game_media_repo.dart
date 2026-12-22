import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../game/models/online_game.dart';

/// Keeps a game's questions and their images, videos and sounds on the device
/// so the game opens and plays without internet (the signed URLs from the
/// server expire after 24 hours).
///
/// [LocalGameMediaRepo] stores one folder per game.
abstract interface class GameMediaRepo {
  /// Keeps the questions of [game], as the server gave them.
  Future<Either<Failure, void>> saveGame(OnlineGame game);

  /// The game kept by [saveGame] with the media already on the device, or
  /// `null`. Its scores are the server's from that day: the played game
  /// itself is in `GamesRepo`.
  Future<Either<Failure, OnlineGame?>> loadGame(String gameId);

  /// Downloads the media of [game] that is not on the device yet and returns
  /// the game with local file paths. A file that fails keeps its URL, so the
  /// game never waits on it; call again later to retry. [onProgress] reports
  /// `(done, total)` files.
  ///
  /// Call it without awaiting right after `startGame`/`getGame` to download in
  /// the background.
  Future<Either<Failure, OnlineGame>> downloadGameMedia(
    OnlineGame game, {
    void Function(int done, int total)? onProgress,
  });

  /// Swaps in files already on the device, without downloading (e.g. when the
  /// app reopens a saved game offline).
  Future<Either<Failure, OnlineGame>> useDownloadedMedia(OnlineGame game);

  /// Deletes the questions and media of a finished game.
  Future<Either<Failure, void>> deleteGameMedia(String gameId);

  /// Deletes media of games not touched for [maxAge]. Returns how many games
  /// were cleaned. Call it once on app start.
  Future<Either<Failure, int>> deleteOldMedia({Duration maxAge});
}
