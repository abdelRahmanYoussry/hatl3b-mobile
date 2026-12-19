import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/game/models/online_game_requests.dart';
import 'package:hatl3ab/modules/games_store/game_saver.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/games_store/models/game_summary.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeOnlineGamesRepo implements OnlineGamesRepo {
  final List<GameProgress> saved = [];
  Failure? failWith;

  @override
  Future<Either<Failure, DateTime>> saveProgress(GameProgress progress) async {
    final failure = failWith;
    if (failure != null) return Left(failure);
    saved.add(progress);
    return Right(DateTime.utc(2026, 12, 2));
  }

  @override
  Future<Either<Failure, OnlineGame>> startGame(StartGameRequest request) => throw UnimplementedError();
  @override
  Future<Either<Failure, OnlineGame>> getGame(String gameId) => throw UnimplementedError();
  @override
  Future<Either<Failure, List<GameSummary>>> listMyGames() => throw UnimplementedError();
  @override
  Future<Either<Failure, GameBalance>> getBalance() => throw UnimplementedError();
}

Game game(String id, {bool online = true, GameStatus status = GameStatus.inProgress}) => Game(
      id: id,
      name: 'سهرة',
      categoryIds: const ['c1'],
      createdAt: DateTime.utc(2026, 12, 2),
      updatedAt: DateTime.utc(2026, 12, 2),
      isOnline: online,
      currentRound: Round(
        roundNumber: 1,
        teamA: Team(side: TeamSide.a, name: 'A', score: 200),
        teamB: Team(side: TeamSide.b, name: 'B'),
        cells: const [BoardCell(id: 'slot-0', categoryId: 'c1', questionId: 'q', points: 200, slotIndex: 0, isClosed: true, awardedTo: TeamSide.a)],
        currentTurn: TeamSide.b,
        status: status,
      ),
    );

void main() {
  late LocalGamesRepo local;
  late FakeOnlineGamesRepo online;
  late GameSaver saver;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper(await SharedPreferences.getInstance());
    local = LocalGamesRepo(cacheHelper: cache);
    online = FakeOnlineGamesRepo();
    saver = GameSaver(gamesRepo: local, cacheHelper: cache, onlineGamesRepo: online);
  });

  test('an online game is saved on the device and on the server', () async {
    expect((await saver.save(game('g1'))).getOrElse(() => false), isTrue);
    expect((await local.loadGame('g1')).getOrElse(() => null), isNotNull);
    expect(online.saved.single.gameId, 'g1');
    expect(online.saved.single.cells.single.slot, 0);
    expect(saver.pendingGameIds, isEmpty);
  });

  test('an offline game never goes to the server', () async {
    expect((await saver.save(game('local-1', online: false))).getOrElse(() => false), isTrue);
    expect(online.saved, isEmpty);
  });

  test('no internet: saved on the device, remembered, and sent when syncPending runs', () async {
    online.failWith = const NetworkFailure();
    expect((await saver.save(game('g1'))).getOrElse(() => true), isFalse);
    expect((await local.loadGame('g1')).getOrElse(() => null), isNotNull, reason: 'playing never waits');
    expect(saver.pendingGameIds, {'g1'});

    expect(await saver.syncPending(), 0);
    expect(saver.pendingGameIds, {'g1'});

    online.failWith = null;
    expect(await saver.syncPending(), 1);
    expect(saver.pendingGameIds, isEmpty);
    expect(online.saved.single.gameId, 'g1');
  });

  test('a finished game the server already closed is not retried forever', () async {
    online.failWith = BackendFailure(BackendError.gameFinished);
    expect((await saver.save(game('g1', status: GameStatus.finished))).getOrElse(() => false), isTrue);
    expect(saver.pendingGameIds, isEmpty);
  });

  test("another account's game waits while someone else is signed in, and syncs when it is back", () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper(await SharedPreferences.getInstance());
    String? user = 'u1';
    final accountSaver = GameSaver(
      gamesRepo: LocalGamesRepo(cacheHelper: cache, currentUserId: () => user),
      cacheHelper: cache,
      onlineGamesRepo: online,
    );
    online.failWith = const NetworkFailure();
    await accountSaver.save(game('g1'));
    online.failWith = null;

    user = 'u2';
    expect(await accountSaver.syncPending(), 0);
    expect(accountSaver.pendingGameIds, {'g1'}, reason: 'kept, not dropped');
    expect(online.saved, isEmpty);

    user = 'u1';
    expect(await accountSaver.syncPending(), 1);
    expect(accountSaver.pendingGameIds, isEmpty);
  });

  test('without Supabase (offline build) online games stay local', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper(await SharedPreferences.getInstance());
    final offlineSaver = GameSaver(gamesRepo: LocalGamesRepo(cacheHelper: cache), cacheHelper: cache);
    expect((await offlineSaver.save(game('g1'))).getOrElse(() => false), isTrue);
  });
}
