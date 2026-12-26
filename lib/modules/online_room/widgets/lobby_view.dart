import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/di/di.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/utils/safe_utils.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/name_text.dart';
import '../../create_game/widgets/new_game/teams_step.dart';
import '../../shop/bloc/shop_cubit.dart';
import '../../game/models/pending_move.dart';
import '../bloc/room_cubit.dart';
import '../models/room.dart';
import '../models/room_requests.dart';
import 'room_code.dart';
import 'room_scaffold.dart';
import 'team_seats.dart';

/// «غرفة الانتظار» (Figma `ON11`–`ON12b`): everyone picks a seat; the owner
/// names the teams, picks their helpers, splits the players and starts. The
/// others see the same page, with only the free seats working.
class LobbyView extends StatefulWidget {
  const LobbyView({super.key, required this.onBack});

  final VoidCallback onBack;

  /// The owner's typing is sent after this pause.
  static const Duration saveAfter = Duration(milliseconds: 600);

  @override
  State<LobbyView> createState() => _LobbyViewState();
}

class _LobbyViewState extends State<LobbyView> with SeatMoves {
  final _config = di<GameConfig>();

  // The owner's setup, as typed here (the server only takes whole ones: a
  // name, exactly three helpers).
  final _names = {for (final side in TeamSide.values) side: TextEditingController()};
  final _helpers = {for (final side in TeamSide.values) side: <HelperId>[]};
  Timer? _save;
  bool _seeded = false;
  bool _starting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final room = context.read<RoomCubit>().state.currentRoom;
    if (room == null || !room.isOwner) return;
    for (final side in TeamSide.values) {
      _names[side]!.text = teamLabel(room, side);
      final picked = room.helpersOf(side).map(HelperId.values.safeByName).whereType<HelperId>();
      _helpers[side]!.addAll(picked.isEmpty ? _config.availableHelpers.take(_config.helpersPerTeam) : picked);
    }
    if (TeamSide.values.any((s) => room.teamName(s).isEmpty || room.helpersOf(s).isEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _saveSetup();
      });
    }
  }

  @override
  void dispose() {
    _save?.cancel();
    for (final c in _names.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _helpersPicked => _helpers.values.every((h) => h.length == _config.helpersPerTeam);

  /// The team that took «اقعد على جنب» while the other one has one player:
  /// the game cannot start with it. The pick stays, as players come one by one.
  TeamSide? _benchStuck(Room room) =>
      TeamSide.values.where((s) => room.isBenchBlocked(s) && _helpers[s]!.contains(HelperId.benchPlayer)).firstOrNull;

  /// An empty name goes back to the team's usual one.
  String _name(TeamSide side) {
    final loc = Loc.of(context);
    final typed = _names[side]!.text.trim();
    return typed.isNotEmpty ? typed : (side == TeamSide.a ? loc.team_a_label : loc.team_b_label);
  }

  Future<bool> _saveSetup() {
    _save?.cancel();
    List<String>? helpers(TeamSide side) =>
        _helpers[side]!.length == _config.helpersPerTeam ? [for (final h in _helpers[side]!) h.name] : null;
    return context.read<RoomCubit>().updateSetup(
      UpdateRoomRequest(
        team1Name: _name(TeamSide.a),
        team2Name: _name(TeamSide.b),
        team1Helpers: helpers(TeamSide.a),
        team2Helpers: helpers(TeamSide.b),
      ),
    );
  }

  void _changed() {
    _save?.cancel();
    _save = Timer(LobbyView.saveAfter, _saveSetup);
    setState(() {});
  }

  void _toggleHelper(TeamSide side, HelperId helper) {
    final picked = _helpers[side]!;
    if (!picked.remove(helper) && picked.length < _config.helpersPerTeam) picked.add(helper);
    _changed();
  }

  void _tellBenchBlocked(TeamSide side) =>
      context.showMessage(Loc.of(context).room_bench_one_player(_name(side.other)), tone: ToastTone.warning);

  Future<void> _start() async {
    final cubit = context.read<RoomCubit>();
    setState(() => _starting = true);
    final started = await _saveSetup() && await cubit.start();
    if (!mounted) return;
    setState(() => _starting = false);
    if (started) return;
    final failure = cubit.state.action.failure;
    if (failure is! BackendFailure || failure.error != BackendError.insufficientBalance) return;
    // No games left: the packages, then the game starts.
    if (!di.isRegistered<ShopCubit>()) return;
    final bought = await Nav.outOfGames.dialog<bool>(context);
    if (bought == true && mounted) await _start();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final state = context.watch<RoomCubit>().state;
    final room = state.currentRoom!;
    final owner = room.isOwner;
    final teamsReady = TeamSide.values.every((s) => room.membersOf(s).isNotEmpty);

    return RoomScaffold(
      title: loc.room_lobby_title,
      onBack: widget.onBack,
      actions: [
        ShareCodeButton(room: room),
        RoomCodePill(room: room),
        if (owner)
          AppButton(
            label: loc.cg_start,
            icon: Icon3d.newGame,
            size: AppButtonSize.small,
            loading: _starting,
            onPressed: teamsReady && _helpersPicked && _benchStuck(room) == null ? _start : null,
          )
        else
          AppButton(
            label: loc.room_waiting_for(room.owner?.firstName ?? ''),
            icon: Icon3d.waitingPlayers,
            variant: AppButtonVariant.soft,
            size: AppButtonSize.small,
            keepFaceWhenDisabled: true,
            onPressed: null,
          ),
      ],
      bar: Row(
        children: [
          Expanded(child: owner ? _ownerBar(loc, room, teamsReady) : _playerBar(loc, state, room)),
          if (owner) ...[
            SizedBox(width: AppDimens.space12),
            AppButton(
              label: loc.room_shuffle,
              icon: Icon3d.shuffleTeams,
              variant: AppButtonVariant.soft,
              size: AppButtonSize.small,
              waiting: state.waitsFor(MoveKind.shuffle),
              onPressed: room.members.length > 1 ? context.read<RoomCubit>().shuffle : null,
            ),
          ],
        ],
      ),
      teamA: _team(loc, room, TeamSide.a),
      teamB: _team(loc, room, TeamSide.b),
    );
  }

  Widget _ownerBar(Loc loc, Room room, bool teamsReady) {
    final waiting = swapping(room);
    if (waiting != null) return RoomHintBar(text: loc.room_swap_with(waiting.firstName));
    if (_benchStuck(room) case final side? when teamsReady) {
      return RoomHintBar(text: loc.room_bench_needs_two(_name(side.other)));
    }
    if (room.unseated.isNotEmpty) {
      return RoomHintBar(
        text: loc.room_no_team_yet,
        chips: [for (final m in room.unseated) PlayerChip(name: m.firstName, connected: m.connected)],
      );
    }
    if (!teamsReady) return RoomHintBar(text: loc.room_need_players);
    if (!_helpersPicked) return RoomHintBar(text: loc.room_need_helpers(_config.helpersPerTeam));
    if (TeamSide.values.every(room.isFull)) return RoomHintBar(text: loc.room_full_hint);
    return RoomHintBar(text: loc.room_move_hint);
  }

  Widget _playerBar(Loc loc, RoomState state, Room room) {
    final team = room.myTeam;
    if (team == null) {
      return RoomHintBar(
        text: loc.room_pick_seat,
        chips: [if (state.me case final me?) PlayerChip(name: loc.room_you(me.firstName), connected: true)],
      );
    }
    return RoomHintBar(text: loc.room_switch_hint(teamLabel(room, team), teamLabel(room, team.other)));
  }

  Widget _team(Loc loc, Room room, TeamSide side) {
    final styles = AppTextStyles.of(context);
    final owner = room.isOwner;
    final picked = owner
        ? _helpers[side]!
        : room.helpersOf(side).map(HelperId.values.safeByName).whereType<HelperId>().toList();
    final full = picked.length >= _config.helpersPerTeam;
    final benchBlocked = room.isBenchBlocked(side);
    return RoomTeamCard(
      first: side == TeamSide.a,
      children: [
        Row(
          children: [
            Text(side == TeamSide.a ? loc.team_a_label : loc.team_b_label, style: styles.label),
            SizedBox(width: AppDimens.space12),
            Expanded(
              child: owner
                  ? AppTextField(
                      label: '',
                      icon: Icon3d.edit,
                      small: true,
                      controller: _names[side],
                      onChanged: (_) => _changed(),
                    )
                  : _TeamName(name: teamLabel(room, side)),
            ),
          ],
        ),
        SizedBox(height: AppDimens.space12),
        IgnorePointer(
          ignoring: !owner,
          child: Row(
            children: [
              for (final (i, helper) in _config.availableHelpers.indexed) ...[
                if (i > 0) SizedBox(width: AppDimens.space8),
                Expanded(
                  child: HelperPickTile(
                    helper: helper,
                    team: side,
                    selected: picked.contains(helper),
                    faded: benchBlocked && helper == HelperId.benchPlayer,
                    onTap: benchBlocked && helper == HelperId.benchPlayer && !picked.contains(helper)
                        ? () => _tellBenchBlocked(side)
                        : full && !picked.contains(helper)
                        ? null
                        : () => _toggleHelper(side, helper),
                  ),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: AppDimens.space12),
        TeamSeats(
          room: room,
          team: side,
          selectedId: swapId,
          onPlayer: owner ? (m) => tapPlayer(room, m) : null,
          onEmpty: sitIn(room, side),
        ),
      ],
    );
  }
}

/// The team's name on the players' phones: the owner's field, not working.
class _TeamName extends StatelessWidget {
  const _TeamName({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.buttonS,
      alignment: AlignmentDirectional.centerStart,
      padding: EdgeInsets.symmetric(horizontal: AppDimens.space16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius16),
        border: Border.all(color: AppColors.border, width: AppDimens.borderMedium),
      ),
      child: NameText(name, style: AppTextStyles.of(context).body),
    );
  }
}
