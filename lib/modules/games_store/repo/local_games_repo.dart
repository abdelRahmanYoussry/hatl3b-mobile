import 'package:dartz/dartz.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/constants/cache_keys.dart';
import '../../../core/remote/failure.dart';
import '../../../core/remote/safe_call.dart';
import '../../../core/utils/data_utils.dart';
import '../../game/models/game.dart';
import 'games_repo.dart';

/// Offline [GamesRepo] backed by [CacheHelper] (`SharedPreferences` + JSON).
class LocalGamesRepo implements GamesRepo {
  LocalGamesRepo({
    required this.cacheHelper,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final CacheHelper cacheHelper;
  final DateTime Function() _clock;

  @override
  Future<Either<Failure, void>> saveGame(Game game) {
    return safeCall(() async {
      final rawMap = Map<String, dynamic>.from(validateMap(cacheHelper.get(CacheKeys.games)));
      rawMap[game.id] = game.toJson();
      await cacheHelper.put(CacheKeys.games, rawMap);
    });
  }

  @override
  Future<Either<Failure, Game?>> loadGame(String gameId) {
    return safeCall(() async {
      final rawMap = validateMap(cacheHelper.get(CacheKeys.games));
      final entry = rawMap[gameId];
      if (entry is! Map) return null;
      return Game.fromJson(Map<String, dynamic>.from(entry));
    });
  }

  @override
  Future<Either<Failure, List<Game>>> listGames() {
    return safeCall(() async {
      final rawMap = validateMap(cacheHelper.get(CacheKeys.games));
      final games = <Game>[];
      for (final value in rawMap.values) {
        if (value is Map) {
          games.add(Game.fromJson(Map<String, dynamic>.from(value)));
        }
      }
      games.sort((a, b) {
        final cmp = b.updatedAt.compareTo(a.updatedAt);
        if (cmp != 0) return cmp;
        return b.createdAt.compareTo(a.createdAt);
      });
      return games;
    });
  }

  @override
  Future<Either<Failure, void>> deleteGame(String gameId) {
    return safeCall(() async {
      final rawMap = Map<String, dynamic>.from(validateMap(cacheHelper.get(CacheKeys.games)));
      rawMap.remove(gameId);
      await cacheHelper.put(CacheKeys.games, rawMap);
    });
  }

  @override
  Future<Either<Failure, Map<String, DateTime>>> loadUsedQuestionHistory() {
    return safeCall(() async {
      final rawMap = validateMap(cacheHelper.get(CacheKeys.usedQuestions));
      final history = <String, DateTime>{};
      for (final entry in rawMap.entries) {
        final parsed = DateTime.tryParse(validateString(entry.value));
        if (parsed != null) {
          history[entry.key] = parsed.toUtc();
        }
      }
      return history;
    });
  }

  @override
  Future<Either<Failure, void>> recordUsedQuestions(
    Iterable<String> questionIds, {
    DateTime? usedAt,
  }) {
    return safeCall(() async {
      final rawMap =
          Map<String, dynamic>.from(validateMap(cacheHelper.get(CacheKeys.usedQuestions)));
      final timestamp = (usedAt ?? _clock()).toUtc().toIso8601String();
      for (final id in questionIds) {
        if (id.isNotEmpty) {
          rawMap[id] = timestamp;
        }
      }
      await cacheHelper.put(CacheKeys.usedQuestions, rawMap);
    });
  }
}
