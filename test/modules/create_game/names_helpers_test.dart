import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/create_game/widgets/helpers/helper_picker_section.dart';
import 'package:hatl3ab/modules/create_game/widgets/names/names_section.dart';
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
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );

void main() {
  testWidgets('NamesSection shows required error when cleared and reports changes', (tester) async {
    String? gameName;
    await tester.pumpWidget(
      _wrap(
        NamesSection(
          initialGameName: '',
          initialTeamAName: 'الفريق الأول',
          initialTeamBName: 'الفريق الثاني',
          onGameNameChanged: (v) => gameName = v,
          onTeamAChanged: (_) {},
          onTeamBChanged: (_) {},
        ),
      ),
    );
    expect(find.text('مطلوب'), findsOneWidget); // empty game name
    await tester.enterText(find.byType(TextField).first, 'سهرة');
    await tester.pump();
    expect(gameName, 'سهرة');
    expect(find.text('مطلوب'), findsNothing);
  });

  testWidgets('HelperPickerSection lists all helpers per team and reports toggles', (tester) async {
    tester.view.physicalSize = const Size(390, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final config = GameConfig();
    final toggles = <(TeamSide, HelperId)>[];
    await tester.pumpWidget(
      _wrap(
        HelperPickerSection(
          config: config,
          teamAName: 'أ',
          teamBName: 'ب',
          teamAHelpers: const [HelperId.callFriend, HelperId.twoAnswers, HelperId.benchPlayer],
          teamBHelpers: const [HelperId.callFriend],
          onToggle: (t, h) => toggles.add((t, h)),
        ),
      ),
    );

    expect(find.text('كلّم صاحبك'), findsNWidgets(2));
    expect(find.text('ردّها عليهم'), findsNWidgets(2));
    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);

    // Team A is full -> tapping unselected bounceBack does nothing
    await tester.tap(find.text('ردّها عليهم').first);
    // Team B has room -> tap works
    await tester.ensureVisible(find.text('ردّها عليهم').last);
    await tester.tap(find.text('ردّها عليهم').last);
    expect(toggles, [(TeamSide.b, HelperId.bounceBack)]);
  });
}
