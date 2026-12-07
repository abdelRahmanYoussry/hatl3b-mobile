import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/localization/app_locales.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/core/theme/tokens/app_fonts.dart';
import 'package:size_config/size_config.dart';

void main() {
  group('AppFonts', () {
    test('returns Arabic heading and body fonts for ar locale', () {
      const ar = Locale('ar');
      expect(AppFonts.headingFor(ar), AppFonts.headingAr);
      expect(AppFonts.bodyFor(ar), AppFonts.bodyAr);
    });

    test('returns the Latin fonts for Franco', () {
      expect(AppFonts.headingFor(AppLocales.franco), AppFonts.headingEn);
      expect(AppFonts.bodyFor(AppLocales.franco), AppFonts.bodyEn);
    });

    test('returns English heading and body fonts for en locale', () {
      const en = Locale('en');
      expect(AppFonts.headingFor(en), AppFonts.headingEn);
      expect(AppFonts.bodyFor(en), AppFonts.bodyEn);
    });

    testWidgets('buildAppTheme applies locale-specific heading and body fonts', (tester) async {
      late ThemeData arTheme;
      late ThemeData enTheme;

      await tester.pumpWidget(
        SizeConfigInit(
          referenceWidth: 390,
          referenceHeight: 844,
          builder: (context, orientation) {
            arTheme = buildAppTheme(locale: const Locale('ar'));
            enTheme = buildAppTheme(locale: const Locale('en'));
            return const SizedBox.shrink();
          },
        ),
      );

      expect(arTheme.textTheme.displayMedium?.fontFamily, AppFonts.headingAr);
      expect(arTheme.textTheme.titleLarge?.fontFamily, AppFonts.headingAr);
      expect(arTheme.textTheme.bodyMedium?.fontFamily, AppFonts.bodyAr);

      expect(enTheme.textTheme.displayMedium?.fontFamily, AppFonts.headingEn);
      expect(enTheme.textTheme.titleLarge?.fontFamily, AppFonts.headingEn);
      expect(enTheme.textTheme.bodyMedium?.fontFamily, AppFonts.bodyEn);
    });
  });
}
