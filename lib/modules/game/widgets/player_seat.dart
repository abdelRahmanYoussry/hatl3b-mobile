import 'package:flutter/material.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/dashed_border.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/loading/waiting.dart';
import '../../../core/widgets/name_text.dart';
import '../models/game_models.dart';

/// A player of an online team (Figma `Seat`): the first letter in the team's
/// colour, a green / grey dot (connected or not), a crown on the room's owner
/// and a dashed ring on this phone's player or on the one picked to swap.
///
/// With no [name] the seat is free: a dashed circle with «+».
class PlayerSeat extends StatelessWidget {
  const PlayerSeat({
    super.key,
    required this.team,
    this.name,
    this.connected = true,
    this.owner = false,
    this.me = false,
    this.selected = false,
    this.waiting = false,
    this.onTap,
  });

  final TeamSide team;
  final String? name;
  final bool connected;
  final bool owner;
  final bool me;
  final bool selected;

  /// A tap on it waits for the server.
  final bool waiting;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final color = team == TeamSide.a ? AppColors.teamA : AppColors.teamB;
    final name = this.name;
    final letter = styles.h3.copyWith(color: name == null ? color : AppColors.onTeamA);
    final circle = AppDimens.seatCircle;

    final avatar = SizedBox.square(
      dimension: AppDimens.seat,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (name == null)
            DashedBorder(
              color: color,
              radius: circle / 2,
              child: SizedBox.square(
                dimension: circle,
                child: Center(
                  child: Waiting(
                    active: waiting,
                    color: color,
                    child: Text('+', style: letter),
                  ),
                ),
              ),
            )
          else
            Container(
              width: circle,
              height: circle,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: connected ? color : color.withValues(alpha: .45),
                shape: BoxShape.circle,
              ),
              child: Waiting(
                active: waiting,
                color: AppColors.onTeamA,
                child: Text(name.isEmpty ? '' : String.fromCharCode(name.runes.first), style: letter),
              ),
            ),
          if (name != null && (me || selected))
            Positioned.fill(
              child: DashedBorder(
                color: selected ? AppColors.textBrand : color,
                width: AppDimens.cardBorder,
                radius: AppDimens.seat / 2,
                child: const SizedBox.expand(),
              ),
            ),
          if (name != null)
            PositionedDirectional(
              end: AppDimens.space4 / 2,
              bottom: AppDimens.space4 / 2,
              child: Container(
                width: AppDimens.seatDot,
                height: AppDimens.seatDot,
                decoration: BoxDecoration(
                  color: connected ? AppColors.success : AppColors.textMuted,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: AppDimens.cardBorder),
                ),
              ),
            ),
          if (name != null && owner)
            PositionedDirectional(start: 0, top: 0, child: Icon3D(Icon3d.crown, size: AppDimens.seatCrown)),
        ],
      ),
    );

    return Semantics(
      button: onTap != null,
      selected: selected,
      label: name == null
          ? loc.room_seat_empty
          : connected
          ? loc.room_seat_connected(name)
          : loc.room_seat_offline(name),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: AppDimens.seat,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              avatar,
              SizedBox(height: AppDimens.space4),
              NameText(
                name ?? loc.room_seat_empty,
                textAlign: TextAlign.center,
                style: styles.caption.copyWith(
                  color: name != null && connected ? AppColors.textPrimary : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
