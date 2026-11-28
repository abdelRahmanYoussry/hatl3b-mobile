import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:size_config/size_config.dart';

import 'core/app/app_bloc.dart';
import 'core/di/di.dart';
import 'core/localization/gen/loc.dart';
import 'core/navigation/nav.dart';
import 'core/navigation/nav_obs.dart';
import 'core/repos/lang_repo.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/events.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initDI();

  eventBus.on<UserLoggedOutEvent>().listen((_) async {
    await di<AppBloc>().loggedOut();
    final context = Nav.mainNavKey.currentContext;
    if (context != null && context.mounted) Nav.splash.replaceAll(context);
  });

  runApp(const Hatl3abApp());
}

class Hatl3abApp extends StatelessWidget {
  const Hatl3abApp({super.key});

  @override
  Widget build(BuildContext context) {
    final langRepo = di<LangRepo>();
    return SizeConfigInit(
      // Figma frame size: update if the new design uses a different frame.
      referenceWidth: 390,
      referenceHeight: 844,
      builder: (context, orientation) => ListenableBuilder(
        listenable: langRepo,
        builder: (context, _) => MaterialApp(
          title: 'Hatl3ab',
          debugShowCheckedModeBanner: false,
          navigatorKey: Nav.mainNavKey,
          navigatorObservers: [di<NavObs>()],
          theme: buildAppTheme(),
          locale: langRepo.locale,
          supportedLocales: Loc.supportedLocales,
          localizationsDelegates: const [
            Loc.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
            child: child!,
          ),
          initialRoute: Nav.splash.name,
          routes: {for (final nav in Nav.values) nav.name: nav.getWidget},
        ),
      ),
    );
  }
}
