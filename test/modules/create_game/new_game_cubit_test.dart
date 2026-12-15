import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/catalog_category.dart';
import 'package:hatl3ab/modules/content/models/catalog_section.dart';
import 'package:hatl3ab/modules/content/models/game_package.dart';
import 'package:hatl3ab/modules/content/models/game_settings.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/content/models/localized_text.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/preview_question.dart';
import 'package:hatl3ab/modules/content/repo/catalog_repo.dart';
import 'package:hatl3ab/modules/create_game/bloc/new_game_cubit.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/game/models/online_game.dart';
import 'package:hatl3ab/modules/game/models/online_game_requests.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/games_store/models/game_summary.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';

import '../game/online_game_mapper_test.dart' show serverPayload;

// ---------------------------------------------------------------- fixtures

CatalogCategory category(String id, String section, {String ar = 'فئة', String franco = ''}) => CatalogCategory(
      id: id,
      sectionId: section,
      name: LocalizedText(ar: ar, franco: franco),
      description: const LocalizedText(ar: ''),
      imageUrl: '',
      sort: 0,
    );

/// 2 sections, 8 categories: c0..c7. `c7` has no games left.
final catalog = [
  CatalogSection(id: 's1', name: const LocalizedText(ar: 'رياضة'), sort: 1, categories: [
    category('c0', 's1', ar: 'كورة', franco: 'Kora'),
    category('c1', 's1', ar: 'تنس'),
    category('c2', 's1'),
    category('c3', 's1'),
  ]),
  CatalogSection(id: 's2', name: const LocalizedText(ar: 'تاريخ'), sort: 2, categories: [
    category('c4', 's2', ar: 'حروب'),
    category('c5', 's2'),
    category('c6', 's2'),
    category('c7', 's2'),
  ]),
];

final plays = {for (var i = 0; i < 7; i++) 'c$i': 3, 'c7': 0};

class FakeCatalogRepo implements CatalogRepo {
  final calls = <String>[];
  Either<Failure, List<CatalogSection>> sections = Right(catalog);
  Either<Failure, GameSettings> settings = const Right(GameSettings());
  Either<Failure, Map<String, int>> remaining = Right(plays);
  Either<Failure, PreviewQuestion> preview = const Right(PreviewQuestion(
    id: 'p1',
    categoryId: 'c0',
    question: MediaSet(text: 'مين؟'),
    answer: MediaSet(text: 'هو'),
  ));

  @override
  Future<Either<Failure, List<CatalogSection>>> getSections({bool forceRefresh = false}) async {
    calls.add('getSections $forceRefresh');
    return sections;
  }

  @override
  Future<Either<Failure, List<HomeCategory>>> getHomeCategories() => throw UnimplementedError();

  @override
  Future<Either<Failure, Map<String, int>>> getRemainingPlays() async {
    calls.add('getRemainingPlays');
    return remaining;
  }

  @override
  Future<Either<Failure, PreviewQuestion>> getPreview(String categoryId) async {
    calls.add('getPreview $categoryId');
    return preview;
  }

  @override
  Future<Either<Failure, List<GamePackage>>> getPackages() async => const Right([]);

  @override
  Future<Either<Failure, GameSettings>> getSettings({bool forceRefresh = false}) async {
    calls.add('getSettings $forceRefresh');
    return settings;
  }
}

class FakeOnlineGamesRepo implements OnlineGamesRepo {
  StartGameRequest? started;
  Either<Failure, OnlineGame> startResult = Right(OnlineGame.fromJson(serverPayload()));
  Either<Failure, GameBalance> balance = const Right(GameBalance(paidGames: 2, freeGames: 1));

  @override
  Future<Either<Failure, OnlineGame>> startGame(StartGameRequest request) async {
    started = request;
    return startResult;
  }

  @override
  Future<Either<Failure, GameBalance>> getBalance() async => balance;

  @override
  Future<Either<Failure, OnlineGame>> getGame(String gameId) async => startResult;

  @override
  Future<Either<Failure, DateTime>> saveProgress(GameProgress progress) async => saveResult;

  /// What saving a step answers (the board's offline message).
  Either<Failure, DateTime> saveResult = Right(DateTime.utc(2026, 12, 13));

  @override
  Future<Either<Failure, List<GameSummary>>> listMyGames() => throw UnimplementedError();
}

class FakeGamesRepo implements GamesRepo {
  final saved = <Game>[];

