import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:size_config/size_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/app/app_bloc.dart';
import 'core/di/di.dart';
import 'core/localization/app_locales.dart';
import 'core/localization/gen/loc.dart';
import 'core/navigation/nav.dart';
import 'core/navigation/nav_obs.dart';
import 'core/remote/supabase_config.dart';
import 'core/repos/lang_repo.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/tokens/app_breakpoints.dart';
import 'core/utils/events.dart';
import 'modules/games_store/repo/game_media_repo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _applyInitialOrientationPolicy();
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(url: SupabaseConfig.url, publishableKey: SupabaseConfig.publishableKey);
  }
  await initDI();
  // Free space taken by media of games not played for a week (background).
  unawaited(di<GameMediaRepo>().deleteOldMedia());

  eventBus.on<UserLoggedOutEvent>().listen((_) async {
    await di<AppBloc>().loggedOut();
    final context = Nav.mainNavKey.currentContext;
    if (context != null && context.mounted) Nav.splash.replaceAll(context);
  });

  runApp(const Hatl3abApp());
}

Future<void> _applyInitialOrientationPolicy() async {
  final views = WidgetsBinding.instance.platformDispatcher.views;
  if (views.isEmpty) return;
  final view = views.first;
  if (view.devicePixelRatio <= 0) return;
  final logicalSize = view.physicalSize / view.devicePixelRatio;
  if (logicalSize.shortestSide <= 0) return;
  await SystemChrome.setPreferredOrientations(
    AppBreakpoints.preferredOrientationsFor(logicalSize),
  );
}

class Hatl3abApp extends StatefulWidget {
  const Hatl3abApp({super.key});

  @override
  State<Hatl3abApp> createState() => _Hatl3abAppState();
}

class _Hatl3abAppState extends State<Hatl3abApp> {
  bool? _lastIsTablet;

  void _syncOrientation(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.shortestSide <= 0) return;
    final isTablet = AppBreakpoints.isTabletSize(size);
    if (_lastIsTablet == isTablet) return;
    _lastIsTablet = isTablet;
    SystemChrome.setPreferredOrientations(
      AppBreakpoints.preferredOrientationsFor(size),
    );
  }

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
          theme: buildAppTheme(locale: langRepo.locale),
          locale: langRepo.locale,
          supportedLocales: Loc.supportedLocales,
          localizationsDelegates: const [
            Loc.delegate,
            FrancoFallbackDelegate(GlobalMaterialLocalizations.delegate),
            FrancoFallbackDelegate(GlobalWidgetsLocalizations.delegate),
            FrancoFallbackDelegate(GlobalCupertinoLocalizations.delegate),
          ],
          builder: (context, child) {
            _syncOrientation(context);
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
              child: child!,
            );
          },
          initialRoute: Nav.splash.name,
          routes: {for (final nav in Nav.values) nav.name: nav.getWidget},
        ),
      ),
    );
  }
}
