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
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/navigation/nav.dart';
import 'package:hatl3ab/core/navigation/nav_obs.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/core/repos/mock_auth_repo.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/media_set.dart';
import 'package:hatl3ab/modules/content/models/question.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/content/repo/content_repo.dart';
import 'package:hatl3ab/modules/create_game/bloc/create_game_cubit.dart';
import 'package:hatl3ab/modules/create_game/create_game_page.dart';
import 'package:hatl3ab/modules/game/board_page.dart';
import 'package:hatl3ab/modules/game/engine/game_engine.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:size_config/size_config.dart';

import '../game/game_test_kit.dart' show registerGameCubit;

class _FakeContentRepo implements ContentRepo {
  _FakeContentRepo(this.bundle);
  final ContentBundle bundle;

  @override
  Future<Either<Failure, ContentBundle>> loadContent({bool forceRefresh = false}) async =>
      Right(bundle);
}

ContentBundle _bundle() => ContentBundle(
      sections: [
        Section(
          id: 's1',
          name: 'مصر',
          categories: List.generate(
            6,
            (i) => Category(
              id: 'c$i',
              name: 'فئة $i',
              image: 'media/missing.png',
              description: 'وصف',
              questions: [
                for (final pts in const [200, 400, 600])
                  for (var j = 0; j < 4; j++)
                    Question(
                      id: 'c${i}_${pts}_$j',
                      points: pts,
                      question: const MediaSet(text: 'Q'),
                      answer: const MediaSet(text: 'A'),
                    ),
              ],
            ),
          ),
        ),
      ],
    );

void main() {
  late LocalGamesRepo gamesRepo;
  late CreateGameCubit cubit;

  setUp(() async {
    await di.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = CacheHelper(prefs);
    final config = GameConfig();
    gamesRepo = LocalGamesRepo(cacheHelper: cache);
    final authRepo = MockAuthRepo(cacheHelper: cache);

    di.registerSingleton<GameConfig>(config);
    di.registerSingleton(NavObs());
    di.registerLazySingleton<AuthRepo>(() => authRepo);
    di.registerSingleton(AppBloc(authRepo: authRepo));
    di.registerLazySingleton<GamesRepo>(() => gamesRepo);
    registerGameCubit(contentRepo: _FakeContentRepo(_bundle()), cacheHelper: cache);

    cubit = CreateGameCubit(
      contentRepo: _FakeContentRepo(_bundle()),
      gamesRepo: gamesRepo,
      gameEngine: GameEngine(config: config, random: Random(1)),
      config: config,
      random: Random(1),
      idGenerator: () => 'created-game-1',
    );
  });

  tearDown(() async {
    await cubit.close();
    await di.reset();
  });

  Widget buildApp() => SizeConfigInit(
        referenceWidth: 390,
        referenceHeight: 844,
        builder: (context, _) => MaterialApp(
          theme: buildAppTheme(),
          locale: const Locale('ar'),
          navigatorObservers: [di<NavObs>()],
          supportedLocales: Loc.supportedLocales,
          localizationsDelegates: const [
            Loc.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routes: {for (final nav in Nav.values) nav.name: nav.getWidget},
          home: BlocProvider.value(value: cubit, child: const CreateGamePage()),
        ),
      );

  testWidgets('gates unauthenticated user through MockLoginSheet, saves game, and opens BoardPage', (tester) async {
    await cubit.load();
    cubit.fillRandomCategories();
    cubit.setGameName('سهرة الجمعة');

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(di<AppBloc>().state.isLoggedIn, isFalse);

    // Tap "Start game" -> MockLoginSheet opens
    await tester.tap(find.text('ابدأ اللعبة'));
    await tester.pumpAndSettle();
    expect(find.text('سجّل دخول عشان تبدأ'), findsOneWidget);

    // Tap Google mock login -> signs in, saves game, opens BoardPage
    await tester.tap(find.text('المتابعة باستخدام Google'));
    await tester.pumpAndSettle();

    expect(di<AppBloc>().state.isLoggedIn, isTrue);
    expect(find.byType(BoardPage), findsOneWidget);

    final saved = (await gamesRepo.listGames()).getOrElse(() => []);
    expect(saved, hasLength(1));
    expect(saved.first.id, 'created-game-1');
  });

  testWidgets('skips MockLoginSheet when already logged in and opens BoardPage directly', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.guest, displayName: 'علي');
    await cubit.load();
    cubit.fillRandomCategories();
    cubit.setGameName('تحدي سريع');

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ اللعبة'));
    await tester.pumpAndSettle();

    expect(find.text('سجّل دخول عشان تبدأ'), findsNothing);
    expect(find.byType(BoardPage), findsOneWidget);
  });
}
