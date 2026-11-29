import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/create_game/widgets/timer_picker/timer_picker_section.dart';
import 'package:size_config/size_config.dart';

Widget _wrap(Widget child) => SizeConfigInit(
      referenceWidth: 390,
      referenceHeight: 844,
      builder: (context, _) => MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('ar'),
        supportedLocales: Loc.supportedLocales,
        localizationsDelegates: const [
          Loc.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(body: child),
      ),
    );

void main() {
  testWidgets('TimerPickerSection renders all config timer options and emits selection', (tester) async {
    final config = GameConfig();
    int? picked = 60;

    await tester.pumpWidget(
      _wrap(
        TimerPickerSection(
          config: config,
          selectedSeconds: 60,
          onSelected: (v) => picked = v,
        ),
      ),
    );

    expect(find.text('30 ث'), findsOneWidget);
    expect(find.text('60 ث'), findsOneWidget);
    expect(find.text('90 ث'), findsOneWidget);
    expect(find.text('120 ث'), findsOneWidget);
    expect(find.text('بدون وقت'), findsOneWidget);

    await tester.tap(find.text('بدون وقت'));
    expect(picked, isNull);

    await tester.tap(find.text('90 ث'));
    expect(picked, 90);
  });
}
