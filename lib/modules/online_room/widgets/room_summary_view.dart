import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/utils/safe_utils.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/name_text.dart';
import '../../game/widgets/helper_presentation.dart';
import '../../game/models/pending_move.dart';
import '../bloc/room_cubit.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import 'room_code.dart';
import 'room_scaffold.dart';
import 'team_seats.dart';

/// A running game seen from outside it: the scores, the helpers left and who
/// is connected.
///
/// - The owner back after a pause (Figma `ON21`, «رجعت!»): sends the code,
///   fixes the teams, then «كمّل الجيم» or «كمّلها أوفلاين».
/// - Someone who joins late (Figma `ON37`, «ادخل الجيم»): picks a free seat.
class RoomSummaryView extends StatefulWidget {
  const RoomSummaryView({super.key, required this.onBack, required this.onOffline});

  final VoidCallback onBack;
  final VoidCallback onOffline;

  @override
  State<RoomSummaryView> createState() => _RoomSummaryViewState();
}

class _RoomSummaryViewState extends State<RoomSummaryView> with SeatMoves {
  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final state = context.watch<RoomCubit>().state;
    final room = state.currentRoom!;
    final game = state.game.data!;
    final owner = room.isOwner;
    final total = game.cells.length;
    final number = (game.cells.where((c) => c.isClosed).length + 1).clamp(1, total);
    final offline = room.teamsOffline;
    final waiting = swapping(room);
    // Here, but still without a seat: the owner should know who to wait for.
    final choosing = [
      if (owner && waiting == null)
        for (final m in room.unseated)
          if (m.connected) m,
    ];

    return RoomScaffold(
      title: owner ? loc.room_back_title : loc.room_late_title,
      onBack: widget.onBack,
      actions: owner
          ? [
              AppButton(
                label: loc.room_send_code,
                icon: Icon3d.share,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.small,
                onPressed: () => shareRoomInvite(context, room),
              ),
              RoomCodePill(room: room),
              AppButton(
                label: loc.room_back_resume,
                icon: Icon3d.continueGame,
                size: AppButtonSize.small,
                waiting: state.waitsFor(MoveKind.resume),
                onPressed: room.canResume ? context.read<RoomCubit>().resume : null,
              ),
            ]
          : [
              RoomCodePill(room: room),
              AppButton(
                label: room.paused ? loc.room_paused_title : loc.room_late_running,
                icon: room.paused ? Icon3d.pause : Icon3d.gameInProgress,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.small,
                keepFaceWhenDisabled: true,
                onPressed: null,
              ),
            ],
      bar: Row(
        children: [
          Expanded(
            child: RoomHintBar(
              paused: room.paused,
              text: !owner
                  ? loc.room_late_hint(number, total)
                  : waiting != null
                  ? loc.room_swap_with(waiting.firstName)
                  : choosing.isNotEmpty
                  ? loc.room_no_team_yet
                  : offline.isNotEmpty
                  ? loc.room_team_offline(teamLabel(room, offline.first))
                  : loc.room_back_summary(number, total, teamLabel(room, game.game.turn)),
              chips: [for (final m in choosing) PlayerChip(name: m.firstName, connected: true)],
            ),
          ),
          if (owner) ...[
            SizedBox(width: AppDimens.space12),
            AppButton(
              label: loc.room_offline_action,
              icon: Icon3d.phone,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              onPressed: widget.onOffline,
            ),
          ],
        ],
      ),
      teamA: _team(loc, room, game, TeamSide.a),
      teamB: _team(loc, room, game, TeamSide.b),
    );
  }

  Widget _team(Loc loc, Room room, RoomGame game, TeamSide side) {
    final styles = AppTextStyles.of(context);
    final members = room.membersOf(side);
    final away = [
      for (final m in members)
        if (!m.connected) m.firstName,
    ];
    final helpers = game.game.helpersLeft(side).map(HelperId.values.safeByName).whereType<HelperId>();
    final here = members.length - away.length;
    return RoomTeamCard(
      first: side == TeamSide.a,
      children: [
        Row(
          children: [
            Expanded(child: NameText(teamLabel(room, side), style: styles.h3)),
            Container(
              padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4 / 2),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radius12),
              ),
              child: Text(
                '${game.game.scoreOf(side)}',
                textDirection: TextDirection.ltr,
                style: styles.h3.copyWith(color: side == TeamSide.a ? AppColors.teamA : AppColors.teamB),
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimens.space8),
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  children: [
                    Text(loc.room_helpers_left, style: styles.caption.copyWith(color: AppColors.textMuted)),
                    for (final helper in helpers) ...[SizedBox(width: AppDimens.space4), _HelperChip(helper: helper)],
                  ],
                ),
              ),
            ),
            SizedBox(width: AppDimens.space8),
            Container(
              height: AppDimens.pill24,
              padding: EdgeInsets.symmetric(horizontal: AppDimens.space8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppDimens.radiusFull),
              ),
              child: Row(
                children: [
                  ConnectionDot(connected: here > 0),
                  SizedBox(width: AppDimens.space4),
                  Text(
                    loc.room_connected(here, members.length),
                    style: styles.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: AppDimens.space8),
        TeamSeats(
          room: room,
          team: side,
          selectedId: swapId,
          onPlayer: room.isOwner ? (m) => tapPlayer(room, m) : null,
          // Once in a team only the owner changes it.
          onEmpty: room.isOwner || room.myTeam != null ? null : sitIn(room, side),
        ),
        SizedBox(height: AppDimens.space4),
        Text(
          away.isEmpty ? '' : loc.room_closed_players(away.join('، ')),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: styles.caption.copyWith(color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _HelperChip extends StatelessWidget {
  const _HelperChip({required this.helper});

  final HelperId helper;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: helper.localizedName(Loc.of(context)),
      child: Container(
        width: AppDimens.lifelineChip,
        height: AppDimens.lifelineChip,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
        ),
        child: Icon3D(helper.icon3d, size: AppDimens.icon16),
      ),
    );
  }
}
