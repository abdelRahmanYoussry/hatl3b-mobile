import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/game_config.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/theme/tokens/app_breakpoints.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/loading/loading_widget.dart';
import 'bloc/create_game_cubit.dart';
import 'widgets/category_picker/category_picker_section.dart';
import 'widgets/helpers/helper_picker_section.dart';
import 'widgets/names/names_section.dart';
import 'widgets/split_teams/split_teams_section.dart';
import 'widgets/timer_picker/timer_picker_section.dart';

/// Scrollable single-page game creation screen.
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

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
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

          return SingleChildScrollView(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: isTablet
                  ? AppDimens.tabletPagePaddingH
                  : AppDimens.phonePagePaddingH,
              vertical: AppDimens.spaceM,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? AppDimens.tabletContentMaxWidth : double.infinity,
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
          );
        },
      ),
    );
  }
}
