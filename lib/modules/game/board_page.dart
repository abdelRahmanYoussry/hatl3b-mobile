import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/loading/app_loader.dart';
import 'bloc/game_cubit.dart';
import 'models/pending_move.dart';
import 'widgets/board_grid.dart';
import 'widgets/game_sounds.dart';
import 'widgets/game_top_bar.dart';
import 'widgets/question_view.dart';
import 'widgets/result_confetti.dart';
import 'widgets/result_view.dart';

/// Route arguments for [BoardPage].
class BoardPageParams {
  const BoardPageParams({required this.gameId});

  final String gameId;
}

/// The game (Figma S03–S06): the board, the open question and its answer,
/// then the winner. Runs on the [GameCubit] that [Nav.board] provides; an
/// online room puts its own cubit and its own way out around it.
class BoardPage extends StatelessWidget {
  const BoardPage({super.key, this.onExit, this.onPlayAgain, this.showPlayAgain = true, this.boardCenter});

  /// Replaces [exit] (the door, and the system back button).
  final void Function(BuildContext context, Rect? from)? onExit;

  /// Replaces opening a new game («العب تاني»).
  final VoidCallback? onPlayAgain;

  /// In an online room only its owner plays again.
  final bool showPlayAgain;

  /// Between the teams on the scoreboard, on the board only: an open question
  /// and its answer keep the star and «VS».
  final Widget? boardCenter;

  void _exit(BuildContext context, [Rect? from]) => onExit == null ? exit(context, from: from) : onExit!(context, from);

  /// The door: saves and goes back home, where «كمّل الجيم» picks it up.
  /// Pops `true`, so home can tell the game is saved.
  static Future<void> exit(BuildContext context, {Rect? from}) async {
    final loc = Loc.of(context);
    final cubit = context.read<GameCubit>();
    final ok = await Nav.alert(
      context,
      title: loc.game_exit_title,
      message: loc.game_exit_body,
      icon: Icon3d.exit,
      confirmLabel: loc.game_exit,
      cancelLabel: loc.game_keep_playing,
      flyFrom: from,
    );
    if (!ok || !context.mounted) return;
    await cubit.save();
    if (context.mounted) Navigator.of(context).pop(true);
  }

  /// X: ends the game now and shows the winner.
  static Future<void> end(BuildContext context, {Rect? from}) async {
    final loc = Loc.of(context);
    final cubit = context.read<GameCubit>();
    final ok = await Nav.alert(
      context,
      title: loc.game_end_title,
      message: loc.game_end_body,
      // The X that was tapped (it flies into the confirm).
      icon: Icon3d.close,
      confirmLabel: loc.game_end,
      cancelLabel: loc.cancel,
      destructive: true,
      flyFrom: from,
    );
    if (ok) cubit.endGame();
  }

  @override
  Widget build(BuildContext context) {
    return GameSounds(
      child: BlocListener<GameCubit, GameState>(
        // Figma `SYS · Board — Offline toast`: once when the server is lost.
        listenWhen: (previous, current) => !previous.offline && current.offline,
        listener: (context, _) => context.showMessage(Loc.of(context).board_offline, tone: ToastTone.error),
        child: _board(),
      ),
    );
  }

  Widget _board() {
    return BlocBuilder<GameCubit, GameState>(
      buildWhen: (a, b) =>
          a.isLoaded != b.isLoaded ||
          a.game.loading != b.game.loading ||
          a.game.failure != b.game.failure ||
          a.isFinished != b.isFinished ||
          (a.active == null) != (b.active == null) ||
          a.waitsFor(MoveKind.replay) != b.waitsFor(MoveKind.replay),
      builder: (context, state) {
        final finished = state.isLoaded && state.isFinished;
        return PopScope(
          canPop: !state.isLoaded || finished,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _exit(context);
          },
          child: Scaffold(
            backgroundColor: finished ? AppColors.resultBackground : AppColors.background,
            body: switch (state) {
              _ when state.game.failure != null => SafeArea(
                child: FailureView(
                  failure: state.game.failure!,
                  onRetry: context.read<GameCubit>().retry,
                  onHome: () => Navigator.of(context).pop(),
                ),
              ),
              _ when !state.isLoaded => const Center(child: AppLoader()),
              _ when finished => ResultConfetti(
                child: ResultView(
                  round: state.round!,
                  replaying: state.waitsFor(MoveKind.replay),
                  onHome: () => Nav.home.replaceAll<void>(context),
                  onPlayAgain: !showPlayAgain ? null : onPlayAgain ?? () => Nav.createGame.replace<void>(context),
                ),
              ),
              _ => SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppDimens.space16,
                    AppDimens.space16,
                    AppDimens.space16,
                    AppDimens.space8,
                  ),
                  child: Column(
                    children: [
                      GameTopBar(
                        onExit: (from) => _exit(context, from),
                        onEnd: (from) => end(context, from: from),
                        center: state.active == null ? boardCenter : null,
                      ),
                      SizedBox(height: AppDimens.space12),
                      Expanded(child: state.active == null ? const BoardGrid() : const QuestionView()),
                    ],
                  ),
                ),
              ),
            },
          ),
        );
      },
    );
  }
}
