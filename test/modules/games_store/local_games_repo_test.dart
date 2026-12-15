import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/constants/cache_keys.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

Game _sampleGame(String id, DateTime updatedAt, {String name = 'لعبة'}) {
  return Game(
    id: id,
    name: name,
    categoryIds: const ['c1', 'c2', 'c3', 'c4', 'c5', 'c6'],
    createdAt: DateTime.utc(2026, 11, 1),
    updatedAt: updatedAt,
    currentRound: Round(
      roundNumber: 1,
      teamA: Team(side: TeamSide.a, name: 'A'),
      teamB: Team(side: TeamSide.b, name: 'B'),
      cells: const [],
      currentTurn: TeamSide.a,
    ),
  );
}

void main() {
  late CacheHelper cacheHelper;
  late LocalGamesRepo repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    cacheHelper = CacheHelper(prefs);
    repo = LocalGamesRepo(
      cacheHelper: cacheHelper,
      clock: () => DateTime.utc(2026, 11, 29, 12, 0),
    );
  });

  group('LocalGamesRepo', () {
    test('saves, loads, updates, lists newest first, and deletes games', () async {
      final older = _sampleGame('g1', DateTime.utc(2026, 11, 20), name: 'قديمة');
      final newer = _sampleGame('g2', DateTime.utc(2026, 11, 28), name: 'جديدة');

      await repo.saveGame(older);
      await repo.saveGame(newer);

      final loaded = await repo.loadGame('g1');
      expect(loaded.getOrElse(() => null), older);

      final missing = await repo.loadGame('does-not-exist');
      expect(missing.getOrElse(() => older), isNull);

      final list = (await repo.listGames()).getOrElse(() => []);
      expect(list.map((g) => g.id).toList(), ['g2', 'g1']);

      // Upsert g1 with newer timestamp -> moves to front
      final updated = older.copyWith(name: 'متحدثة', updatedAt: DateTime.utc(2026, 11, 29));
      await repo.saveGame(updated);
      final listAfterUpdate = (await repo.listGames()).getOrElse(() => []);
      expect(listAfterUpdate.map((g) => g.id).toList(), ['g1', 'g2']);
      expect(listAfterUpdate.first.name, 'متحدثة');

      // Delete g2
      await repo.deleteGame('g2');
      final listAfterDelete = (await repo.listGames()).getOrElse(() => []);
      expect(listAfterDelete.map((g) => g.id).toList(), ['g1']);
    });

    test('two accounts on one device: each sees only its own online games', () async {
      String? user = 'u1';
      final accounts = LocalGamesRepo(cacheHelper: cacheHelper, currentUserId: () => user);
      Game online(String id) => Game.fromJson({..._sampleGame(id, DateTime.utc(2026, 12, 1)).toJson(), 'isOnline': true});

      await accounts.saveGame(online('mine'));
      await accounts.saveGame(_sampleGame('offline', DateTime.utc(2026, 12, 2)));
      expect((await accounts.loadGame('mine')).getOrElse(() => null)?.ownerId, 'u1', reason: 'stamped on save');

      user = 'u2';
      expect((await accounts.listGames()).getOrElse(() => []).map((g) => g.id), ['offline']);
      expect((await accounts.loadGame('mine')).getOrElse(() => null), isNull, reason: "another account's game");

      user = null;
      expect((await accounts.listGames()).getOrElse(() => []).map((g) => g.id), ['offline'], reason: 'signed out');

      user = 'u1';
      expect((await accounts.listGames()).getOrElse(() => []).map((g) => g.id), ['offline', 'mine']);
    });

    test('an online game saved before owners existed: loads by id but is not listed', () async {
      final old = Game.fromJson({..._sampleGame('old', DateTime.utc(2026, 12, 1)).toJson(), 'isOnline': true});
      await repo.saveGame(old);
      final accounts = LocalGamesRepo(cacheHelper: cacheHelper, currentUserId: () => 'u1');
      expect((await accounts.listGames()).getOrElse(() => []), isEmpty, reason: 'only when the server lists it');
      final loaded = (await accounts.loadGame('old')).getOrElse(() => null);
      expect(loaded, isNotNull);
      await accounts.saveGame(loaded!);
      expect((await accounts.listGames()).getOrElse(() => []).single.ownerId, 'u1', reason: 'stamped once saved');
    });

    test('records and loads used question history with updated timestamps', () async {
      final t1 = DateTime.utc(2026, 11, 20, 10, 0);
      final t2 = DateTime.utc(2026, 11, 25, 10, 0);

      await repo.recordUsedQuestions(['q1', 'q2'], usedAt: t1);
      await repo.recordUsedQuestions(['q2', 'q3'], usedAt: t2);

      final history = (await repo.loadUsedQuestionHistory()).getOrElse(() => {});
      expect(history['q1'], t1);
      expect(history['q2'], t2);
      expect(history['q3'], t2);
    });

    test('tolerates corrupted cache entries without throwing', () async {
      await cacheHelper.put(CacheKeys.games, {'bad': 'not-a-map'});
      await cacheHelper.put(CacheKeys.usedQuestions, {'q1': 'not-a-date'});

      final listResult = await repo.listGames();
      expect(listResult.isRight(), isTrue);
      expect(listResult.getOrElse(() => []), isEmpty);

      final historyResult = await repo.loadUsedQuestionHistory();
      expect(historyResult.isRight(), isTrue);
      expect(historyResult.getOrElse(() => {}), isEmpty);
    });
  });
}
