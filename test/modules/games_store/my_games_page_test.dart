import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/navigation/nav.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/modules/game/board_page.dart';
import 'package:hatl3ab/modules/game/models/game_models.dart';
import 'package:hatl3ab/modules/games_store/bloc/my_games_cubit.dart';
import 'package:hatl3ab/modules/games_store/models/game_summary.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';

import '../auth/account_pages_test.dart' show settle;
import '../game/game_test_kit.dart' show registerGameCubit, saveLocalGame;
import '../home/home_test_kit.dart' show pumpScreen, setUpScreenDi;
import '../online_room/room_cubit_test.dart' show FakeRoomRepo;
import '../online_room/room_test_kit.dart' show makeRoom;
import 'my_games_cubit_test.dart' show FakeOnlineGamesRepo;

GameSummary row(
  String id,
  String name, {
  GameStatus status = GameStatus.inProgress,
  int score1 = 0,
  int score2 = 0,
  int played = 0,
}) =>
    GameSummary(
      id: id,
      name: name,
      team1Name: 'الأسود',
      team2Name: 'النسور',
      team1Score: score1,
      team2Score: score2,
      status: status,
      isFree: false,
      createdAt: DateTime(2026, 11, 20, 12),
      // Older than the device copy of g1, so «كمّل» opens the device one.
      updatedAt: DateTime(2020, 11, 30, 12),
      categoryImages: const ['', '', '', '', '', ''],
      playedCount: played,
      cellCount: 36,
    );

void main() {
  late FakeOnlineGamesRepo server;
  late FakeRoomRepo rooms;

  setUp(() async {
    await setUpScreenDi();
    di.registerSingleton<GameConfig>(GameConfig());
    di.registerLazySingleton<GamesRepo>(() => LocalGamesRepo(cacheHelper: di<CacheHelper>()));
    server = FakeOnlineGamesRepo();
    rooms = FakeRoomRepo();
    registerGameCubit();
    di.registerFactory(() => MyGamesCubit(onlineGamesRepo: server, gamesRepo: di<GamesRepo>(), roomRepo: rooms));
  });

  Future<void> pumpPage(WidgetTester tester, {Locale locale = const Locale('ar')}) async {
    await pumpScreen(tester, Builder(builder: Nav.myGames.getWidget), locale: locale);
    await settle(tester);
  }

  testWidgets('a game going on and finished ones: status, progress, winner, draw', (tester) async {
    server.list = Right([
      row('g1', 'جيم الجمعة', score1: 800, score2: 400, played: 13),
      row('g2', 'سهرة العيلة', status: GameStatus.finished, score1: 2400, score2: 1800),
      row('g3', 'تحدي الشلة', status: GameStatus.finished, score1: 2000, score2: 2000),
    ]);
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('ألعابي'), findsOneWidget);
    expect(find.text('شغالة'), findsOneWidget);
    expect(find.text('خلصت'), findsNWidgets(2));
    expect(find.text('30 نوفمبر · سؤال 14 من 36 · 800 / 400'), findsOneWidget);
    expect(find.textContaining('الفايز: الأسود · 2400 / 1800'), findsOneWidget);
    expect(find.textContaining('تعادل · 2000 / 2000'), findsOneWidget);
    expect(find.text('كمّل'), findsOneWidget);
    expect(find.text('العب تاني'), findsNWidgets(2));
  });

  testWidgets('a game waiting in its online room: its code, back online or offline', (tester) async {
    await saveLocalGame(di<GamesRepo>());
    server.list = Right([row('g1', 'جيم الجمعة', score1: 800, score2: 400, played: 6)]);
    rooms.myRooms = [makeRoom(status: 'playing', paused: true)];
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('أونلاين · واقف'), findsOneWidget);
    expect(find.textContaining('أوضة 482 917 · سؤال 7 من 36'), findsOneWidget);
    expect(find.text('كمّل أونلاين'), findsOneWidget);
    expect(find.text('كمّل'), findsNothing);

    await tester.tap(find.text('كمّلها أوفلاين'));
    await settle(tester);
    expect(find.text('تكمّلها أوفلاين؟'), findsOneWidget);
    expect(rooms.calls, isNot(contains('continueOffline')));
    await tester.tap(find.text('كمّلها أوفلاين').last);
    await settle(tester);
    expect(rooms.calls, contains('continueOffline'));
    expect(find.byType(BoardPage), findsOneWidget);
  });

  testWidgets('«كمّل» opens the game on the board', (tester) async {
    await saveLocalGame(di<GamesRepo>());
    server.list = Right([row('g1', 'جيم الجمعة')]);
    await pumpPage(tester);
    await tester.tap(find.text('كمّل'));
    await settle(tester);
    expect(find.byType(BoardPage), findsOneWidget);
    expect(server.fetched, isEmpty, reason: 'the device copy is the newest');
  });

  testWidgets('no internet: the device games, with a note', (tester) async {
    await saveLocalGame(di<GamesRepo>());
    server.down = true;
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('مفيش نت: دي الجيمات اللي على الموبايل بس'), findsOneWidget);
    expect(find.text('جيم الجمعة'), findsOneWidget);
  });

  testWidgets('no games yet: the empty page with «لعبة جديدة»', (tester) async {
    await pumpPage(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('لسه ملعبتش أي جيم'), findsOneWidget);
    expect(find.text('لعبة جديدة'), findsOneWidget);
  });

  testWidgets('empty with the system bars: «لعبة جديدة» shows whole', (tester) async {
    // The emulator that showed it: 785 x 393, with the status and navigation bars.
    tester.view.padding = const FakeViewPadding(top: 28, bottom: 18);
    addTearDown(tester.view.resetPadding);
    await pumpPage(tester);
    tester.view.physicalSize = const Size(785, 393);
    await settle(tester);
    final button = tester.getRect(find.byType(AppButton));
    // The list ends 16 above the navigation bar (the page padding).
    expect(button.bottom, lessThanOrEqualTo(393 - 18 - 16));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Franco', (tester) async {
    server.list = Right([row('g1', 'Game el gom3a', played: 3)]);
    await pumpPage(tester, locale: const Locale.fromSubtags(languageCode: 'ar', scriptCode: 'Latn'));
    expect(tester.takeException(), isNull);
    expect(find.text('Al3aby'), findsOneWidget);
    expect(find.text('Kammel'), findsOneWidget);
    expect(find.textContaining('So2al 4 men 36'), findsOneWidget);
  });
}
