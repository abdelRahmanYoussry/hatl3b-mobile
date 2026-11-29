import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/content/repo/content_repo.dart';
import 'package:hatl3ab/modules/create_game/bloc/create_game_cubit.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeContentRepo implements ContentRepo {
  _FakeContentRepo(this.bundle);

  final ContentBundle bundle;

  @override
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false}) async =>
      Right(bundle);
}

ContentBundle _buildBundle() {
  Category cat(String id, String name, {int perValue = 4}) => Category(
        id: id,
        name: name,
        image: 'media/$id.png',
        description: 'وصف $name',
        questions: [
          for (final pts in const [200, 400, 600])
            for (var i = 0; i < perValue; i++)
              Question(
                id: '${id}_${pts}_$i',
                points: pts,
                question: const MediaSet(text: 'سؤال'),
                answer: const MediaSet(text: 'إجابة'),
              ),
        ],
      );

  return ContentBundle(
    sections: [
      Section(
        id: 's1',
        name: 'مصر',
        categories: [
          cat('c1', 'تاريخ مصر'),
          cat('c2', 'جغرافيا مصر'),
          cat('c3', 'أكل مصري'),
          cat('c4', 'تراث'),
        ],
      ),
      Section(
        id: 's2',
        name: 'عام',
        categories: [
          cat('c5', 'علوم'),
          cat('c6', 'فضاء'),
          cat('c7', 'رياضة'),
          cat('c_empty', 'فاضي', perValue: 1), // 0 games left
        ],
      ),
    ],
  );
}

void main() {
  late LocalGamesRepo gamesRepo;
  late CreateGameCubit cubit;
  final config = GameConfig();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    gamesRepo = LocalGamesRepo(cacheHelper: CacheHelper(prefs));
    cubit = CreateGameCubit(
      contentRepo: _FakeContentRepo(_buildBundle()),
      gamesRepo: gamesRepo,
      gameEngine: GameEngine(config: config, random: Random(1)),
      config: config,
      random: Random(1),
      idGenerator: () => 'game-123',
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  group('CreateGameCubit', () {
    test('loads content, computes games left, blocks disabled category, and supports random fill', () async {
      await cubit.load();
      expect(cubit.state.content.data, isNotNull);
      expect(cubit.state.gamesLeftByCategory['c1'], 2);
      expect(cubit.state.gamesLeftByCategory['c_empty'], 0);

      // Selecting disabled category is ignored
      cubit.toggleCategory('c_empty');
      expect(cubit.state.selectedCategoryIds, isEmpty);

      // Select 2 manually then fill remaining 4 randomly
      cubit.toggleCategory('c1');
      cubit.toggleCategory('c2');
      expect(cubit.state.selectedCategoryIds, ['c1', 'c2']);

      cubit.fillRandomCategories();
      expect(cubit.state.selectedCategoryIds, hasLength(6));
      expect(cubit.state.selectedCategoryIds, isNot(contains('c_empty')));

      // Search filters sections
      cubit.setSearchQuery('مصر');
      expect(cubit.state.filteredSections, hasLength(1));
      expect(cubit.state.filteredSections.first.categories.map((c) => c.id), ['c1', 'c2', 'c3']);
    });

    test('enforces helper count, timer options, team split, validation, and persists game', () async {
      await cubit.load();
      cubit.seedDefaultTeamNames(teamA: 'Team 1', teamB: 'Team 2');
      cubit.fillRandomCategories();

      // Cannot start until gameName is non-empty
      expect(cubit.state.canStart(config), isFalse);
      cubit.setGameName('سهرة الخميس');
      expect(cubit.state.canStart(config), isTrue);

      // Helpers: defaults to 3; toggling a 4th does nothing until one is removed
      cubit.toggleHelper(TeamSide.a, HelperId.bounceBack);
      expect(cubit.state.teamAHelpers, hasLength(3));
      cubit.toggleHelper(TeamSide.a, HelperId.callFriend);
      expect(cubit.state.teamAHelpers, hasLength(2));
      expect(cubit.state.canStart(config), isFalse);
      cubit.toggleHelper(TeamSide.a, HelperId.bounceBack);
      expect(cubit.state.teamAHelpers, hasLength(3));
      expect(cubit.state.canStart(config), isTrue);

      // Timer options including null ("No limit")
      cubit.setTimerSeconds(null);
      expect(cubit.state.timerSeconds, isNull);
      cubit.setTimerSeconds(90);
      expect(cubit.state.timerSeconds, 90);
      cubit.setTimerSeconds(45); // invalid option ignored
      expect(cubit.state.timerSeconds, 90);

      // Split teams
      cubit.setSplitPlayerCount(5);
      for (var i = 0; i < 5; i++) {
        cubit.setSplitPlayerName(i, 'لاعب ${i + 1}');
      }
      cubit.splitTeams();
      expect(cubit.state.teamAPlayers.length + cubit.state.teamBPlayers.length, 5);
      expect(cubit.state.teamAPlayers, hasLength(3));
      expect(cubit.state.teamBPlayers, hasLength(2));

      // Create & persist
      final created = await cubit.createAndSaveGame();
      expect(created, isNotNull);
      expect(created!.id, 'game-123');
      expect(created.timerSeconds, 90);
      expect(created.currentRound.teamA.players, hasLength(3));
      expect(created.currentRound.teamB.players, hasLength(2));

      final savedGames = (await gamesRepo.listGames()).getOrElse(() => []);
      expect(savedGames, hasLength(1));
      final usedHistory = (await gamesRepo.loadUsedQuestionHistory()).getOrElse(() => {});
      expect(usedHistory, hasLength(36));
    });
  });
}
