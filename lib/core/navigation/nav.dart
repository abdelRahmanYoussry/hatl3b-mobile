import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../modules/auth/bloc/password_reset_cubit.dart';
import '../../modules/auth/bloc/sign_up_cubit.dart';
import '../../modules/auth/forgot_password_page.dart';
import '../../modules/auth/free_game_gate_page.dart';
import '../../modules/auth/mock_login_sheet.dart';
import '../../modules/auth/sign_in_page.dart';
import '../../modules/auth/sign_up_page.dart';
import '../../modules/auth/widgets/account_pickers.dart';
import '../../modules/create_game/bloc/create_game_cubit.dart';
import '../../modules/create_game/create_game_page.dart';
import '../../modules/create_game/bloc/new_game_cubit.dart';
import '../../modules/create_game/new_game_page.dart';
import '../../modules/create_game/widgets/new_game/split_teams_dialog.dart';
import '../../modules/create_game/widgets/new_game/trial_question_dialog.dart';
import '../../modules/game/bloc/game_cubit.dart';
import '../../modules/games_store/bloc/my_games_cubit.dart';
import '../../modules/games_store/my_games_page.dart';
import '../../modules/game/board_page.dart';
import '../../modules/game/widgets/helper_reveal.dart';
import '../../modules/game/widgets/question_media.dart';
import '../../modules/home/bloc/home_cubit.dart';
import '../../modules/home/home_page.dart';
import '../../modules/how_to_play/how_to_play_page.dart';
import '../../modules/legal/legal_page.dart';
import '../../modules/online_room/bloc/room_cubit.dart';
import '../../modules/online_room/join_room_page.dart';
import '../../modules/online_room/models/room.dart';
import '../../modules/online_room/room_page.dart';
import '../../modules/online_room/widgets/room_code.dart';
import '../../modules/online_room/widgets/room_exit_dialog.dart';
import '../../modules/settings/settings_page.dart';
import '../../modules/shop/balance_page.dart';
import '../../modules/shop/bloc/shop_cubit.dart';
import '../../modules/shop/packages_page.dart';
import '../../modules/splash/splash_page.dart';
import '../di/di.dart';
import '../widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import '../widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';
import '../widgets/dialogs/choice_dialog.dart';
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
  freeGameGate,
  signUp,
  signIn,
  forgotPassword,
  countryPicker,
  birthDatePicker,
  trialQuestion,
  splitTeams,
  board,
  helperReveal,
  callFriend,
  benchPicker,
  mediaFullscreen,
  settings,
  howToPlay,
  terms,
  privacy,
  balance,
  packages,
  outOfGames,
  myGames,
  choice,
  joinRoom,
  roomReady,
  room,
  roomExit,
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
    bool primary = false,
    bool soft = false,
    Icon3d? confirmIcon,
    bool barrierDismissible = true,
    Rect? flyFrom,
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
        primary: primary,
        soft: soft,
        confirmIcon: confirmIcon,
        flyFrom: flyFrom,
      ),
      barrierDismissible: barrierDismissible,
      ownMotion: flyFrom != null && icon != null,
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
    this.primary = false,
    this.soft = false,
    this.confirmIcon,
    this.flyFrom,
  });

  final String title;
  final String? message;
  final Icon3d? icon;
  final String? confirmLabel;
  final String? cancelLabel;
  final bool destructive;
  final bool primary;
  final bool soft;
  final Icon3d? confirmIcon;

  /// The tapped button: its icon flies into the dialog (Figma `Popup icon motion`).
  final Rect? flyFrom;
}

extension NavX on Nav {
  /// Opens the page and returns what it pops with, when that is a [T].
  ///
  /// The routes come from a plain `routes` map (dynamic results), so the
  /// route is pushed untyped and the result checked here: a typed
  /// `pushNamed<bool>` would fail its cast.
  Future<T?> push<T>(BuildContext context, {Object? args}) async {
    if (di<NavObs>().isLast(this)) return null;
    final result = await Navigator.of(context).pushNamed<Object?>(name, arguments: args);
    return result is T ? result : null;
  }

