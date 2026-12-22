import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/online_room/models/room.dart';

import '../online_room/room_cubit_test.dart' show FakeRoomRepo;
import '../online_room/room_test_kit.dart' show makeRoom, roomMap;
import '../games_store/my_games_cubit_test.dart' as my show FakeOnlineGamesRepo, MemoryGamesRepo, online, summary;
import 'home_test_kit.dart';

/// The game `room` is played in an online room.
class _RoomGameRepo extends my.FakeOnlineGamesRepo {
  @override
  Future<Either<Failure, OnlineGame>> getGame(String gameId) async =>
      gameId == 'room' ? Left(BackendFailure(BackendError.roomGame)) : super.getGame(gameId);
}

void main() {
  test('shows the server cards in their order', () async {
    final cubit = homeCubit(cards: homeCards());
    await cubit.load();
    expect(cubit.state.categories.data.map((c) => c.id), ['c0', 'c1', 'c2', 'c3', 'c4', 'c5']);
    expect(cubit.state.hasNewCategories, isTrue);
  });

  test('no internet fails (the home shows «النت فصل!»); no server uses the device categories', () async {
    final offline = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(),
      catalogRepo: FakeCatalogRepo(const Left(NetworkFailure())),
    );
    await offline.load();
    expect(offline.state.categories.failure, isA<NetworkFailure>());

    final empty = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(),
      catalogRepo: FakeCatalogRepo(const Right([])),
    );
    await empty.load();
    expect(empty.state.categories.data.first.name.ar, 'محلي 0');
    expect(empty.state.hasNewCategories, isFalse);

    final noServer = homeCubit();
    await noServer.load();
    expect(noServer.state.categories.data, hasLength(HomeCubit.fallbackCount));
  });

  test('shows the last server cards at once, then the server ones', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper(await SharedPreferences.getInstance());
    final online = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(),
      catalogRepo: FakeCatalogRepo(Right(homeCards())),
      cacheHelper: cache,
    );
    await online.load();

    final slow = Completer<Either<Failure, List<HomeCategory>>>();
    final next = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(),
      catalogRepo: FakeCatalogRepo.later(slow.future),
      cacheHelper: cache,
    );
    final loading = next.load();
    await pumpEventQueue();
    expect(next.state.categories.data, homeCards(), reason: 'the saved cards show before the server answers');
    final fresh = homeCards().take(3).toList();
    slow.complete(Right(fresh));
    await loading;
    expect(next.state.categories.data, fresh, reason: 'the server is still asked and its cards replace them');
    expect(next.state.categories.failure, isNull);
  });

  test('finds the newest unfinished game', () async {
    final game = testGame();
    final cubit = homeCubit(games: [game]);
    await cubit.load();
    expect(cubit.state.lastGame?.id, game.id);

    final empty = homeCubit();
    await empty.load();
    expect(empty.state.lastGame, isNull);
  });

  test('a game of an online room is skipped: the next unfinished one shows', () async {
    final server = _RoomGameRepo()
      ..list = Right([my.summary('room', '2026-12-20T10:00:00Z'), my.summary('g2', '2026-12-19T10:00:00Z')])
      ..games['g2'] = my.online('g2', '2026-12-19T10:00:00Z');
    final cubit = HomeCubit(contentRepo: FakeContentRepo(), gamesRepo: my.MemoryGamesRepo(), onlineGamesRepo: server);
    await cubit.loadLastGame(signedIn: true);
    expect(server.fetched, ['g2']);
    expect(cubit.state.lastGame?.id, 'g2');
    await cubit.close();
  });

  test('a running online room comes before the games on this phone; a lobby or signed out does not', () async {
    final rooms = FakeRoomRepo()..myRooms = [makeRoom(), makeRoom(status: 'playing')];
    final cubit = HomeCubit(contentRepo: FakeContentRepo(), gamesRepo: FakeGamesRepo(), roomRepo: rooms);
    await cubit.loadLastGame(signedIn: true);
    expect(cubit.state.room?.status, RoomStatus.playing);
    expect(cubit.state.hasGame, isTrue);

    // The game is over (or the player left it).
    rooms.myRooms = [makeRoom()];
    await cubit.loadLastGame(signedIn: true);
    expect(cubit.state.room, isNull);
    expect(cubit.state.hasGame, isFalse);

    rooms.myRooms = [makeRoom(status: 'playing')];
    await cubit.loadLastGame();
    expect(cubit.state.room, isNull);
    await cubit.close();
  });

  test('two running rooms: the game started last, whatever the server lists first', () async {
    Room started(String id, String at) => Room.fromJson({...roomMap(status: 'playing'), 'id': id, 'started_at': at});
    final rooms = FakeRoomRepo()
      ..myRooms = [started('old', '2026-12-20T22:34:12Z'), started('new', '2026-12-22T17:24:34Z')];
    final cubit = HomeCubit(contentRepo: FakeContentRepo(), gamesRepo: FakeGamesRepo(), roomRepo: rooms);
    await cubit.loadLastGame(signedIn: true);
    expect(cubit.state.room?.id, 'new');
    await cubit.close();
  });

  test('loads the balance only when signed in', () async {
    final cubit = homeCubit(balance: const GameBalance(paidGames: 3, freeGames: 0));
    await cubit.loadBalance(signedIn: false);
    expect(cubit.state.balance.data, isNull);
    expect((cubit.onlineGamesRepo! as FakeBalanceRepo).calls, 0);

    await cubit.loadBalance(signedIn: true);
    expect(cubit.state.balance.data?.total, 3);

    await cubit.loadBalance(signedIn: false);
    expect(cubit.state.balance.data, isNull);
  });
}
