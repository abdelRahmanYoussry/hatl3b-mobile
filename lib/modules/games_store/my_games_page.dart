import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/utils/date_label.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/layout/app_page.dart';
import '../../core/widgets/loading/app_loader.dart';
import '../game/board_page.dart';
import '../game/models/game_status.dart';
import '../home/widgets/category_art.dart';
import '../online_room/models/room.dart';
import '../online_room/room_flow.dart';
import 'bloc/my_games_cubit.dart';
import 'models/game_summary.dart';

/// «ألعابي» (Figma S07, empty S07 · Empty): the player's games, newest
/// first. «كمّل» opens a game where it stopped (free); «العب تاني» starts a
/// new game (paid). `Nav.myGames` provides the cubit.
class MyGamesPage extends StatelessWidget {
  const MyGamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return AppPage(
      title: loc.my_games,
      body: BlocBuilder<MyGamesCubit, MyGamesState>(
        buildWhen: (a, b) => a.games != b.games || a.offline != b.offline,
        builder: (context, state) {
          final games = state.games;
          if (games.failure != null) {
            return FailureView(failure: games.failure!, onRetry: context.read<MyGamesCubit>().load);
          }
          if (games.loading) return const Center(child: AppLoader());
          if (games.data.isEmpty) return const _Empty();
          return ListView.separated(
            // Room for the cards' 3D edge.
            padding: EdgeInsets.only(bottom: AppDimens.edge3d),
            itemCount: games.data.length + (state.offline ? 1 : 0),
            separatorBuilder: (_, _) => SizedBox(height: AppDimens.space12),
            itemBuilder: (context, i) {
              if (state.offline && i == 0) {
                return Text(
                  loc.my_games_offline,
                  style: AppTextStyles.of(context).caption.copyWith(color: AppColors.textMuted),
                );
              }
              return MyGameRow(game: games.data[state.offline ? i - 1 : i]);
            },
          );
        },
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    // Shrinks on short phones so «لعبة جديدة» always shows whole.
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3D(Icon3d.emptyGames, size: AppDimens.stateIcon),
            SizedBox(height: AppDimens.space16),
            Text(loc.my_games_empty_title, style: styles.h2, textAlign: TextAlign.center),
            SizedBox(height: AppDimens.space4),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: AppDimens.stateTextWidth),
              child: Text(
                loc.my_games_empty_body,
                style: styles.body.copyWith(color: AppColors.textSecondary),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: AppDimens.space16),
            AppButton(
              label: loc.new_game,
              icon: Icon3d.newGame,
              onPressed: () => RoomFlow.newGame(context, replace: true),
            ),
            // The button's 3D edge.
            SizedBox(height: AppDimens.edge3d),
          ],
        ),
      ),
    );
  }
}

/// One game (Figma `Game Row`): name and «شغالة» / «خلصت», the date with the
/// question reached or the winner, the 6 categories, and the action.
class MyGameRow extends StatelessWidget {
  const MyGameRow({super.key, required this.game});

