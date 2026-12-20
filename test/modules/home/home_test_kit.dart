// Shared setup for the home, settings and info screen tests.
import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/app_bloc.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/localization/app_locales.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/navigation/nav.dart';
import 'package:hatl3ab/core/navigation/nav_obs.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/core/repos/lang_repo.dart';
import 'package:hatl3ab/core/repos/mock_auth_repo.dart';
import 'package:hatl3ab/core/repos/sound_repo.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/home_category.dart';
import 'package:hatl3ab/modules/content/models/localized_text.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/content/repo/catalog_repo.dart';
import 'package:hatl3ab/modules/content/repo/content_repo.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/games_store/models/game_summary.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/online_games_repo.dart';
import 'package:hatl3ab/modules/home/bloc/home_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:size_config/size_config.dart';

const cardNames = ['أغاني', 'جغرافيا', 'أفلام', 'رياضة', 'ألعاب', 'تاريخ'];

List<HomeCategory> homeCards({bool withNew = true}) => [
      for (var i = 0; i < cardNames.length; i++)
        HomeCategory(
          id: 'c$i',
          sectionId: 's',
          name: LocalizedText(ar: cardNames[i], franco: 'Card $i'),
          imageUrl: '',
          isNew: withNew && i == 0,
        ),
    ];

ContentBundle testBundle() => ContentBundle(
      sections: [
        Section(id: 's', name: 'S', categories: [
          for (var c = 0; c < 6; c++)
            Category(
              id: 'cat_$c',
              name: 'محلي $c',
              image: '',
              description: '',
              questions: [
                for (final pts in const [200, 400, 600])
                  for (var i = 0; i < 2; i++)
                    Question(
                      id: 'cat_${c}_${pts}_$i',
                      points: pts,
                      question: MediaSet(text: 'Q $c $pts $i'),
                      answer: MediaSet(text: 'A $c $pts $i'),
                    ),
              ],
            ),
        ]),
      ],
    );

/// An unfinished game, for «كمّل الجيم».
Game testGame() => GameEngine(config: GameConfig(), clock: () => DateTime.utc(2026, 12, 11), random: Random(1))
    .create(
      id: 'g1',
      name: 'سهرة',
      categoryIds: const ['cat_0', 'cat_1', 'cat_2', 'cat_3', 'cat_4', 'cat_5'],
      content: testBundle(),
      teamAName: 'أ',
      teamBName: 'ب',
      teamAHelpers: const [HelperId.callFriend, HelperId.twoAnswers, HelperId.benchPlayer],
      teamBHelpers: const [HelperId.callFriend, HelperId.twoAnswers, HelperId.bounceBack],
      usedQuestionHistory: const {},
    )
    .game;

class FakeContentRepo implements ContentRepo {
  @override
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false}) async => Right(testBundle());

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

class FakeCatalogRepo implements CatalogRepo {
  FakeCatalogRepo(Either<Failure, List<HomeCategory>> result) : _later = Future.value(result);

  /// Answers when [result] completes (a slow connection).
  FakeCatalogRepo.later(Future<Either<Failure, List<HomeCategory>>> result) : _later = result;

  Future<Either<Failure, List<HomeCategory>>> _later;

  /// What the next calls answer (the internet came back).
  set answer(Either<Failure, List<HomeCategory>> result) => _later = Future.value(result);

  @override
  Future<Either<Failure, List<HomeCategory>>> getHomeCategories() => _later;

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

class FakeBalanceRepo implements OnlineGamesRepo {
  FakeBalanceRepo(this.balance);

  final GameBalance balance;
  int calls = 0;

  @override
  Future<Either<Failure, GameBalance>> getBalance() async {
    calls++;
    return Right(balance);
  }

  /// No unfinished game on the account.
  @override
  Future<Either<Failure, List<GameSummary>>> listMyGames() async => const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

class FakeGamesRepo implements GamesRepo {
  FakeGamesRepo([this.games = const []]);

  List<Game> games;

  @override
  Future<Either<Failure, List<Game>>> listGames() async => Right(games);

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError(invocation.memberName.toString());
}

/// The core singletons the screens read (language, sounds, mock login, nav).
Future<void> setUpScreenDi() async {
  await di.reset();
  SharedPreferences.setMockInitialValues({});
  final cache = CacheHelper(await SharedPreferences.getInstance());
  di.registerSingleton(cache);
  di.registerSingleton(NavObs());
  di.registerSingleton(LangRepo(cacheHelper: cache)..load());
  di.registerSingleton(SoundRepo(cacheHelper: cache)..load());
  final auth = MockAuthRepo(cacheHelper: cache);
  di.registerLazySingleton<AuthRepo>(() => auth);
  di.registerSingleton(AppBloc(authRepo: auth));
}

HomeCubit homeCubit({
  List<HomeCategory>? cards,
  List<Game> games = const [],
  GameBalance? balance,
}) =>
    HomeCubit(
      contentRepo: FakeContentRepo(),
      gamesRepo: FakeGamesRepo(games),
      catalogRepo: cards == null ? null : FakeCatalogRepo(Right(cards)),
      onlineGamesRepo: balance == null ? null : FakeBalanceRepo(balance),
    );

/// CI runs the screen tests twice: on the Figma frame, then on a small phone
/// (`--dart-define=SMALL_PHONE=true`): 640 x 360 with the status and
/// navigation bars taking 48 of the height, as on a real phone (the design
/// keeps its scale and loses the bars' height; shrinking the screen instead
/// would scale everything down and hide what gets cut).
const smallPhone = bool.fromEnvironment('SMALL_PHONE');

/// Pumps [home] as the app does (844 x 390, or the small phone; routes from [Nav]).
/// [homeRoute]: the test ends on the home, so its route is there too.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget home, {
  Locale locale = const Locale('ar'),
  HomeCubit? cubit,
  bool homeRoute = false,
}) async {
  tester.view.physicalSize = smallPhone ? const Size(640, 360) : const Size(844, 390);
  tester.view.devicePixelRatio = 1;
  if (smallPhone) tester.view.padding = const FakeViewPadding(top: 24, bottom: 24);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SizeConfigInit(
      referenceWidth: 390,
      referenceHeight: 844,
      builder: (context, orientation) => MaterialApp(
        debugShowCheckedModeBanner: false,
        navigatorKey: Nav.mainNavKey,
        navigatorObservers: [di<NavObs>()],
        theme: buildAppTheme(locale: locale),
        locale: locale,
        supportedLocales: Loc.supportedLocales,
        localizationsDelegates: const [
          Loc.delegate,
          FrancoFallbackDelegate(GlobalMaterialLocalizations.delegate),
          FrancoFallbackDelegate(GlobalWidgetsLocalizations.delegate),
          FrancoFallbackDelegate(GlobalCupertinoLocalizations.delegate),
        ],
        routes: {for (final nav in Nav.values) if (nav != Nav.home || homeRoute) nav.name: nav.getWidget},
        home: cubit == null ? home : BlocProvider.value(value: cubit, child: home),
      ),
    ),
  );
  // Theme change and data loads (the decor animates forever, so no settle).
  await tester.pump(const Duration(seconds: 1));
}
