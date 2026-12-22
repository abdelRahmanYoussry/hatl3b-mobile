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
import 'modules/auth/bloc/account_cubit.dart';
import 'modules/games_store/repo/game_media_repo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(AppBreakpoints.orientations);
  // Full screen everywhere: the status and navigation bars are hidden and come
  // back over the app for a moment on a swipe from the edge.
  await _hideSystemBars();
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

class Hatl3abApp extends StatefulWidget {
  const Hatl3abApp({super.key});

  @override
  State<Hatl3abApp> createState() => _Hatl3abAppState();
}

class _Hatl3abAppState extends State<Hatl3abApp> {
  // Some Android versions bring the bars back after another app or the
  // keyboard; hide them again whenever the app comes back.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  void _onResume() {
    unawaited(_hideSystemBars());
    // Started without internet: ask for the account again.
    if (di.isRegistered<AccountCubit>()) unawaited(di<AccountCubit>().retryRestore());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final langRepo = di<LangRepo>();
    return SizeConfigInit(
      // Figma frame: 844 x 390 landscape. size_config measures the short side
      // as the width in every orientation, so pass it short side first.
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
            // Full screen: the pages draw edge to edge, under a camera notch
            // too, with no padding (the bars are hidden).
            final media = MediaQuery.of(context);
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: _systemBars,
              child: MediaQuery(
                data: media
                    .removePadding(removeLeft: true, removeTop: true, removeRight: true, removeBottom: true)
                    .removeViewPadding(removeLeft: true, removeTop: true, removeRight: true, removeBottom: true)
                    .copyWith(textScaler: TextScaler.noScaling),
                child: child!,
              ),
            );
          },
          initialRoute: Nav.splash.name,
          routes: {for (final nav in Nav.values) nav.name: nav.getWidget},
        ),
      ),
    );
  }
}

Future<void> _hideSystemBars() => SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

/// Transparent status and navigation bars with white icons (while a swipe
/// shows them over the app).
const _systemBars = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: Colors.transparent,
  systemNavigationBarDividerColor: Colors.transparent,
  systemNavigationBarIconBrightness: Brightness.light,
  systemNavigationBarContrastEnforced: false,
);
