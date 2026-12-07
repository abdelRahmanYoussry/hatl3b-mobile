import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/localization/app_locales.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';

void main() {
  test('Franco is Arabic in the Latin script', () {
    expect(AppLocales.franco.isFranco, isTrue);
    expect(AppLocales.franco.isArabicScript, isFalse);
    expect(AppLocales.arabic.isArabicScript, isTrue);
    expect(AppLocales.english.isArabicScript, isFalse);
    expect(Loc.supportedLocales, contains(AppLocales.franco));
  });

  Future<(TextDirection, String, String)> render(WidgetTester tester, Locale locale) async {
    late TextDirection direction;
    late String appText;
    late String materialText;
    await tester.pumpWidget(MaterialApp(
      locale: locale,
      supportedLocales: Loc.supportedLocales,
      localizationsDelegates: const [
        Loc.delegate,
        FrancoFallbackDelegate(GlobalMaterialLocalizations.delegate),
        FrancoFallbackDelegate(GlobalWidgetsLocalizations.delegate),
        FrancoFallbackDelegate(GlobalCupertinoLocalizations.delegate),
      ],
      home: Builder(builder: (context) {
        direction = Directionality.of(context);
        appText = Loc.of(context).start_playing;
        materialText = MaterialLocalizations.of(context).okButtonLabel;
        return const SizedBox.shrink();
      }),
    ));
    return (direction, appText, materialText);
  }

  testWidgets('Franco runs left to right with Franco texts and English system texts', (tester) async {
    final (direction, appText, materialText) = await render(tester, AppLocales.franco);
    expect(direction, TextDirection.ltr);
    expect(appText, 'Yalla nel3ab');
    expect(materialText, 'OK');
  });

  testWidgets('Arabic still runs right to left', (tester) async {
    final (direction, appText, _) = await render(tester, AppLocales.arabic);
    expect(direction, TextDirection.rtl);
    expect(appText, 'يلا نلعب');
  });

  test('Franco texts are in Latin letters', () async {
    final ar = await Loc.delegate.load(AppLocales.arabic);
    final franco = await Loc.delegate.load(AppLocales.franco);
    expect(franco.app_name, 'Hatl3ab');
    // Franco texts never contain Arabic letters (except the language switch label).
    final arabicLetters = RegExp(r'[؀-ۿ]');
    expect(arabicLetters.hasMatch(franco.start_playing), isFalse);
    expect(arabicLetters.hasMatch(franco.error_backend_room_waiting), isFalse);
    // The language button shows the language it switches to.
    expect(ar.language, 'Franco');
    expect(franco.language, 'عربي');
  });
}
