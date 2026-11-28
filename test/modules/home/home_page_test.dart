import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/app_bloc.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/core/repos/lang_repo.dart';
import 'package:hatl3ab/core/repos/mock_auth_repo.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/home/home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:size_config/size_config.dart';

void main() {
  setUp(() async {
    await di.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = CacheHelper(prefs);
    di.registerSingleton(cache);
    di.registerSingleton(LangRepo(cacheHelper: cache)..load());
    final authRepo = MockAuthRepo(cacheHelper: cache);
    di.registerLazySingleton<AuthRepo>(() => authRepo);
    di.registerSingleton(AppBloc(authRepo: authRepo));
  });

  tearDown(() async {
    await di.reset();
  });

  Widget buildApp(Widget child) {
    return SizeConfigInit(
      referenceWidth: 390,
      referenceHeight: 844,
      builder: (context, orientation) => MaterialApp(
        theme: buildAppTheme(locale: const Locale('ar')),
        locale: const Locale('ar'),
        supportedLocales: Loc.supportedLocales,
        localizationsDelegates: const [
          Loc.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: child,
      ),
    );
  }

  testWidgets('HomePage displays brand, New game, My games, language toggle, and account menu', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.google, displayName: 'أحمد');

    var newGameTapped = false;
    var myGamesTapped = false;

    await tester.pumpWidget(
      buildApp(
        HomePage(
          onNewGame: () => newGameTapped = true,
          onMyGames: () => myGamesTapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('هتلعب'), findsOneWidget);
    expect(find.text('لعبة جديدة'), findsOneWidget);
    expect(find.text('ألعابي'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);

    await tester.tap(find.text('لعبة جديدة'));
    expect(newGameTapped, isTrue);

    await tester.tap(find.text('ألعابي'));
    expect(myGamesTapped, isTrue);

    // Open account menu and log out
    await tester.tap(find.text('أحمد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pumpAndSettle();

    expect(di<AppBloc>().state.isLoggedIn, isFalse);
    expect(find.text('ضيف'), findsOneWidget);
  });
}
