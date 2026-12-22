import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../auth/account_flow.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/buttons/app_icon_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/loading/app_loader.dart';
import '../auth/widgets/account_builder.dart';
import '../content/models/home_category.dart';
import '../game/board_page.dart';
import '../games_store/bloc/my_games_cubit.dart';
import '../games_store/models/game_balance.dart';
import '../online_room/room_flow.dart';
import '../settings/settings_page.dart';
import '../shop/bloc/shop_cubit.dart';
import '../shop/widgets/balance_pill.dart';
import 'bloc/home_cubit.dart';
import 'widgets/category_wheel.dart';
import 'widgets/home_banner.dart';

/// S01 · Home: the purple banner with the category wheel, the logo and the
/// main buttons. While a game is unfinished the main one is «لعبة جديدة», with
/// «كمّل الجيم» under it (owner, 22 Dec; the other way round in Figma).
///
/// Needs a [HomeCubit] above it (`Nav.home` provides one).
class HomePage extends StatelessWidget {
  const HomePage({super.key, this.onNewGame, this.onMyGames, this.onCategory});

  /// Overrides for tests; by default they open the screens.
  final VoidCallback? onNewGame;
  final VoidCallback? onMyGames;
  final ValueChanged<HomeCategory>? onCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: AccountBuilder(
          onChanged: (account) {
            final home = context.read<HomeCubit>();
            home.loadBalance(signedIn: account.signedIn);
            // Each account sees only its own unfinished game: signed in, the
            // one on the account too; signed out, the previous one hides.
            home.loadLastGame(signedIn: account.signedIn);
            // Back online: the cards that did not load.
            if (home.state.categories.failure != null) home.loadCategories();
          },
          builder: (context, account) => _States(
            child: HomeBanner(
              child: Stack(
                children: [
                  _Body(onNewGame: onNewGame, onMyGames: onMyGames, onCategory: onCategory),
                  PositionedDirectional(
                    top: AppDimens.space16,
                    start: AppDimens.space16,
                    end: AppDimens.space16,
                    child: _TopBar(account: account),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Figma `SYS · Loading categories` until the first cards (saved or from
/// the server) arrive, and `SYS · No internet` when the server can't be reached
/// (unless a game is waiting on the device: it plays without internet).
class _States extends StatelessWidget {
  const _States({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final categories = context.select((HomeCubit c) => c.state.categories);
    final failure = categories.failure;
    final hasGame = context.select((HomeCubit c) => c.state.hasGame);
    if (failure != null && !hasGame) return FailureView(failure: failure, onRetry: context.read<HomeCubit>().load);
    if (categories.loading && categories.data.isEmpty) {
      return Center(child: AppLoader(text: Loc.of(context).loading_categories));
    }
    return child;
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.account});

  final AccountInfo account;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final balance = context.select((HomeCubit c) => c.state.balance.data);
    return Row(
      children: [
        ProfileChip(
          label: account.signedIn && account.firstName.isNotEmpty ? account.firstName : loc.home_sign_in,
          signedIn: account.signedIn,
          onPressed: () => account.signedIn ? _openSettings(context, balance) : AccountFlow.signIn(context),
        ),
        const Spacer(),
        if (account.signedIn && balance != null) ...[
          BalancePill(label: BalancePill.labelFor(loc, balance), onPressed: () => _openBalance(context)),
          SizedBox(width: AppDimens.space8),
        ],
        AppIconButton(
          icon: Icon3d.settingsOrange,
          tooltip: loc.settings,
          variant: AppIconButtonVariant.onBrand,
          small: true,
          onPressed: () => _openSettings(context, balance),
        ),
      ],
    );
  }

  static Future<void> _openBalance(BuildContext context) async {
    await Nav.balance.push<void>(context);
    if (context.mounted) await context.read<HomeCubit>().loadBalance(signedIn: AccountBuilder.current.signedIn);
  }

  static Future<void> _openSettings(BuildContext context, GameBalance? balance) async {
    await Nav.settings.push(context, args: SettingsPageParams(balance: balance));
    // A sign out / delete in Settings changes the balance pill and the game.
    if (!context.mounted) return;
    final home = context.read<HomeCubit>();
    final signedIn = AccountBuilder.current.signedIn;
    await Future.wait([home.loadBalance(signedIn: signedIn), home.loadLastGame(signedIn: signedIn)]);
  }
}

/// The logo and buttons (start side) and the category wheel (end side).
class _Body extends StatelessWidget {
  const _Body({this.onNewGame, this.onMyGames, this.onCategory});

  final VoidCallback? onNewGame;
  final VoidCallback? onMyGames;
  final ValueChanged<HomeCategory>? onCategory;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<HomeCubit>().state;
    return Padding(
      padding: EdgeInsetsDirectional.only(start: AppDimens.space24, end: AppDimens.space12),
      child: Row(
        children: [
          SizedBox(
            width: AppDimens.homeActionsWidth,
            child: _Actions(
              hasGame: state.hasGame,
              onContinue: () => _continue(context),
              onNewGame: () => _newGame(context),
              onMyGames: onMyGames ?? () => _myGames(context),
            ),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                height: AppDimens.homeStageHeight,
                child: FittedBox(
                  child: CategoryWheel(
                    categories: state.categories.data,
                    showNewBadge: state.hasNewCategories,
                    onOpen: (category) => _openCategory(context, category),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// «كمّل الجيم» opens the running online room first, else the unfinished
  /// game.
  Future<void> _continue(BuildContext context) async {
    if (context.read<HomeCubit>().state.room case final room?) {
      await RoomFlow.comeBack(context, room.id);
      if (context.mounted) await context.read<HomeCubit>().loadLastGame(signedIn: AccountBuilder.current.signedIn);
      return;
    }
    final game = context.read<HomeCubit>().state.lastGame;
    if (game == null) return;
    final left = await Nav.board.push<bool>(context, args: BoardPageParams(gameId: game.id));
    if (!context.mounted) return;
    await context.read<HomeCubit>().loadLastGame(signedIn: AccountBuilder.current.signedIn);
    // Left the game through the door: tell them it is saved (Figma
    // `SYS · Home game saved`). Not after a game that failed to open.
    if (left == true && context.mounted && context.read<HomeCubit>().state.lastGame != null) {
      context.showMessage(Loc.of(context).game_saved, tone: ToastTone.success);
    }
  }

  /// «ألعابي» on the server; without it (no env file) it is not ready yet.
  Future<void> _myGames(BuildContext context) async {
    if (!di.isRegistered<MyGamesCubit>()) return context.showMessage(Loc.of(context).coming_soon);
    await Nav.myGames.push<void>(context);
    if (context.mounted) await context.read<HomeCubit>().loadLastGame(signedIn: AccountBuilder.current.signedIn);
  }

  /// A card: a new game with its category picked. With no games left the
  /// player goes to the packages first, and the game opens after a purchase.
  /// A guest goes straight in (the free game is asked for at «ابدأ اللعب»).
  Future<void> _openCategory(BuildContext context, HomeCategory category) async {
    final balance = context.read<HomeCubit>().state.balance.data;
    if (balance != null && !balance.canStartGame) {
      if (!di.isRegistered<ShopCubit>()) return context.showMessage(Loc.of(context).no_balance_title);
      final bought = await Nav.outOfGames.dialog<bool>(context);
      if (!context.mounted) return;
      await context.read<HomeCubit>().loadBalance(signedIn: AccountBuilder.current.signedIn);
      if (bought != true || !context.mounted) return;
    }
    if (onCategory != null) return onCategory!(category);
    await _newGame(context, categoryId: category.id);
  }

  /// A new game; [categoryId] (a home card) starts picked.
  Future<void> _newGame(BuildContext context, {String? categoryId}) async {
    if (onNewGame != null && categoryId == null) return onNewGame!();
    await RoomFlow.newGame(context, categoryId: categoryId);
    if (context.mounted) await context.read<HomeCubit>().loadLastGame(signedIn: AccountBuilder.current.signedIn);
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.hasGame, required this.onContinue, required this.onNewGame, required this.onMyGames});

  final bool hasGame;
  final VoidCallback onContinue;
  final VoidCallback onNewGame;
  final VoidCallback onMyGames;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: AppDimens.homeLogoBoxWidth,
          height: AppDimens.homeLogoBoxHeight,
          child: Center(child: HomeLogo(width: AppDimens.homeLogoWidth)),
        ),
        SizedBox(height: AppDimens.space12),
        AppButton(
          label: hasGame ? loc.new_game : loc.home_play,
          icon: Icon3d.newGame,
          expand: true,
          onPressed: onNewGame,
        ),
        SizedBox(height: AppDimens.space12),
        Row(
          children: [
            AppIconButton(
              icon: Icon3d.howToPlayOrange,
              tooltip: loc.how_to_play,
              variant: AppIconButtonVariant.soft,
              onPressed: () => Nav.howToPlay.push(context),
            ),
            SizedBox(width: AppDimens.space8),
            Expanded(
              child: AppButton(
                label: loc.my_games,
                icon: Icon3d.myGames,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: onMyGames,
              ),
            ),
            if (hasGame) ...[
              SizedBox(width: AppDimens.space8),
              Expanded(
                child: ValueListenableBuilder(
                  valueListenable: RoomFlow.opening,
                  builder: (context, opening, _) => AppButton(
                    label: loc.home_continue,
                    icon: Icon3d.continueGame,
                    variant: AppButtonVariant.soft,
                    size: AppButtonSize.medium,
                    expand: true,
                    waiting: opening != null,
                    onPressed: onContinue,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
