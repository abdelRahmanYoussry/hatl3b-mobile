import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../core/config/game_config.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/tokens/app_breakpoints.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/loading/loading_widget.dart';
import '../game/board_page.dart';
import 'bloc/create_game_cubit.dart';
import 'widgets/category_picker/category_picker_section.dart';
import 'widgets/helpers/helper_picker_section.dart';
import 'widgets/names/names_section.dart';
import 'widgets/split_teams/split_teams_section.dart';
import 'widgets/timer_picker/timer_picker_section.dart';

/// Scrollable single-page game creation screen with pinned "Start game" bar.
class CreateGamePage extends StatefulWidget {
  const CreateGamePage({super.key});

  @override
  State<CreateGamePage> createState() => _CreateGamePageState();
}

class _CreateGamePageState extends State<CreateGamePage> {
  bool _seededDefaults = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_seededDefaults) {
      _seededDefaults = true;
      final loc = Loc.of(context);
      context.read<CreateGameCubit>().seedDefaultTeamNames(
            teamA: loc.team_a_label,
            teamB: loc.team_b_label,
          );
    }
  }

  Future<void> _onStartPressed(BuildContext context, CreateGameCubit cubit) async {
    if (!di<AppBloc>().state.isLoggedIn) {
      final signedIn = await Nav.mockLogin.sheet<bool>(context);
      if (signedIn != true || !context.mounted) return;
    }

    final game = await cubit.createAndSaveGame();
    if (!context.mounted) return;
    if (game == null) {
      final failure = cubit.state.createStatus.failure;
      if (failure != null) context.showFailure(failure);
      return;
    }

    await Nav.board.replace(context, args: BoardPageParams(gameId: game.id));
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final config = di<GameConfig>();
    final isTablet = context.isTablet;

    return Scaffold(
      appBar: AppBar(title: Text(loc.create_game_title)),
      body: BlocBuilder<CreateGameCubit, CreateGameState>(
        builder: (context, state) {
          final cubit = context.read<CreateGameCubit>();
          if (state.content.loading) {
            return const Center(child: LoadingWidget());
          }
          if (state.content.failure != null) {
            return FailureView(
              failure: state.content.failure!,
              onRetry: cubit.load,
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: isTablet
                        ? AppDimens.tabletPagePaddingH
                        : AppDimens.phonePagePaddingH,
                    vertical: AppDimens.spaceM,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            isTablet ? AppDimens.tabletContentMaxWidth : double.infinity,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          CategoryPickerSection(
                            state: state,
                            config: config,
                            onSearchChanged: cubit.setSearchQuery,
                            onRandomFill: cubit.fillRandomCategories,
                            onToggleCategory: cubit.toggleCategory,
                            onRemoveCategory: cubit.removeCategory,
                          ),
                          SizedBox(height: AppDimens.spaceM),
                          NamesSection(
                            initialGameName: state.gameName,
                            initialTeamAName: state.teamAName,
                            initialTeamBName: state.teamBName,
                            onGameNameChanged: cubit.setGameName,
                            onTeamAChanged: cubit.setTeamAName,
                            onTeamBChanged: cubit.setTeamBName,
                          ),
                          SizedBox(height: AppDimens.spaceM),
                          HelperPickerSection(
                            config: config,
                            teamAName: state.teamAName,
                            teamBName: state.teamBName,
                            teamAHelpers: state.teamAHelpers,
                            teamBHelpers: state.teamBHelpers,
                            onToggle: cubit.toggleHelper,
                          ),
                          SizedBox(height: AppDimens.spaceM),
                          TimerPickerSection(
                            config: config,
                            selectedSeconds: state.timerSeconds,
                            onSelected: cubit.setTimerSeconds,
                          ),
                          SizedBox(height: AppDimens.spaceM),
                          SplitTeamsSection(
                            config: config,
                            teamAName: state.teamAName,
                            teamBName: state.teamBName,
                            playerCount: state.splitPlayerCount,
                            playerNames: state.splitPlayerNames,
                            teamAPlayers: state.teamAPlayers,
                            teamBPlayers: state.teamBPlayers,
                            canSplit: state.canSplit(config),
                            onCountChanged: cubit.setSplitPlayerCount,
                            onPlayerNameChanged: cubit.setSplitPlayerName,
                            onSplit: cubit.splitTeams,
                          ),
                          SizedBox(height: AppDimens.spaceL),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(
                    top: BorderSide(color: AppColors.border, width: AppDimens.borderThin),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: isTablet
                          ? AppDimens.tabletPagePaddingH
                          : AppDimens.phonePagePaddingH,
                      vertical: AppDimens.spaceS,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth:
                              isTablet ? AppDimens.tabletActionMaxWidth : double.infinity,
                        ),
                        child: AppButton(
                          label: loc.start_game_button,
                          loading: state.createStatus.loading,
                          icon: Icon(Icons.play_arrow_rounded, size: AppDimens.iconM),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.action,
                            foregroundColor: AppColors.onAction,
                            minimumSize: Size(double.infinity, AppDimens.buttonHeightLarge),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppDimens.radiusM),
                            ),
                            textStyle: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.onAction,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          onPressed: state.canStart(config)
                              ? () => _onStartPressed(context, cubit)
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
