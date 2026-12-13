import 'package:dartz/dartz.dart';

import '../../../core/remote/failure.dart';
import '../../../core/remote/supabase_call.dart';
import '../../../core/remote/supabase_gateway.dart';
import '../../../core/utils/data_utils.dart';
import '../../content/models/preview_question.dart';
import '../../content/repo/supabase_catalog_repo.dart';
import '../../game/models/online_game.dart';
import '../../game/models/online_game_requests.dart';
import '../models/game_balance.dart';
import '../models/game_summary.dart';
import 'online_games_repo.dart';

/// [OnlineGamesRepo] backed by the `start_game`, `get_game`,
/// `save_game_progress` and `get_balance` RPCs and the `games` table.
class SupabaseOnlineGamesRepo implements OnlineGamesRepo {
  SupabaseOnlineGamesRepo({required this.gateway});

  final SupabaseGateway gateway;

  /// Signed media URLs must outlive a long game night.
  static const Duration gameMediaUrlLifetime = Duration(hours: 24);

  @override
  Future<Either<Failure, OnlineGame>> startGame(StartGameRequest request) {
    return supabaseCall(() async => _toGame(await gateway.rpc('start_game', params: request.toParams())));
  }

  @override
  Future<Either<Failure, OnlineGame>> getGame(String gameId) {
    return supabaseCall(() async => _toGame(await gateway.rpc('get_game', params: {'p_game_id': gameId})));
  }

  @override
  Future<Either<Failure, DateTime>> saveProgress(GameProgress progress) {
    return supabaseCall(() async {
      final updatedAt = await gateway.rpc('save_game_progress', params: progress.toParams());
      return DateTime.tryParse(validateString(updatedAt)) ?? DateTime.now().toUtc();
    });
  }

  @override
  Future<Either<Failure, List<GameSummary>>> listMyGames() {
    return supabaseCall(() async {
      final userId = gateway.currentUserId;
      if (userId == null || userId.isEmpty) throw const UnauthorizedFailure();
      final rows = await gateway.select('games', columns: GameSummary.columns, eq: {'user_id': userId});
      String imageUrl(String path) =>
          gateway.publicStorageUrl(SupabaseCatalogRepo.categoryImagesBucket, path);
      final games = rows.map((row) => GameSummary.fromJson(row, imageUrl: imageUrl)).toList()
        ..sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
      return List.unmodifiable(games);
    });
  }

  @override
  Future<Either<Failure, GameBalance>> getBalance() {
    return supabaseCall(() async => GameBalance.fromJson(validateMap(await gateway.rpc('get_balance'))));
  }

  /// Parses a game payload and signs all its question media in one request.
  Future<OnlineGame> _toGame(dynamic payload) async {
    final json = validateMap(payload);
    final cells = json['cells'] is List ? json['cells'] as List : const [];
    final paths = {for (final cell in cells) ...mediaPathsOf(validateMap(cell))}.toList();
    final urls = await gateway.signedStorageUrls(
      SupabaseCatalogRepo.questionMediaBucket,
      paths,
      expiresIn: gameMediaUrlLifetime,
    );
    return OnlineGame.fromJson(
      json,
      categoryImageUrl: (path) => gateway.publicStorageUrl(SupabaseCatalogRepo.categoryImagesBucket, path),
      mediaUrls: urls,
    );
  }
}
