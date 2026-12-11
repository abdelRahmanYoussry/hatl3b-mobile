import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../modules/auth/mock_login_sheet.dart';
import '../../modules/create_game/bloc/create_game_cubit.dart';
import '../../modules/create_game/create_game_page.dart';
import '../../modules/game/board_page.dart';
import '../../modules/home/bloc/home_cubit.dart';
import '../../modules/home/home_page.dart';
import '../../modules/how_to_play/how_to_play_page.dart';
import '../../modules/legal/legal_page.dart';
import '../../modules/settings/settings_page.dart';
import '../../modules/splash/splash_page.dart';
import '../di/di.dart';
import '../widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import '../widgets/icons/icon_3d.dart';
import 'nav_obs.dart';

/// Every page, sheet and dialog in the app is a value of this enum.
///
/// Adding a screen:
/// 1. add a value here,
/// 2. return its widget in [NavX.getWidget], providing the page's bloc here
///    (`BlocProvider(create: (_) => di<XBloc>()..load())`),
/// 3. open it with `Nav.x.push(context, args: ...)` / `.sheet(...)` / `.dialog(...)`.
///
/// Typed args: pass a params object (e.g. `RoomPageParams`) and check it with `is`.
enum Nav {
  splash,
  home,
  createGame,
  mockLogin,
  board,
  settings,
  howToPlay,
  terms,
  privacy,
  alertDialog;

  static final GlobalKey<NavigatorState> mainNavKey = GlobalKey<NavigatorState>();

  /// Shortcut for a confirm dialog that always returns a bool.
  ///
  /// Pass `cancelLabel: ''` for an info dialog with one «تمام» button.
  static Future<bool> alert(
    BuildContext context, {
    required String title,
    String? message,
    Icon3d? icon,
    String? confirmLabel,
    String? cancelLabel,
    bool destructive = false,
  }) async {
    final result = await Nav.alertDialog.dialog<bool>(
      context,
      args: AlertDialogParams(
        title: title,
        message: message,
        icon: icon,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
        destructive: destructive,
      ),
    );
    return result == true;
  }
}

class AlertDialogParams {
  const AlertDialogParams({
    required this.title,
    this.message,
    this.icon,
    this.confirmLabel,
    this.cancelLabel,
    this.destructive = false,
  });

  final String title;
  final String? message;
  final Icon3d? icon;
  final String? confirmLabel;
  final String? cancelLabel;
  final bool destructive;
}

extension NavX on Nav {
  Future<T?> push<T>(BuildContext context, {Object? args}) async {
    if (di<NavObs>().isLast(this)) return null;
    return Navigator.of(context).pushNamed<T>(name, arguments: args);
  }

  Future<T?> replace<T>(BuildContext context, {Object? args}) async {
    if (di<NavObs>().isLast(this)) return null;
    return Navigator.of(context).pushReplacementNamed<T, dynamic>(name, arguments: args);
  }

  Future<T?> replaceAll<T>(BuildContext context, {Object? args}) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(name, (_) => false, arguments: args);
  }

  void popUntil(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.settings.name == name);
  }

  Future<T?> sheet<T>(BuildContext context, {Object? args, bool isDismissible = true}) {
    return showModalBottomSheet<T>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: isDismissible,
      routeSettings: RouteSettings(name: name, arguments: args),
      builder: getWidget,
    );
  }

  Future<T?> dialog<T>(BuildContext context, {Object? args, bool barrierDismissible = true}) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: AppAlertDialog.barrierColor,
      routeSettings: RouteSettings(name: name, arguments: args),
      builder: getWidget,
    );
  }

  Widget getWidget(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    switch (this) {
      case Nav.splash:
        return const SplashPage();
      case Nav.home:
        return BlocProvider(
          create: (_) => di<HomeCubit>()..load(),
          child: const HomePage(),
        );
      case Nav.settings:
        return SettingsPage(balance: args is SettingsPageParams ? args.balance : null);
      case Nav.howToPlay:
        return const HowToPlayPage();
      case Nav.terms:
        return const LegalPage(doc: LegalDoc.terms);
      case Nav.privacy:
        return const LegalPage(doc: LegalDoc.privacy);
      case Nav.createGame:
        return BlocProvider(
          create: (_) => di<CreateGameCubit>()..load(),
          child: const CreateGamePage(),
        );
      case Nav.mockLogin:
        return const MockLoginSheet();
      case Nav.board:
        if (args is BoardPageParams) {
          return BoardPage(gameId: args.gameId);
        }
      case Nav.alertDialog:
        if (args is AlertDialogParams) {
          return AppAlertDialog(
            title: args.title,
            message: args.message,
            icon: args.icon,
            confirmLabel: args.confirmLabel,
            cancelLabel: args.cancelLabel,
            destructive: args.destructive,
          );
        }
    }
    return _UnknownRoute(nav: this);
  }
}

/// Shown when a route is opened with wrong / missing args (a developer bug).
class _UnknownRoute extends StatelessWidget {
  const _UnknownRoute({required this.nav});

  final Nav nav;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Invalid args for route: ${nav.name}')),
      );
}
