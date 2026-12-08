import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/game/engine/online_game_mapper.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/games_store/bloc/my_games_cubit.dart';
import 'package:hatl3ab/modules/games_store/models/game_summary.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';

import '../game/online_game_mapper_test.dart' show serverPayload;

/// A server game [id] last changed at [updatedAt].
OnlineGame online(String id, String updatedAt) {
  final payload = serverPayload();
  final game = Map<String, dynamic>.of(payload['game'] as Map<String, dynamic>)
    ..['id'] = id
    ..['updated_at'] = updatedAt;
  return OnlineGame.fromJson({...payload, 'game': game});
}

Game device(String id, String updatedAt) => OnlineGameMapper.toGame(online(id, updatedAt));

GameSummary summary(String id, String updatedAt) => GameSummary(
      id: id,
      name: 'سهرة',
      team1Name: 'الأسود',
      team2Name: 'النسور',
      team1Score: 0,
      team2Score: 0,
      status: GameStatus.inProgress,
      isFree: false,
      createdAt: DateTime.parse(updatedAt),
      updatedAt: DateTime.parse(updatedAt),
    );

class FakeOnlineGamesRepo implements OnlineGamesRepo {
  Either<Failure, List<GameSummary>> list = const Right([]);
  final games = <String, OnlineGame>{};
  final fetched = <String>[];
  bool down = false;

  @override
  Future<Either<Failure, List<GameSummary>>> listMyGames() async => down ? const Left(NetworkFailure()) : list;

  @override
  Future<Either<Failure, OnlineGame>> getGame(String gameId) async {
    fetched.add(gameId);
    if (down) return const Left(NetworkFailure());
    return Right(games[gameId]!);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

class MemoryGamesRepo implements GamesRepo {
  final store = <String, Game>{};

  @override
  Future<Either<Failure, void>> saveGame(Game game) async {
    store[game.id] = game;
    return const Right(null);
  }

  @override
  Future<Either<Failure, Game?>> loadGame(String gameId) async => Right(store[gameId]);

  @override
  Future<Either<Failure, List<Game>>> listGames() async =>
      Right(store.values.toList()..sort((a, b) => b.updatedAt.compareTo(a.updatedAt)));

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  late FakeOnlineGamesRepo server;
  late MemoryGamesRepo local;
  late MyGamesCubit cubit;
  late int synced;

  setUp(() {
    server = FakeOnlineGamesRepo();
    local = MemoryGamesRepo();
    synced = 0;
    cubit = MyGamesCubit(onlineGamesRepo: server, gamesRepo: local, syncPending: () async => ++synced);
  });
  tearDown(() => cubit.close());

  group('list', () {
    test('server games merged with the device, newest first; waiting games sync first', () async {
      server.list = Right([summary('g2', '2026-12-05T10:00:00Z'), summary('g1', '2026-12-01T10:00:00Z')]);
      local.store['g1'] = device('g1', '2026-12-01T10:00:00Z');
      local.store['g3'] = device('g3', '2026-12-07T10:00:00Z'); // not on the server yet

      await cubit.load();
      expect(synced, 1);
      final games = cubit.state.games.data;
      expect(games.map((g) => g.id), ['g3', 'g2', 'g1']);
      expect(games[0].onServer, isFalse);
      expect(games[1].onDevice, isFalse);
      expect(games[2].onDevice, isTrue);
      expect(cubit.state.offline, isFalse);
    });

    test('no internet: the device games, marked offline', () async {
      server.down = true;
      local.store['g1'] = device('g1', '2026-12-01T10:00:00Z');
      await cubit.load();
      expect(cubit.state.offline, isTrue);
      expect(cubit.state.games.data.single.id, 'g1');
      expect(cubit.state.games.failure, isNull);
    });
  });

  group('open', () {
    test('a game only on the server is fetched and saved on the device', () async {
      server.list = Right([summary('g1', '2026-12-05T10:00:00Z')]);
      server.games['g1'] = online('g1', '2026-12-05T10:00:00Z');
      await cubit.load();

      final game = await cubit.openGame('g1');
      expect(game!.id, 'g1');
      expect(server.fetched, ['g1']);
      expect(local.store['g1'], isNotNull);
      expect(cubit.state.open.data, game);
    });

    test('the device copy wins when it is as new or newer', () async {
      server.list = Right([summary('g1', '2026-12-05T10:00:00Z')]);
      local.store['g1'] = device('g1', '2026-12-06T10:00:00Z');
      await cubit.load();
      expect((await cubit.openGame('g1'))!.updatedAt, DateTime.parse('2026-12-06T10:00:00Z'));
      expect(server.fetched, isEmpty);
    });

    test('another device played on: the server copy replaces the old one', () async {
      server.list = Right([summary('g1', '2026-12-07T10:00:00Z')]);
      server.games['g1'] = online('g1', '2026-12-07T10:00:00Z');
      local.store['g1'] = device('g1', '2026-12-01T10:00:00Z');
      await cubit.load();
      expect((await cubit.openGame('g1'))!.updatedAt, DateTime.parse('2026-12-07T10:00:00Z'));
      expect(local.store['g1']!.updatedAt, DateTime.parse('2026-12-07T10:00:00Z'));
    });

    test('no internet: the old device copy still opens', () async {
      server.list = Right([summary('g1', '2026-12-07T10:00:00Z')]);
      local.store['g1'] = device('g1', '2026-12-01T10:00:00Z');
      await cubit.load();
      server.down = true;
      expect(await cubit.openGame('g1'), isNotNull);
    });

    test('no internet and nothing on the device: the error', () async {
      server.list = Right([summary('g1', '2026-12-07T10:00:00Z')]);
      await cubit.load();
      server.down = true;
      expect(await cubit.openGame('g1'), isNull);
      expect(cubit.state.open.failure, const NetworkFailure());
      expect(cubit.state.openingId, 'g1');
    });
  });
}