  @override
  Future<Either<Failure, void>> saveGame(Game game) async {
    saved.add(game);
    return const Right(null);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  late FakeCatalogRepo catalogRepo;
  late FakeOnlineGamesRepo onlineRepo;
  late FakeGamesRepo gamesRepo;
  late NewGameCubit cubit;

  setUp(() {
    catalogRepo = FakeCatalogRepo();
    onlineRepo = FakeOnlineGamesRepo();
    gamesRepo = FakeGamesRepo();
    cubit = NewGameCubit(
      catalogRepo: catalogRepo,
      onlineGamesRepo: onlineRepo,
      gamesRepo: gamesRepo,
      random: Random(1),
    );
  });
  tearDown(() => cubit.close());

  /// Loads, picks c0..c5, names the game; helpers are the defaults.
  Future<void> readyToStart() async {
    await cubit.load();
    for (var i = 0; i < 6; i++) {
      cubit.toggleCategory('c$i');
    }
    cubit
      ..setGameName('سهرة')
      ..seedDefaultTeamNames(teamA: 'الفريق الأول', teamB: 'الفريق التاني');
  }

  group('loading', () {
    test('loads the catalog, the numbers, games left and the balance', () async {
      await cubit.load();
      final s = cubit.state;
      expect(s.isLoaded, isTrue);
      expect(s.sections.data, catalog);
      expect(s.config!.categoriesPerGame, const GameSettings().categoriesPerGame);
      expect(s.gamesLeft('c7'), 0);
      expect(s.balance.data, const GameBalance(paidGames: 2, freeGames: 1));
      expect(s.teamAHelpers, hasLength(s.config!.helpersPerTeam));
      expect(s.splitPlayerNames, hasLength(s.config!.defaultSplitPlayers));
    });

    test('a catalog failure fails the load', () async {
      catalogRepo.remaining = const Left(NetworkFailure());
      await cubit.load();
      expect(cubit.state.isLoaded, isFalse);
      expect(cubit.state.sections.failure, const NetworkFailure());
    });

    test('a balance failure does not block the form', () async {
      onlineRepo.balance = const Left(NetworkFailure());
      await cubit.load();
      expect(cubit.state.isLoaded, isTrue);
      expect(cubit.state.balance.failure, const NetworkFailure());
      expect(cubit.state.hasGameToPlay, isTrue);
    });

    test('a home card starts picked, only while it has games left', () async {
      await cubit.load(pick: 'c3');
      expect(cubit.state.selectedCategoryIds, ['c3']);

      final other = NewGameCubit(catalogRepo: catalogRepo, onlineGamesRepo: onlineRepo, gamesRepo: gamesRepo);
      addTearDown(other.close);
      await other.load(pick: 'c7'); // no games left
      expect(other.state.selectedCategoryIds, isEmpty);
      await other.load(pick: 'unknown');
      expect(other.state.selectedCategoryIds, isEmpty);
    });

    test('pull to refresh skips the cache and drops picks with no games left', () async {
      await cubit.load();
      cubit.toggleCategory('c0');
      catalogRepo.remaining = Right({...plays, 'c0': 0});
      await cubit.load(forceRefresh: true);
      expect(catalogRepo.calls, containsAll(['getSections true', 'getSettings true']));
      expect(cubit.state.selectedCategoryIds, isEmpty);
    });
  });

  group('categories', () {
    setUp(() => cubit.load());

    test('search matches Arabic or Franco names and drops empty sections', () {
      cubit.setSearchQuery('kora');
      expect(cubit.state.filteredSections.single.categories.single.id, 'c0');
      cubit.setSearchQuery('حروب');
      expect(cubit.state.filteredSections.single.id, 's2');
    });

    test('toggle: no games left, and the limit per game', () {
      cubit.toggleCategory('c7');
      expect(cubit.state.selectedCategoryIds, isEmpty);
      for (var i = 0; i < 7; i++) {
        cubit.toggleCategory('c$i');
      }
      expect(cubit.state.selectedCategoryIds, hasLength(6));
      cubit.toggleCategory('c0');
      expect(cubit.state.selectedCategoryIds, isNot(contains('c0')));
    });

    test('random fill uses only categories with games left', () {
      cubit.toggleCategory('c4');
      cubit.fillRandomCategories();
      final picked = cubit.state.selectedCategoryIds;
      expect(picked, hasLength(6));
      expect(picked.first, 'c4');
      expect(picked, isNot(contains('c7')));
      expect(picked.toSet(), hasLength(6));
    });

    test('preview of a category', () async {
      await cubit.loadPreview('c0');
      expect(catalogRepo.calls.last, 'getPreview c0');
      expect(cubit.state.previewCategoryId, 'c0');
      expect(cubit.state.preview.data!.id, 'p1');
    });
  });

  group('form', () {
    setUp(() => cubit.load());

    test('helpers: up to the number per team', () {
      final config = cubit.state.config!;
      final first = cubit.state.teamAHelpers.first;
      cubit.toggleHelper(TeamSide.a, first);
      expect(cubit.state.teamAHelpers, hasLength(config.helpersPerTeam - 1));
      final extra = config.availableHelpers.firstWhere((h) => !cubit.state.teamAHelpers.contains(h) && h != first);
      cubit.toggleHelper(TeamSide.a, extra);
      cubit.toggleHelper(TeamSide.a, first);
      expect(cubit.state.teamAHelpers, hasLength(config.helpersPerTeam));
      expect(cubit.state.teamBHelpers, hasLength(config.helpersPerTeam));
    });

    test('default team names never replace typed ones', () {
      cubit.setTeamAName('الأسود');
      cubit.seedDefaultTeamNames(teamA: 'فريق 1', teamB: 'فريق 2');
      expect(cubit.state.teamAName, 'الأسود');
      expect(cubit.state.teamBName, 'فريق 2');
    });

    test('split the teams', () {
      final min = cubit.state.config!.splitPlayersMin;
      cubit.setSplitPlayerCount(min);
      for (var i = 0; i < min; i++) {
        cubit.setSplitPlayerName(i, 'لاعب $i');
      }
      cubit.splitTeams();
      final all = [...cubit.state.teamAPlayers, ...cubit.state.teamBPlayers].map((p) => p.name);
      expect(all.toSet(), {for (var i = 0; i < min; i++) 'لاعب $i'});
      expect(cubit.state.teamAPlayers.length - cubit.state.teamBPlayers.length, inInclusiveRange(0, 1));
    });

    test('splits only when every player is named (spaces are not a name)', () {
      cubit.setSplitPlayerCount(8);
      for (var i = 0; i < 7; i++) {
        cubit.setSplitPlayerName(i, 'لاعب $i');
      }
      expect(cubit.state.canSplit, isFalse, reason: '7 names for 8 players');
      cubit.setSplitPlayerName(7, '   ');
      expect(cubit.state.canSplit, isFalse);
      cubit.splitTeams();
      expect(cubit.state.teamAPlayers, isEmpty);
      cubit.setSplitPlayerName(7, 'لاعب 7');
      expect(cubit.state.canSplit, isTrue);
      cubit.splitTeams();
      expect(cubit.state.teamAPlayers, hasLength(4));
      expect(cubit.state.teamBPlayers, hasLength(4));
    });
  });

  group('start', () {
    test('cannot start until the form is complete', () async {
      await cubit.load();
      expect(cubit.state.canStart, isFalse);
      expect(await cubit.startGame(), isNull);
      expect(onlineRepo.started, isNull);
    });

    test('an empty balance asks for the shop instead', () async {
      onlineRepo.balance = const Right(GameBalance(paidGames: 0, freeGames: 0));
      await readyToStart();
      expect(cubit.state.hasGameToPlay, isFalse);
      expect(cubit.state.canStart, isFalse);
    });

    test('starts on the server, saves on the device, refreshes the balance', () async {
      await readyToStart();
      onlineRepo.balance = const Right(GameBalance(paidGames: 2, freeGames: 0));
      final game = await cubit.startGame();

      final request = onlineRepo.started!;
      expect(request.categoryIds, ['c0', 'c1', 'c2', 'c3', 'c4', 'c5']);
      expect(request.name, 'سهرة');
      expect(request.team1Name, 'الفريق الأول');
      expect(request.team1Helpers, cubit.state.teamAHelpers.map((h) => h.name));
      expect(request.state['players'], isNotNull);

      expect(game!.id, 'server-game-1');
      expect(game.isOnline, isTrue);
      expect(gamesRepo.saved.single.id, 'server-game-1');
      expect(cubit.state.start.data, game);

      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.balance.data!.freeGames, 0);
    });

    test('a refused start shows the error and saves nothing', () async {
      await readyToStart();
      final noBalance = BackendFailure(BackendError.insufficientBalance);
      onlineRepo.startResult = Left(noBalance);
      expect(await cubit.startGame(), isNull);
      expect(cubit.state.start.failure, noBalance);
      expect(gamesRepo.saved, isEmpty);
    });
  });
}
