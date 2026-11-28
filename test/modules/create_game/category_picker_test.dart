import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/config/game_config.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/theme/app_theme.dart';
import 'package:hatl3ab/core/utils/states/generic_state.dart';
import 'package:hatl3ab/modules/content/models/category.dart';
import 'package:hatl3ab/modules/content/models/content_bundle.dart';
import 'package:hatl3ab/modules/content/models/section.dart';
import 'package:hatl3ab/modules/create_game/bloc/create_game_state.dart';
import 'package:hatl3ab/modules/create_game/widgets/category_picker/category_picker_section.dart';
import 'package:size_config/size_config.dart';

ContentBundle _bundle() => ContentBundle(
      sections: [
        Section(
          id: 's1',
          name: 'مصر',
          categories: const [
            Category(id: 'c1', name: 'تاريخ', image: 'media/x.png', description: 'وصف التاريخ', questions: []),
            Category(id: 'c2', name: 'أكل', image: 'media/x.png', description: 'وصف الأكل', questions: []),
          ],
        ),
      ],
    );

Widget _wrap(Widget child, Size size) => MediaQuery(
      data: MediaQueryData(size: size),
      child: SizeConfigInit(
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
      ),
    );

void main() {
  final config = GameConfig();

  testWidgets('shows games-left badge, disables 0-left card, opens info sheet, and toggles', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final toggled = <String>[];
    final state = CreateGameState(
      content: GenericDataState<ContentBundle>(data: _bundle()),
      gamesLeftByCategory: const {'c1': 2, 'c2': 0},
    );

    await tester.pumpWidget(
      _wrap(
        CategoryPickerSection(
          state: state,
          config: config,
          onSearchChanged: (_) {},
          onRandomFill: () {},
          onToggleCategory: toggled.add,
          onRemoveCategory: (_) {},
        ),
        const Size(390, 1600),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('فاضل 2'), findsOneWidget);
    expect(find.text('خلصت'), findsOneWidget);
    expect(find.text('المختار 0/6'), findsOneWidget);

    await tester.tap(find.text('تاريخ'));
    await tester.tap(find.text('أكل')); // disabled -> no callback
    expect(toggled, ['c1']);

    await tester.tap(find.byIcon(Icons.info_outline_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('وصف التاريخ'), findsOneWidget);
  });
}
