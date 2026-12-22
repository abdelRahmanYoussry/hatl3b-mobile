import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../game/models/pending_move.dart';
import '../../game/widgets/player_seat.dart';
import '../bloc/room_cubit.dart';
import '../models/room.dart';

/// The six seats of a team.
class TeamSeats extends StatelessWidget {
  const TeamSeats({super.key, required this.room, required this.team, this.selectedId, this.onPlayer, this.onEmpty});

  final Room room;
  final TeamSide team;

  /// The player picked to swap.
  final String? selectedId;
  final ValueChanged<RoomMember>? onPlayer;

  /// Tapping a free seat; `null` when it does nothing.
  final VoidCallback? onEmpty;

  @override
  Widget build(BuildContext context) {
    final myId = context.select((RoomCubit c) => c.state.myUserId);
    final pending = context.select((RoomCubit c) => c.state.pending);
    final members = room.membersOf(team);
    return Row(
      children: [
        for (var i = 0; i < Room.teamSeats; i++)
          Expanded(
            // Shrinks on narrow phones instead of overflowing.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: i < members.length
                  ? PlayerSeat(
                      team: team,
                      name: members[i].firstName,
                      connected: members[i].connected,
                      owner: members[i].isOwner,
                      me: !room.isOwner && members[i].userId == myId,
                      selected: members[i].userId == selectedId,
                      waiting: pending == PendingMove(MoveKind.member, members[i].userId),
                      onTap: onPlayer == null ? null : () => onPlayer!(members[i]),
                    )
                  : PlayerSeat(
                      team: team,
                      // The first free one is where this player will sit.
                      waiting: i == members.length && pending == PendingMove(MoveKind.seat, team),
                      onTap: onEmpty,
                    ),
            ),
          ),
      ],
    );
  }
}

/// How the owner splits the players, in the lobby and while the game is
/// paused: a tap moves a player to the other team; when that team is full,
/// the next tap there swaps the two. Both can be undone from the toast.
mixin SeatMoves<T extends StatefulWidget> on State<T> {
  /// Waiting for a player of the other team to swap with.
  String? swapId;

  RoomCubit get _cubit => context.read<RoomCubit>();

  String teamLabel(Room room, TeamSide team) {
    final name = room.teamName(team);
    if (name.isNotEmpty) return name;
    final loc = Loc.of(context);
    return team == TeamSide.a ? loc.team_a_label : loc.team_b_label;
  }

  /// The player waiting to be swapped, while still in the room.
  RoomMember? swapping(Room room) => swapId == null ? null : room.member(swapId!);

  Future<void> tapPlayer(Room room, RoomMember member) async {
    final from = member.team;
    if (from == null) return;
    final waiting = swapping(room);
    if (waiting != null) {
      setState(() => swapId = null);
      if (waiting.userId == member.userId) return;
      if (waiting.team != from) return _swap(waiting, member);
    }
    if (room.isFull(from.other)) return setState(() => swapId = member.userId);
    await _move(room, member, from);
  }

  Future<void> _move(Room room, RoomMember member, TeamSide from) async {
    final loc = Loc.of(context);
    final cubit = _cubit;
    final text = loc.room_moved(member.firstName, teamLabel(room, from.other));
    if (!await cubit.moveMember(member.userId, from.other) || !mounted) return;
    context.showMessage(text, actionLabel: loc.room_undo_move, onAction: () => cubit.moveMember(member.userId, from));
  }

  Future<void> _swap(RoomMember first, RoomMember second) async {
    final loc = Loc.of(context);
    final cubit = _cubit;
    if (!await cubit.swap(first.userId, second.userId) || !mounted) return;
    context.showMessage(
      loc.room_swapped(first.firstName, second.firstName),
      actionLabel: loc.room_undo_swap,
      onAction: () => cubit.swap(first.userId, second.userId),
    );
  }

  /// A free seat: this phone's player sits there, unless they already are in
  /// that team.
  VoidCallback? sitIn(Room room, TeamSide team) => room.myTeam == team ? null : () => _cubit.pickTeam(team);
}