  final MyGame game;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final summary = game.summary;
    final opening = context.select((MyGamesCubit c) => c.state.openingId == game.id && c.state.open.loading);
    final busy = context.select((MyGamesCubit c) => c.state.open.loading);
    final end = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, image) in summary.categoryImages.indexed) ...[
          if (i > 0) SizedBox(width: AppDimens.space4),
          Container(
            width: AppDimens.gameThumb,
            height: AppDimens.gameThumb,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.brandSoft,
              borderRadius: BorderRadius.circular(AppDimens.radius8),
            ),
            child: CategoryArt(imageUrl: image, index: i, size: AppDimens.icon32),
          ),
        ],
        SizedBox(width: AppDimens.space16),
        if (game.room case final room?) ...[
          ValueListenableBuilder(
            valueListenable: RoomFlow.opening,
            builder: (context, roomId, _) => AppButton(
              label: loc.my_games_continue_online,
              size: AppButtonSize.small,
              waiting: roomId == room.id,
              onPressed: busy ? null : () => _continueOnline(context, room),
            ),
          ),
          SizedBox(width: AppDimens.space8),
          AppButton(
            label: loc.room_offline_action,
            variant: AppButtonVariant.soft,
            size: AppButtonSize.small,
            loading: opening,
            onPressed: busy ? null : () => _continueOffline(context),
          ),
        ] else
          AppButton(
            label: game.isFinished ? loc.play_again : loc.my_games_continue,
            variant: game.isFinished ? AppButtonVariant.soft : AppButtonVariant.primary,
            size: AppButtonSize.small,
            loading: opening,
            onPressed: busy ? null : () => game.isFinished ? _playAgain(context) : _continue(context),
          ),
      ],
    );
    return Container(
      padding: EdgeInsets.all(AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius20),
        border: Border.all(color: AppColors.borderBrandSoft),
        boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(summary.name, style: styles.h3, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    SizedBox(width: AppDimens.space8),
                    _StatusTag(finished: game.isFinished, room: game.room != null),
                  ],
                ),
                SizedBox(height: AppDimens.space4),
                Text(
                  infoLine(loc, summary, room: game.room),
                  style: styles.caption.copyWith(color: AppColors.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          SizedBox(width: AppDimens.space16),
          if (game.room == null)
            end
          else
            // Two buttons: shrinks on narrow phones instead of overflowing.
            Flexible(
              flex: 3,
              child: FittedBox(fit: BoxFit.scaleDown, child: end),
            ),
        ],
      ),
    );
  }

  /// «30 نوفمبر · سؤال 14 من 36 · 800 / 400», or the winner / «تعادل».
  /// An online one shows its room's code instead of the scores.
  static String infoLine(Loc loc, GameSummary s, {Room? room}) {
    final date = s.updatedAt ?? s.createdAt;
    final scores = room == null ? '${s.team1Score} / ${s.team2Score}' : '';
    final String middle;
    if (s.status == GameStatus.finished) {
      middle = s.team1Score == s.team2Score
          ? loc.my_games_draw
          : loc.my_games_winner(s.team1Score > s.team2Score ? s.team1Name : s.team2Name);
    } else {
      middle = s.cellCount > 0 ? loc.my_games_question((s.playedCount + 1).clamp(1, s.cellCount), s.cellCount) : '';
    }
    return [
      if (date != null) dateLabel(loc, date),
      if (room != null && room.code.isNotEmpty) loc.my_games_room(room.displayCode),
      if (middle.isNotEmpty) middle,
      if (scores.isNotEmpty) scores,
    ].join(' · ');
  }

  /// Back to the room, where the owner takes the game off its pause.
  Future<void> _continueOnline(BuildContext context, Room room) async {
    await RoomFlow.comeBack(context, room.id);
    if (context.mounted) await context.read<MyGamesCubit>().load();
  }

  Future<void> _continueOffline(BuildContext context) async {
    final cubit = context.read<MyGamesCubit>();
    if (!await RoomFlow.confirmOffline(context) || !context.mounted) return;
    final ok = await cubit.continueOffline(game);
    if (!context.mounted) return;
    if (!ok) {
      final failure = cubit.state.open.failure;
      if (failure != null) context.showFailure(failure);
      return;
    }
    await Nav.board.push<void>(context, args: BoardPageParams(gameId: game.id));
    if (context.mounted) await cubit.load();
  }

  Future<void> _continue(BuildContext context) async {
    final cubit = context.read<MyGamesCubit>();
    final opened = await cubit.openGame(game.id);
    if (!context.mounted) return;
    if (opened == null) {
      final failure = cubit.state.open.failure;
      if (failure != null) context.showFailure(failure);
      return;
    }
    await Nav.board.push<void>(context, args: BoardPageParams(gameId: opened.id));
    if (context.mounted) await cubit.load();
  }

  /// A new game (paid), like «العب تاني» at the end of a game.
  Future<void> _playAgain(BuildContext context) async {
    await Nav.createGame.push<void>(context);
    if (context.mounted) await context.read<MyGamesCubit>().load();
  }
}

class _StatusTag extends StatelessWidget {
  const _StatusTag({required this.finished, this.room = false});

  final bool finished;

  /// Online, waiting for its owner.
  final bool room;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return Container(
      height: AppDimens.pill24,
      padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: room
            ? AppColors.orange100
            : finished
            ? AppColors.brandSoft
            : AppColors.highlight,
        borderRadius: BorderRadius.circular(AppDimens.radiusFull),
      ),
      child: Text(
        room
            ? loc.game_status_online_paused
            : finished
            ? loc.game_status_finished
            : loc.game_status_active,
        // White on the purple of «شغالة» (dark text did not show on it).
        style: AppTextStyles.of(context).caption.copyWith(
          color: room ? AppColors.orange700 : (finished ? AppColors.textBrand : AppColors.textOnBrand),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