  Future<T?> replace<T>(BuildContext context, {Object? args}) async {
    if (di<NavObs>().isLast(this)) return null;
    final result = await Navigator.of(context).pushReplacementNamed<Object?, Object?>(name, arguments: args);
    return result is T ? result : null;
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

  /// [ownMotion]: the page draws its own scrim and entrance (the Figma
  /// motions), so the route adds neither.
  Future<T?> dialog<T>(BuildContext context, {Object? args, bool barrierDismissible = true, bool ownMotion = false}) {
    if (ownMotion) {
      return showGeneralDialog<T>(
        context: context,
        barrierDismissible: barrierDismissible,
        barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
        barrierColor: Colors.transparent,
        transitionDuration: Duration.zero,
        routeSettings: RouteSettings(name: name, arguments: args),
        pageBuilder: (context, _, _) => getWidget(context),
      );
    }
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
        return BlocProvider(create: (_) => di<HomeCubit>()..load(), child: const HomePage());
      case Nav.settings:
        return SettingsPage(balance: args is SettingsPageParams ? args.balance : null);
      case Nav.howToPlay:
        return const HowToPlayPage();
      case Nav.terms:
        return const LegalPage(doc: LegalDoc.terms);
      case Nav.privacy:
        return const LegalPage(doc: LegalDoc.privacy);
      case Nav.balance:
        return BlocProvider(
          create: (_) => di<ShopCubit>()
            ..refreshBalance()
            ..loadHistory(),
          child: const BalancePage(),
        );
      case Nav.packages:
        return BlocProvider(create: (_) => di<ShopCubit>()..load(), child: const PackagesPage());
      case Nav.outOfGames:
        return BlocProvider(create: (_) => di<ShopCubit>()..load(), child: const OutOfGamesDialog());
      case Nav.myGames:
        return BlocProvider(create: (_) => di<MyGamesCubit>()..load(), child: const MyGamesPage());
      case Nav.createGame:
        // The new design runs on the server catalog; the old page is the
        // offline fallback (no env file).
        if (di.isRegistered<NewGameCubit>()) {
          final params = args is NewGamePageParams ? args : const NewGamePageParams();
          return BlocProvider(
            create: (_) => di<NewGameCubit>()..load(pick: params.categoryId, online: params.online),
            child: NewGamePage(online: params.online),
          );
        }
        return BlocProvider(create: (_) => di<CreateGameCubit>()..load(), child: const CreateGamePage());
      case Nav.mockLogin:
        return const MockLoginSheet();
      case Nav.freeGameGate:
        return BlocProvider(create: (_) => di<HomeCubit>()..loadCategories(), child: const FreeGameGatePage());
      case Nav.signUp:
        return BlocProvider(create: (_) => di<SignUpCubit>(), child: const SignUpPage());
      case Nav.signIn:
        return SignInPage(email: args is SignInPageParams ? args.email : null);
      case Nav.forgotPassword:
        return BlocProvider(create: (_) => di<PasswordResetCubit>(), child: const ForgotPasswordPage());
      case Nav.countryPicker:
        return CountryPickerDialog(selected: args is String ? args : SignUpState.defaultCountryCode);
      case Nav.birthDatePicker:
        return BirthDatePickerDialog(initial: args is DateTime ? args : null);
      case Nav.trialQuestion:
        if (args is TrialQuestionParams) {
          return BlocProvider.value(
            value: args.cubit,
            child: TrialQuestionDialog(category: args.category, index: args.index),
          );
        }
      case Nav.splitTeams:
        if (args is SplitTeamsParams) {
          Widget dialog({GlobalKey? iconKey, bool hideIcon = false}) => BlocProvider.value(
            value: args.cubit,
            child: SplitTeamsDialog(iconKey: iconKey, hideIcon: hideIcon),
          );
          final from = args.flyFrom;
          if (from == null) return dialog();
          return PopupIconMotion(
            from: from,
            icon: Icon3d.shuffleTeams,
            script: FlyScript.dice,
            builder: (iconKey, hideIcon) => dialog(iconKey: iconKey, hideIcon: hideIcon),
          );
        }
      case Nav.board:
        if (args is BoardPageParams) {
          return BlocProvider(create: (_) => di<GameCubit>()..load(args.gameId), child: const BoardPage());
        }
      case Nav.choice:
        if (args is ChoiceDialogParams) return ChoiceDialog(params: args);
      case Nav.joinRoom:
        return const JoinRoomPage();
      case Nav.roomReady:
        if (args is Room) return RoomReadyDialog(room: args);
      case Nav.room:
        if (args is RoomPageParams) {
          return BlocProvider<RoomCubit>(
            create: (_) => args.cubit,
            child: RoomPage(joined: args.joined),
          );
        }
      case Nav.roomExit:
        return const RoomExitDialog();
      case Nav.helperReveal:
        if (args is HelperRevealParams) return HelperRevealCard(params: args);
      case Nav.callFriend:
        if (args is GameCubit) return BlocProvider.value(value: args, child: const CallFriendCard());
      case Nav.benchPicker:
        if (args is BenchPickerParams) return BenchPickerDialog(params: args);
      case Nav.mediaFullscreen:
        if (args is MediaItem) return MediaFullscreenPage(item: args);
      case Nav.alertDialog:
        if (args is AlertDialogParams) {
          Widget dialog({GlobalKey? iconKey, bool hideIcon = false}) => AppAlertDialog(
            title: args.title,
            message: args.message,
            icon: args.icon,
            confirmLabel: args.confirmLabel,
            cancelLabel: args.cancelLabel,
            destructive: args.destructive,
            primary: args.primary,
            soft: args.soft,
            confirmIcon: args.confirmIcon,
            iconKey: iconKey,
            hideIcon: hideIcon,
          );
          final from = args.flyFrom;
          final icon = args.icon;
          if (from == null || icon == null) return dialog();
          return PopupIconMotion(
            from: from,
            icon: icon,
            builder: (iconKey, hideIcon) => dialog(iconKey: iconKey, hideIcon: hideIcon),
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
