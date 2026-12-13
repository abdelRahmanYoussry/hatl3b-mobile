import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/remote/backend_error.dart';
import '../../core/remote/failure.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/buttons/app_icon_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/loading/app_loader.dart';
import '../auth/account_flow.dart';
import '../content/models/catalog_category.dart';
import '../game/board_page.dart';
import '../shop/bloc/shop_cubit.dart';
import 'bloc/new_game_cubit.dart';
import 'widgets/new_game/category_fly.dart';
import 'widgets/new_game/categories_step.dart';
import 'widgets/new_game/picked_rail.dart';
import 'widgets/new_game/teams_step.dart';

/// Route arguments for [Nav.createGame]: [categoryId] starts picked (a card
/// tapped on the home).
class NewGamePageParams {
  const NewGamePageParams({this.categoryId});

  final String? categoryId;
}

/// The new game (Figma S02): step 1 picks the categories, step 2 names the
/// game and the teams and picks their helpers. The picked categories stay
/// down the side on both steps.
///
/// «ابدأ اللعب»: a guest signs up first (the free game gate); with no games
/// left a dialog says so (the packages popup comes with the shop screens).
class NewGamePage extends StatefulWidget {
  const NewGamePage({super.key});

  @override
  State<NewGamePage> createState() => _NewGamePageState();
}

class _NewGamePageState extends State<NewGamePage> {
  int _step = 0;
  bool _seeded = false;

  /// Picked cards fly to the rail (Figma `Category fly`).
  final _fly = CategoryFly();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final loc = Loc.of(context);
    final days = loc.weekdays.split(',');
    context.read<NewGameCubit>()
      ..seedDefaultTeamNames(teamA: loc.team_a_label, teamB: loc.team_b_label)
      ..seedGameName(loc.cg_game_default(days[(DateTime.now().weekday - 1) % days.length]));
  }

  Future<void> _start() async {
    final cubit = context.read<NewGameCubit>();
    if (!await AccountFlow.requireAccount(context) || !mounted) return;
    // The player may have just signed up: their balance, not the guest's.
    await cubit.refreshAccount();
    if (!mounted) return;
    if (!cubit.state.hasGameToPlay) return _noBalance();

    final game = await cubit.startGame();
    if (!mounted) return;
    if (game == null) {
      final failure = cubit.state.start.failure;
      if (failure is BackendFailure && failure.error == BackendError.insufficientBalance) return _noBalance();
      if (failure != null) context.showFailure(failure);
      return;
    }
    await Nav.board.replace(context, args: BoardPageParams(gameId: game.id));
  }

  /// «رصيدك خلص!» with the packages; after a purchase the game starts.
  Future<void> _noBalance() async {
    if (di.isRegistered<ShopCubit>()) {
      final bought = await Nav.outOfGames.dialog<bool>(context);
      if (bought == true && mounted) return _start();
      return;
    }
    final loc = Loc.of(context);
    await Nav.alert(
      context,
      title: loc.no_balance_title,
      message: loc.no_balance_body,
      icon: Icon3d.pack1,
      cancelLabel: '',
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step = 0);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(AppDimens.space16, AppDimens.space16, AppDimens.space16, 0),
            child: BlocBuilder<NewGameCubit, NewGameState>(
              buildWhen: (a, b) => a.sections != b.sections || a.config != b.config,
              builder: (context, state) {
                if (state.sections.failure != null) {
                  return Column(
                    children: [
                      _Header(step: _step, onBack: () => Navigator.of(context).maybePop()),
                      Expanded(
                        child: FailureView(
                          failure: state.sections.failure!,
                          onRetry: context.read<NewGameCubit>().load,
                        ),
                      ),
                    ],
                  );
                }
                if (!state.isLoaded) return Center(child: AppLoader(text: Loc.of(context).loading_categories));
                return _body(context, state);
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, NewGameState loaded) {
    final indexes = {
      for (final (i, category) in [for (final s in loaded.sections.data) ...s.categories].indexed) category.id: i,
    };
    int indexOf(CatalogCategory category) => indexes[category.id] ?? 0;
    // The landscape keyboard leaves no room for the header and the rail: the
    // fields get it.
    // Read above the Scaffold, which hides the keyboard from its body.
    final typing = MediaQuery.viewInsetsOf(this.context).bottom > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!typing) ...[
          _Header(
            step: _step,
            onBack: () => _step == 0 ? Navigator.of(context).maybePop() : setState(() => _step = 0),
            onNext: () => setState(() => _step = 1),
          ),
          SizedBox(height: AppDimens.space16),
        ],
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _step == 0
                    ? RepositoryProvider.value(value: _fly, child: CategoriesStep(indexOf: indexOf))
                    : TeamsStep(onStart: _start),
              ),
              if (!typing) ...[
                SizedBox(width: AppDimens.space16),
                Padding(
                  padding: EdgeInsets.only(bottom: AppDimens.space16),
                  child: BlocBuilder<NewGameCubit, NewGameState>(
                    buildWhen: (a, b) => a.selectedCategoryIds != b.selectedCategoryIds,
                    builder: (context, state) => PickedRail(
                      picked: state.selectedCategories,
                      slots: state.config!.categoriesPerGame,
                      indexOf: indexOf,
                      onRemove: (category) => context.read<NewGameCubit>().toggleCategory(category.id),
                      slotKey: _fly.slotKey,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// X (or back on step 2), the title, «1 من 2» and «التالي».
class _Header extends StatelessWidget {
  const _Header({required this.step, required this.onBack, this.onNext});

  final int step;
  final VoidCallback onBack;
  final VoidCallback? onNext;

  static const _steps = 2;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return BlocBuilder<NewGameCubit, NewGameState>(
      builder: (context, state) {
        final perGame = state.config?.categoriesPerGame ?? 0;
        return SizedBox(
          height: AppDimens.buttonS,
          child: Row(
            children: [
              AppIconButton(
                icon: step == 0 ? Icon3d.close : Icon3d.arrow,
                tooltip: step == 0 ? loc.close : loc.back,
                small: true,
                onPressed: onBack,
              ),
              SizedBox(width: AppDimens.space12),
              Expanded(
                child: Text(
                  step == 0 ? loc.cg_pick_title(perGame) : loc.cg_teams_title,
                  style: styles.h2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4 / 2),
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                ),
                child: Text(loc.cg_step(step + 1, _steps), style: styles.caption.copyWith(color: AppColors.textBrand)),
              ),
              if (step == 0 && onNext != null) ...[
                SizedBox(width: AppDimens.space16),
                AppButton(
                  label: loc.next,
                  icon: Icon3d.arrowLeft,
                  size: AppButtonSize.small,
                  onPressed: state.selectedCategoryIds.length == perGame && perGame > 0 ? onNext : null,
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
