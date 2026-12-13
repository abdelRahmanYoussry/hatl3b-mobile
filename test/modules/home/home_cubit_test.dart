import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'home_test_kit.dart';

void main() {
  test('shows the server cards in their order', () async {
    final cubit = homeCubit(cards: homeCards());
    await cubit.load();
    expect(cubit.state.categories.data.map((c) => c.id), ['c0', 'c1', 'c2', 'c3', 'c4', 'c5']);
    expect(cubit.state.hasNewCategories, isTrue);
  });

  test('falls back to the device categories without the server', () async {
    final offline = HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(),
      catalogRepo: FakeCatalogRepo(const Left(NetworkFailure())),
    );
    await offline.load();
    expect(offline.state.categories.data, hasLength(HomeCubit.fallbackCount));
    expect(offline.state.categories.data.first.name.ar, 'محلي 0');
    expect(offline.state.hasNewCategories, isFalse);

    final noServer = homeCubit();
    await noServer.load();
    expect(noServer.state.categories.data, hasLength(HomeCubit.fallbackCount));
  });

  test('keeps the last server cards and shows them at once, also without internet', () async {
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
    slow.complete(const Left(NetworkFailure()));
    await loading;
    expect(next.state.categories.data, homeCards(), reason: 'no internet keeps the saved cards');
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
