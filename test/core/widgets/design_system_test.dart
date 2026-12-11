import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/localization/app_locales.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/core/theme/extensions/app_text_styles.dart';
import 'package:hatl3ab/core/theme/tokens/app_fonts.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:hatl3ab/core/widgets/buttons/app_icon_button.dart';
import 'package:hatl3ab/core/widgets/buttons/app_link_button.dart';
import 'package:hatl3ab/core/widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import 'package:hatl3ab/core/widgets/feedback/app_banner.dart';
import 'package:hatl3ab/core/widgets/feedback/app_snack_bar.dart';
import 'package:hatl3ab/core/widgets/forms/app_chip.dart';
import 'package:hatl3ab/core/widgets/forms/app_segmented.dart';
import 'package:hatl3ab/core/widgets/forms/app_text_field.dart';
import 'package:hatl3ab/core/widgets/forms/app_toggle.dart';
import 'package:hatl3ab/core/widgets/icons/icon_3d.dart';
import 'package:size_config/size_config.dart';

/// Pumps [child] in a landscape phone (844 x 390) with the app theme.
Future<void> pumpDs(WidgetTester tester, Widget child, {Locale locale = const Locale('ar')}) async {
  tester.view.physicalSize = const Size(844, 390);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    SizeConfigInit(
      referenceWidth: 390,
      referenceHeight: 844,
      builder: (context, orientation) => MaterialApp(
        theme: buildAppTheme(locale: locale),
        locale: locale,
        supportedLocales: Loc.supportedLocales,
        localizationsDelegates: const [
          Loc.delegate,
          FrancoFallbackDelegate(GlobalMaterialLocalizations.delegate),
          FrancoFallbackDelegate(GlobalWidgetsLocalizations.delegate),
          FrancoFallbackDelegate(GlobalCupertinoLocalizations.delegate),
        ],
        home: Scaffold(body: child),
      ),
    ),
  );
  // Let the theme change finish (spinners never settle).
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  test('every 3D icon has its asset file', () {
    for (final icon in Icon3d.values) {
      expect(File(icon.path).existsSync(), isTrue, reason: icon.path);
    }
  });

  group('AppTextStyles', () {
    testWidgets('Arabic uses Baloo Bhaijaan 2 / Tajawal, Franco uses Fredoka / Nunito Sans', (tester) async {
      late AppTextStyles ar;
      late AppTextStyles franco;
      await pumpDs(tester, Builder(builder: (context) {
        ar = AppTextStyles.of(context);
        return const SizedBox();
      }));
      await pumpDs(tester, Builder(builder: (context) {
        franco = AppTextStyles.of(context);
        return const SizedBox();
      }), locale: AppLocales.franco);

      expect(ar.h2.fontFamily, AppFonts.headingAr);
      expect(ar.body.fontFamily, AppFonts.bodyAr);
      expect(ar.display.fontWeight, FontWeight.w800);
      expect(franco.h2.fontFamily, AppFonts.headingEn);
      expect(franco.body.fontFamily, AppFonts.bodyEn);
      expect(franco.display.fontWeight, FontWeight.w700);
    });

    test('a fixed label keeps the font of its own script', () {
      expect(AppFonts.bodyForText('عربي'), AppFonts.bodyAr);
      expect(AppFonts.bodyForText('Franco'), AppFonts.bodyEn);
    });
  });

  group('Icon3D', () {
    Future<bool> flipped(WidgetTester tester, Locale locale) async {
      await pumpDs(tester, const Icon3D(Icon3d.arrow, size: 24), locale: locale);
      return find.descendant(of: find.byType(Icon3D), matching: find.byType(Transform)).evaluate().isNotEmpty;
    }

    testWidgets('arrows are drawn for Arabic and mirrored in Franco', (tester) async {
      expect(await flipped(tester, const Locale('ar')), isFalse);
      expect(await flipped(tester, AppLocales.franco), isTrue);
    });
  });

  group('AppButton', () {
    testWidgets('taps call onPressed; loading and disabled ignore taps', (tester) async {
      var taps = 0;
      await pumpDs(tester, Center(child: AppButton(label: 'العب الآن!', onPressed: () => taps++)));
      await tester.tap(find.text('العب الآن!'));
      expect(taps, 1);

      await pumpDs(tester, Center(child: AppButton(label: 'العب', loading: true, onPressed: () => taps++)));
      await tester.tap(find.byType(AppButton));
      expect(taps, 1);

      await pumpDs(tester, const Center(child: AppButton(label: 'العب', onPressed: null)));
      await tester.tap(find.text('العب'));
      expect(taps, 1);
    });

    testWidgets('sizes follow the design: L 56, M 48, S 40 (plus the 4px edge)', (tester) async {
      for (final (size, height) in [
        (AppButtonSize.large, 56.0),
        (AppButtonSize.medium, 48.0),
        (AppButtonSize.small, 40.0),
      ]) {
        await pumpDs(tester, Center(child: AppButton(label: 'x', size: size, onPressed: () {})));
        expect(tester.getSize(find.byType(AppButton)).height, height + 4);
      }
    });
  });

  group('form controls', () {
    testWidgets('toggle, segmented and chip report taps', (tester) async {
      bool? toggled;
      String? language;
      var chipTaps = 0;
      await pumpDs(
        tester,
        Column(
          children: [
            AppToggle(value: false, onChanged: (v) => toggled = v),
            AppSegmented<String>(
              options: const {'ar': 'عربي', 'franco': 'Franco'},
              selected: 'ar',
              onChanged: (v) => language = v,
            ),
            AppChip(label: 'عام', selected: false, onPressed: () => chipTaps++),
          ],
        ),
      );
      await tester.tap(find.byType(AppToggle));
      await tester.tap(find.text('Franco'));
      await tester.tap(find.text('عربي'));
      await tester.tap(find.text('عام'));
      expect(toggled, isTrue);
      expect(language, 'franco');
      expect(chipTaps, 1);
    });

    testWidgets('the text field shows the error instead of the helper', (tester) async {
      await pumpDs(
        tester,
        const Padding(
          padding: EdgeInsets.all(16),
          child: AppTextField(label: 'الاسم', hint: 'اكتب اسمك…', helper: 'نص مساعد', error: 'الاسم قصير', icon: Icon3d.profile),
        ),
      );
      expect(find.text('الاسم قصير'), findsOneWidget);
      expect(find.text('نص مساعد'), findsNothing);
    });
  });

  group('AppAlertDialog', () {
    Future<bool?> open(WidgetTester tester, AppAlertDialog dialog, String tap) async {
      bool? result;
      await pumpDs(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showDialog<bool>(context: context, builder: (_) => dialog),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(tap));
      await tester.pumpAndSettle();
      return result;
    }

    testWidgets('confirm returns true and cancel returns false', (tester) async {
      const dialog = AppAlertDialog(
        title: 'تنهي الجيم؟',
        message: 'هنحسب النتيجة دلوقتي ونعلن الفايز.',
        icon: Icon3d.endGame,
        confirmLabel: 'أنهي الجيم',
        destructive: true,
      );
      expect(await open(tester, dialog, 'أنهي الجيم'), isTrue);
      expect(await open(tester, dialog, 'إلغاء'), isFalse);
    });

    testWidgets('an info dialog has one «تمام» button', (tester) async {
      const dialog = AppAlertDialog(title: 'اتحفظ', cancelLabel: '');
      expect(await open(tester, dialog, 'تمام'), isTrue);
    });
  });

  testWidgets('the shared widgets fit a landscape phone in Arabic and Franco', (tester) async {
    for (final locale in [const Locale('ar'), AppLocales.franco]) {
      await pumpDs(
        tester,
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final variant in AppButtonVariant.values)
                AppButton(label: 'العب الآن!', variant: variant, icon: Icon3d.newGame, onPressed: () {}),
              const AppButton(label: 'العب الآن!', onPressed: null),
              for (final variant in AppIconButtonVariant.values)
                AppIconButton(icon: Icon3d.settings, tooltip: 'الإعدادات', variant: variant, onPressed: () {}),
              AppLinkButton(label: 'ارجع للسؤال', icon: Icon3d.arrow, onPressed: () {}),
              const SizedBox(width: 320, child: AppTextField(label: 'الاسم', hint: 'اكتب اسمك…', icon: Icon3d.profile)),
              const AppToast(message: 'اتحفظ الجيم'),
              const AppToast(message: 'اتحفظ الجيم', tone: ToastTone.success),
              const AppToast(message: 'اتحفظ الجيم', tone: ToastTone.error),
              for (final tone in BannerTone.values) AppBanner(text: 'مسموح بإجابتين', icon: Icon3d.twoAnswers, tone: tone),
            ],
          ),
        ),
        locale: locale,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
