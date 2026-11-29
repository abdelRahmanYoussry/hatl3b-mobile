import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/modules/create_game/widgets/split_teams/split_teams_section.dart';
import 'package:hatl3ab/modules/game/models/player.dart';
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
  testWidgets('SplitTeamsSection expands, steps player count, and displays split results', (tester) async {
    final config = GameConfig();
    var count = 3;
    var splitCalled = false;

    await tester.pumpWidget(
      _wrap(
        SplitTeamsSection(
          config: config,
          teamAName: 'الأول',
          teamBName: 'التاني',
          playerCount: count,
          playerNames: const ['أحمد', 'سارة', 'عمر'],
          teamAPlayers: const [Player(name: 'أحمد'), Player(name: 'سارة')],
          teamBPlayers: const [Player(name: 'عمر')],
          canSplit: true,
          onCountChanged: (v) => count = v,
          onPlayerNameChanged: (_, __) {},
          onSplit: () => splitCalled = true,
        ),
      ),
    );

    // Collapsed initially -> stepper not visible
    expect(find.text('عدد اللاعبين'), findsNothing);

    // Tap header to expand
    await tester.tap(find.text('قسّملي الفرق'));
    await tester.pumpAndSettle();

    expect(find.text('عدد اللاعبين'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('• أحمد'), findsOneWidget);
    expect(find.text('• عمر'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(count, 4);

    await tester.tap(find.text('قسّم'));
    expect(splitCalled, isTrue);
  });
}
