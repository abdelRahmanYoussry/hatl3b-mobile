import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/content/repo/content_repo.dart';
import 'package:hatl3ab/modules/game/bloc/local_game_cubit.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/games_store/game_saver.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';

class FakeContentRepo implements ContentRepo {
  FakeContentRepo(this.bundle);

  final ContentBundle bundle;

  @override
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false}) async => Right(bundle);
}

/// Six categories of four questions per value; `c5` is an acting category.
ContentBundle gameBundle() => ContentBundle(
  sections: [
    Section(
      id: 's1',
      name: 'مصر',
      categories: [
        for (var i = 0; i < 6; i++)
          Category(
            id: 'c$i',
            name: 'فئة $i',
            image: 'media/missing.png',
            description: 'وصف',
            mode: i == 5 ? CategoryMode.acting : CategoryMode.standard,
            questions: [
              for (final pts in const [200, 400, 600])
                for (var j = 0; j < 4; j++)
                  Question(
                    id: 'c$i-$pts-$j',
                    points: pts,
                    question: MediaSet(text: 'سؤال c$i $pts'),
                    answer: MediaSet(text: 'إجابة c$i $pts'),
                  ),
            ],
          ),
      ],
    ),
  ],
);

/// A new local game on [gameBundle], saved in [gamesRepo].
Future<Game> saveLocalGame(
  GamesRepo gamesRepo, {
  List<HelperId> helpersA = const [HelperId.callFriend, HelperId.ambush, HelperId.twoAnswers],
  List<HelperId> helpersB = const [HelperId.benchPlayer, HelperId.bounceBack, HelperId.callFriend],
  List<Player> playersA = const [],
}) async {
  final game = GameEngine(config: GameConfig(), random: Random(1))
      .create(
        id: 'g1',
        name: 'جيم الجمعة',
        categoryIds: [for (var i = 0; i < 6; i++) 'c$i'],
        content: gameBundle(),
        teamAName: 'النسور',
        teamBName: 'الصقور',
        teamAHelpers: helpersA,
        teamBHelpers: helpersB,
        teamAPlayers: playersA,
      )
      .game;
  await gamesRepo.saveGame(game);
  return game;
}

/// Registers the [GameCubit] that `Nav.board` opens, on the repos in [di].
void registerGameCubit({ContentRepo? contentRepo, OnlineGamesRepo? onlineGamesRepo, CacheHelper? cacheHelper}) {
  di.registerFactory<GameCubit>(
    () => LocalGameCubit(
      gamesRepo: di<GamesRepo>(),
      contentRepo: contentRepo ?? FakeContentRepo(gameBundle()),
      engine: GameEngine(config: di<GameConfig>()),
      saver: GameSaver(
        gamesRepo: di<GamesRepo>(),
        cacheHelper: cacheHelper ?? di<CacheHelper>(),
        onlineGamesRepo: onlineGamesRepo,
      ),
      onlineGamesRepo: onlineGamesRepo,
    ),
  );
}
