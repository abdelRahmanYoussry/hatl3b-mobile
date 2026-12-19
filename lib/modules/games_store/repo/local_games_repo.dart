import 'package:dartz/dartz.dart';

import '../../../core/cache/cache_helper.dart';
import '../../../core/constants/cache_keys.dart';
import '../../../core/remote/failure.dart';
import '../../../core/remote/safe_call.dart';
import '../../../core/utils/data_utils.dart';
import '../../game/models/game.dart';
import 'games_repo.dart';

/// Offline [GamesRepo] backed by [CacheHelper] (`SharedPreferences` + JSON).
///
/// Online games belong to the account that started them: a save stamps the
/// signed-in account on the game ([Game.ownerId]), and [listGames] / [loadGame]
/// return only the current account's online games, so two accounts on one
/// device never see each other's games. Offline games are everyone's.
class LocalGamesRepo implements GamesRepo {
  LocalGamesRepo({
    required this.cacheHelper,
    String? Function()? currentUserId,
    DateTime Function()? clock,
  })  : _currentUserId = currentUserId ?? _noUser,
        _clock = clock ?? DateTime.now;

  final CacheHelper cacheHelper;
  final String? Function() _currentUserId;
  final DateTime Function() _clock;

  static String? _noUser() => null;

  /// Listed for the current account: offline games, and online games it owns.
  /// An online game saved before [Game.ownerId] existed is not listed: it
  /// shows only when the server lists it for this account (then it is loaded
  /// by id and stamped on its next save).
  bool _listed(Game game) => !game.isOnline || (game.ownerId != null && game.ownerId == _currentUserId());

  /// Loadable by id: like [_listed], plus online games with no owner yet.
  bool _loadable(Game game) => _listed(game) || (game.isOnline && game.ownerId == null);

  @override
  Future<Either<Failure, void>> saveGame(Game game) {
    return safeCall(() async {
      final rawMap = Map<String, dynamic>.from(validateMap(cacheHelper.get(CacheKeys.games)));
      final userId = _currentUserId();
      final stamped = game.isOnline && game.ownerId == null && userId != null ? game.copyWith(ownerId: userId) : game;
      rawMap[game.id] = stamped.toJson();
      await cacheHelper.put(CacheKeys.games, rawMap);
    });
  }

  @override
  Future<Either<Failure, Game?>> loadGame(String gameId) {
    return safeCall(() async {
      final rawMap = validateMap(cacheHelper.get(CacheKeys.games));
      final entry = rawMap[gameId];
      if (entry is! Map) return null;
      final game = Game.fromJson(Map<String, dynamic>.from(entry));
      return _loadable(game) ? game : null;
    });
  }

  @override
  Future<Either<Failure, List<Game>>> listGames() {
    return safeCall(() async {
      final rawMap = validateMap(cacheHelper.get(CacheKeys.games));
      final games = <Game>[];
      for (final value in rawMap.values) {
        if (value is Map) {
          final game = Game.fromJson(Map<String, dynamic>.from(value));
          if (_listed(game)) games.add(game);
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
