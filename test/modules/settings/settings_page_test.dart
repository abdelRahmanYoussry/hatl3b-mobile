import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/app_bloc.dart';
import 'package:hatl3ab/core/constants/app_info.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/auth_repo.dart';
import 'package:hatl3ab/core/repos/lang_repo.dart';
import 'package:hatl3ab/core/repos/sound_repo.dart';
import 'package:hatl3ab/core/widgets/errors/failure_view.dart';
import 'package:hatl3ab/core/widgets/feedback/app_snack_bar.dart';
import 'package:hatl3ab/core/widgets/loading/app_loader.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';
import 'package:hatl3ab/modules/how_to_play/how_to_play_page.dart';
import 'package:hatl3ab/modules/legal/legal_page.dart';
import 'package:hatl3ab/modules/settings/settings_page.dart';
import 'package:hatl3ab/modules/splash/splash_page.dart';

import '../home/home_test_kit.dart';

void main() {
  setUp(setUpScreenDi);
  tearDown(di.reset);

  testWidgets('a guest sees the sign-in card and no log out', (tester) async {
    await pumpScreen(tester, const SettingsPage());
    expect(find.text('مش مسجل دخول'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsNothing);
    expect(find.text('الإصدار ${AppInfo.version}'), findsOneWidget);
  });

  testWidgets('sounds, music and language are saved', (tester) async {
    await pumpScreen(tester, const SettingsPage());
    final sound = di<SoundRepo>();
    expect(sound.sounds, isTrue);

    await tester.tap(find.text('الأصوات'));
    await tester.tap(find.text('الموسيقى'));
    await tester.pump();
    expect(sound.sounds, isFalse);
    expect(sound.music, isFalse);
    // A new repo reads the saved values.
    expect((SoundRepo(cacheHelper: di())..load()).sounds, isFalse);

    await tester.tap(find.text('Franco'));
    await tester.pump();
    expect(di<LangRepo>().isFranco, isTrue);
  });

  testWidgets('log out asks first, then signs out', (tester) async {
    await di<AppBloc>().signIn(provider: AuthProvider.google, displayName: 'أحمد محمد');
    await pumpScreen(tester, const SettingsPage(balance: GameBalance(paidGames: 2, freeGames: 0)));
    expect(find.text('أحمد محمد'), findsOneWidget);
    expect(find.text('جيمين'), findsOneWidget);

    await tester.ensureVisible(find.text('تسجيل الخروج'));
    await tester.pump();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('تسجيل الخروج؟'), findsOneWidget);
    await tester.tap(find.text('إلغاء'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(di<AppBloc>().state.isLoggedIn, isTrue);

    await tester.ensureVisible(find.text('تسجيل الخروج'));
    await tester.pump();
    await tester.tap(find.text('تسجيل الخروج'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('اخرج'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(di<AppBloc>().state.isLoggedIn, isFalse);
    expect(find.text('مش مسجل دخول'), findsOneWidget);
  });

  testWidgets('the legal links open the terms and the privacy policy', (tester) async {
    await pumpScreen(tester, const SettingsPage());
    await tester.tap(find.text('الشروط والأحكام'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1. مقدمة'), findsOneWidget);
    await tester.tap(find.byTooltip('رجوع'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('سياسة الخصوصية'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('1. البيانات اللي بنجمعها'), findsOneWidget);
  });

  test('legal sections are split by an empty line, title first', () {
    expect(LegalPage.sections('1. أ\nنص أ\n\n2. ب\nنص ب\nسطر'), [('1. أ', 'نص أ'), ('2. ب', 'نص ب\nسطر')]);
  });

  test('the version in Settings matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version:\s*([^+\s]+)', multiLine: true).firstMatch(pubspec)!.group(1);
    expect(AppInfo.version, version);
  });

  testWidgets('how to play lists the five helpers and steps', (tester) async {
    await pumpScreen(tester, const HowToPlayPage());
    expect(find.text('الكمين'), findsOneWidget);
    expect(find.text('قبل ما تختار السؤال'), findsOneWidget);
    expect(find.text('بعد ما تشوف السؤال'), findsNWidgets(3));
    expect(find.text('في سؤال الفريق التاني'), findsOneWidget, reason: '«اقعد على جنب»');
    expect(find.text('5'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no internet shows «النت فصل!» and retries', (tester) async {
    var retried = 0;
    await pumpScreen(tester, Scaffold(body: FailureView(failure: const NetworkFailure(), onRetry: () => retried++)));
    expect(find.text('النت فصل!'), findsOneWidget);
    await tester.tap(find.text('جرّب تاني'));
    expect(retried, 1);

    await pumpScreen(tester, const Scaffold(body: FailureView(failure: ServerFailure('x'))));
    expect(find.text('حصلت مشكلة'), findsOneWidget);
  });

  testWidgets('the loader shows its text', (tester) async {
    await pumpScreen(tester, const Scaffold(body: Center(child: AppLoader(text: 'بنحضّر الفئات...'))));
    expect(find.text('بنحضّر الفئات...'), findsOneWidget);
  });

  testWidgets('the splash shows the logo and the loading text, with no overflow', (tester) async {
    await pumpScreen(tester, const SplashPage());
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('بنجهّز الملعب…'), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Leave before the splash opens the home.
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a toast shows at the top, then goes away', (tester) async {
    await pumpScreen(tester, Scaffold(body: Builder(builder: (context) {
      return TextButton(onPressed: () => context.showMessage('اتحفظ الجيم'), child: const Text('show'));
    })));
    await tester.tap(find.text('show'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('اتحفظ الجيم'), findsOneWidget);
    expect(tester.getCenter(find.text('اتحفظ الجيم')).dy, lessThan(100));

    await tester.pump(const Duration(seconds: 3));
    expect(find.text('اتحفظ الجيم'), findsNothing);
  });
}
