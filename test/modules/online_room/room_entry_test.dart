import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/content/models/catalog_category.dart';
import 'package:hatl3ab/modules/content/models/catalog_section.dart';
import 'package:hatl3ab/modules/content/models/category_mode.dart';
import 'package:hatl3ab/modules/content/models/localized_text.dart';
import 'package:hatl3ab/modules/create_game/bloc/new_game_cubit.dart';
import 'package:hatl3ab/modules/create_game/new_game_page.dart';
import 'package:hatl3ab/modules/games_store/repo/games_repo.dart';
import 'package:hatl3ab/modules/games_store/repo/local_games_repo.dart';
import 'package:hatl3ab/modules/online_room/bloc/room_cubit.dart';
import 'package:hatl3ab/modules/online_room/join_room_page.dart';
import 'package:hatl3ab/modules/online_room/room_flow.dart';
import 'package:hatl3ab/modules/online_room/widgets/lobby_view.dart';

import '../auth/account_test_kit.dart';
import '../create_game/new_game_cubit_test.dart' show FakeCatalogRepo, FakeOnlineGamesRepo, catalog, plays;
import '../home/home_test_kit.dart' show pumpScreen;
import 'room_cubit_test.dart' show FakeRoomRepo;
import 'room_test_kit.dart';

void main() {
  late FakeRoomRepo rooms;
  late FakeCatalogRepo catalogRepo;

  setUp(() async {
    await setUpAccountDi();
    di.registerSingleton<GameConfig>(GameConfig());
    di.registerLazySingleton<GamesRepo>(() => LocalGamesRepo(cacheHelper: di<CacheHelper>()));
    rooms = FakeRoomRepo();
    final room = makeRoom(seats: const [ownerSeat]);
    rooms
      ..joinResult = Right(room)
      ..roomResult = Right(room)
      ..heartbeatResult = Right(room);
    catalogRepo = FakeCatalogRepo()
      ..sections = Right([
        const CatalogSection(
          id: 's3',
          name: LocalizedText(ar: 'تمثيل'),
          sort: 0,
          categories: [
            CatalogCategory(
              id: 'act',
              sectionId: 's3',
              name: LocalizedText(ar: 'مثّلها'),
              description: LocalizedText(ar: ''),
              imageUrl: '',
              sort: 0,
              mode: CategoryMode.acting,
            ),
          ],
        ),
        ...catalog,
      ])
      ..remaining = Right({...plays, 'act': 3});
    di.registerFactory(() => RoomCubit(roomRepo: rooms, currentUserId: () => 'u1'));
    di.registerFactory(
      () => NewGameCubit(
        catalogRepo: catalogRepo,
        onlineGamesRepo: FakeOnlineGamesRepo(),
        gamesRepo: di<GamesRepo>(),
        baseConfig: di<GameConfig>(),
      ),
    );
    await di<AccountCubit>().signIn(email: 'mona@example.com', password: 'secret123');
  });

  Future<void> openChoice(WidgetTester tester) async {
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(onPressed: () => RoomFlow.newGame(context), child: const Text('go')),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await settleRoom(tester);
  }

  testWidgets('«أوفلاين» opens the usual new game', (tester) async {
    await openChoice(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('هتلعبوا إزاي؟'), findsOneWidget);
    await tester.tap(find.text('أوفلاين'));
    await settleRoom(tester);
    expect(tester.widget<NewGamePage>(find.byType(NewGamePage)).online, isFalse);
  });

  testWidgets('«ادخل بكود»: a wrong code says so; the right one opens the lobby', (tester) async {
    await openChoice(tester);
    await tester.tap(find.text('أونلاين'));
    await settleRoom(tester);
    expect(find.text('اعمل أوضة'), findsOneWidget);
    await tester.tap(find.text('ادخل بكود'));
    await settleRoom(tester);
    expect(find.byType(JoinRoomPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    AppButton enter() => tester.widget<AppButton>(find.byType(AppButton).last);
    expect(enter().onPressed, isNull);

    final good = rooms.joinResult;
    rooms.joinResult = Left(BackendFailure(BackendError.roomNotFound));
    await tester.enterText(find.byType(TextField), '١٢٣٤٥٦');
    await settleRoom(tester);
    await tester.tap(find.byType(AppButton).last);
    await settleRoom(tester);
    expect(find.byType(JoinRoomPage), findsOneWidget);
    expect(enter().onPressed, isNull, reason: 'until the code changes');
    expect(tester.takeException(), isNull);

    rooms.joinResult = good;
    await tester.enterText(find.byType(TextField), '482917');
    await settleRoom(tester);
    await tester.tap(find.byType(AppButton).last);
    await settleRoom(tester);
    expect(find.byType(LobbyView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('«اعمل أوضة»: categories without acting, the code, then the lobby', (tester) async {
    await openChoice(tester);
    await tester.tap(find.text('أونلاين'));
    await settleRoom(tester);
    await tester.tap(find.text('اعمل أوضة'));
    await settleRoom(tester);
    expect(find.text('أوفلاين بس'), findsOneWidget);
    final form = tester.element(find.text('مثّلها')).read<NewGameCubit>();
    await tester.tap(find.text('مثّلها'));
    await settleRoom(tester);
    expect(form.state.selectedCategoryIds, isEmpty);
    await tester.tap(find.text('عشوائي'));
    await settleRoom(tester);
    expect(form.state.selectedCategoryIds, hasLength(6));
    expect(form.state.selectedCategoryIds, isNot(contains('act')));

    await tester.tap(find.text('التالي'));
    await settleRoom(tester);
    expect(tester.takeException(), isNull);
    expect(rooms.calls, contains('createRoom'));
    expect(find.text('الأوضة جاهزة!'), findsOneWidget);
    expect(find.text('482 917'), findsOneWidget);
    await tester.tap(find.text('غرفة الانتظار'));
    await settleRoom(tester);
    expect(find.byType(LobbyView), findsOneWidget);
  });
}
