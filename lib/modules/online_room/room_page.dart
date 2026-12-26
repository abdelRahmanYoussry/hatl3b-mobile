import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/game_config.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/navigation/nav_obs.dart';
import '../../core/remote/backend_error.dart';
import '../../core/remote/failure.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/errors/failure_view.dart';
import '../../core/widgets/feedback/app_banner.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/loading/app_loader.dart';
import '../../core/widgets/loading/waiting.dart';
import '../game/bloc/game_cubit.dart';
import '../game/board_page.dart';
import '../game/models/pending_move.dart';
import '../game/widgets/helper_reveal.dart';
import 'bloc/room_cubit.dart';
import 'bloc/room_game_cubit.dart';
import 'models/room.dart';
import 'room_flow.dart';
import 'widgets/lobby_view.dart';
import 'widgets/room_code.dart';
import 'widgets/room_exit_dialog.dart';
import 'widgets/room_summary_view.dart';

/// Route arguments for [Nav.room]: a [cubit] already in its room. The page
/// owns it from then on.
class RoomPageParams {
  const RoomPageParams({required this.cubit, this.joined = false});

  final RoomCubit cubit;

  /// Came in with the code: a player back in a running game is told so.
  final bool joined;
}

/// What the room shows this player now.
enum RoomView {
  lobby,

  /// The owner after a pause: «رجعت!».
  ownerBack,

  /// A newcomer to a running game picks a seat.
  late,

  /// The game, and its result.
  game,

  /// The game under «الجيم واقف», while the owner is away.
  paused,

  /// Over: the owner closed the lobby, took the game offline, or this player
  /// is not in the room anymore.
  closed,
  movedOffline,
  gone;

  static RoomView of(RoomState s) {
    final room = s.currentRoom;
    if (room == null || s.removed) return gone;
    if (room.continuedOffline) return movedOffline;
    if (room.isClosed) return closed;
    if (room.status == RoomStatus.waiting) return lobby;
    if (room.status == RoomStatus.finished) return game;
    if (room.paused && room.isOwner) return ownerBack;
    if (room.myTeam == null) return late;
    return room.paused ? paused : game;
  }

  bool get isOver => this == closed || this == movedOffline || this == gone;
}

/// An online room, from its lobby to the end of its game and «العب تاني»
/// (Figma `UI · Online`). Follows the [RoomCubit]: every phone moves to the
/// right view by itself, with the popups that go with it.
class RoomPage extends StatefulWidget {
  const RoomPage({super.key, this.joined = false});

  final bool joined;

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  late final RoomCubit _cubit = context.read<RoomCubit>();
  late final RoomGameCubit _game;
  late RoomState _last = _cubit.state;
  late final AppLifecycleListener _lifecycle;
  ModalRoute<dynamic>? _route;

  /// On the way out: nothing else may open.
  bool _leaving = false;

  /// «يلا بينا!» is open.
  bool _startNote = false;

  /// The live channel was lost after it worked.
  bool _dropped = false;

  @override
  void initState() {
    super.initState();
    _game = RoomGameCubit(room: _cubit, config: di<GameConfig>());
    // Back from the background: the server may have missed some beats.
    _lifecycle = AppLifecycleListener(onResume: () => _cubit.sendHeartbeat());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final view = RoomView.of(_last);
      if (widget.joined && view == RoomView.game && !_last.amOwner && !_last.isFinished) {
        context.showMessage(Loc.of(context).room_back_in_game, tone: ToastTone.success);
      }
      _entered(view);
      _showCall(null, _last);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _game.close();
    super.dispose();
  }

  // ------------------------------------------------------- following the room

  void _changed(BuildContext context, RoomState state) {
    final before = _last;
    _last = state;
    if (_leaving || state.left) return;

    final failure = state.action.failure;
    if (failure != null && failure != before.action.failure && !_isNoBalance(failure)) context.showFailure(failure);

    final was = RoomView.of(before);
    final now = RoomView.of(state);
    if (was != now) {
      // Popups of the view before (a helper, a confirm) go with it.
      if (_route case final route?) Navigator.of(context).popUntil((r) => r == route);
      _entered(now, from: was);
    } else if (now == RoomView.paused && _ownerHere(before) != _ownerHere(state)) {
      // «الجيم واقف» closes, and opens again with what is true now.
      if (_route case final route?) Navigator.of(context).popUntil((r) => r == route);
    }
    if (now != RoomView.game) return;
    // The owner opened a question: nothing may stay over it.
    if (_startNote && state.active != null) {
      _startNote = false;
      if (_route case final route?) Navigator.of(context).popUntil((r) => r == route);
    }
    _showHelper(before, state);
    _showCall(before, state);
    _tellOwnerWhoLeft(before, state);
    if (before.online && !state.online) _dropped = true;
    if (_dropped && state.online) {
      _dropped = false;
      if (!state.amOwner) context.showMessage(Loc.of(context).room_back_in_game, tone: ToastTone.success);
    }
  }

  /// The lobby opens the packages for this one.
  static bool _isNoBalance(Failure failure) =>
      failure is BackendFailure && failure.error == BackendError.insufficientBalance;

  /// Paused with the owner in the room: back, but «كمّل الجيم» not pressed yet.
  static bool _ownerHere(RoomState state) => state.currentRoom?.owner?.connected ?? false;

  /// The popup that goes with [view].
  Future<void> _entered(RoomView view, {RoomView? from}) async {
    final loc = Loc.of(context);
    final owner = _last.currentRoom?.owner?.firstName ?? '';
    switch (view) {
      case RoomView.game when from == RoomView.lobby && _last.active == null:
        _startNote = true;
        await Nav.alert(
          context,
          title: loc.room_start_title,
          message: loc.room_start_body,
          icon: Icon3d.phoneOrange,
          confirmLabel: loc.room_start_action,
          cancelLabel: '',
        );
        _startNote = false;
      case RoomView.paused:
        // The back button does not close it: only the owner coming back, or
        // leaving the game.
        while (mounted && !_leaving && RoomView.of(_last) == RoomView.paused) {
          final leave = await Nav.alert(
            context,
            title: loc.room_paused_title,
            message: _ownerHere(_last)
                ? loc.room_paused_back_body(owner)
                : _last.currentRoom?.pausedReason == PauseReason.left
                ? loc.room_paused_left_body(owner)
                : loc.room_paused_body(owner),
            icon: Icon3d.ownerAway,
            confirmLabel: loc.room_paused_leave,
            cancelLabel: '',
            soft: true,
            barrierDismissible: false,
          );
          if (leave) return _leave();
        }
      case RoomView.closed:
        if (!_last.amOwner) await _over(loc.room_closed_title, loc.room_closed_body(owner), Icon3d.exit);
      case RoomView.movedOffline:
        await _over(loc.room_moved_offline_title, loc.room_moved_offline_body(owner), Icon3d.phone);
      case RoomView.gone:
        await _over(loc.room_gone_title, loc.room_gone_body, Icon3d.exit);
      default:
        break;
    }
  }

  Future<void> _over(String title, String body, Icon3d icon) async {
    _leaving = true;
    await Nav.alert(
      context,
      title: title,
      message: body,
      icon: icon,
      confirmLabel: Loc.of(context).home,
      cancelLabel: '',
      barrierDismissible: false,
    );
    if (mounted) unawaited(Nav.home.replaceAll<void>(context));
  }

  /// The card of a helper the owner used drops on the players' phones too,
  /// once; the owner saw it when using it, and «كلّم صاحبك» has its own card.
  void _showHelper(RoomState before, RoomState state) {
    if (state.amOwner) return;
    final question = state.active;
    final used = state.helperUsedSince(before);
    // The question ended, or its answer is out: the card has nothing to say.
    final over = before.active != null && (question?.slot != before.active!.slot || question!.isRevealed);
    if (used != null || over) _closeHelperCards();
    if (used == null || used.helper == HelperId.callFriend) return;
    final info = state.game.data!.game;
    unawaited(
      Nav.helperReveal.dialog<void>(
        context,
        args: HelperRevealParams(
          side: used.team,
          teamName: used.team == TeamSide.a ? info.team1Name : info.team2Name,
          helper: used.helper,
        ),
        ownMotion: true,
      ),
    );
  }

  void _closeHelperCards() {
    for (final route in [...di<NavObs>().routeStack]) {
      if (route.settings.name == Nav.helperReveal.name) route.navigator?.removeRoute(route);
    }
  }

  /// «كلّم صاحبك» shows on every phone from the moment the owner opens it;
  /// the owner has the card already.
  Future<void> _showCall(RoomState? before, RoomState state) async {
    bool shows(RoomState? s) =>
        s != null &&
        RoomView.of(s) == RoomView.game &&
        (s.callFriendSeconds > 0 || (s.active?.callFriendWaiting ?? false));
    if (!shows(state) || shows(before)) return;
    if (di<NavObs>().isLast(Nav.callFriend)) return;
    await Nav.callFriend.dialog<void>(context, args: _game, barrierDismissible: false, ownMotion: true);
    if (mounted && state.amOwner) _game.endCallFriend();
  }

  /// «نور فصل، والجيم مكمّل».
  void _tellOwnerWhoLeft(RoomState before, RoomState state) {
    if (!state.amOwner || state.isFinished || RoomView.of(before) != RoomView.game) return;
    for (final m in before.currentRoom?.members ?? const <RoomMember>[]) {
      if (m.isOwner || !m.connected) continue;
      if (state.currentRoom?.member(m.userId)?.connected ?? false) continue;
      context.showMessage(Loc.of(context).room_player_away(m.firstName));
    }
  }

  // ------------------------------------------------------------ the way out

  /// Leaves and goes home, also without internet (the server notices by
  /// itself that this phone is gone).
  Future<void> _leave() async {
    if (_leaving) return;
    _leaving = true;
    await _cubit.leave();
    if (mounted) unawaited(Nav.home.replaceAll<void>(context));
  }

  Future<void> _confirmLeave({required String title, required String body, String? action, Rect? from}) async {
    final ok = await Nav.alert(
      context,
      title: title,
      message: body,
      icon: Icon3d.exit,
      confirmLabel: action ?? Loc.of(context).game_exit,
      destructive: true,
      flyFrom: from,
    );
    if (ok && mounted) await _leave();
  }

  void _exitLobby() {
    final loc = Loc.of(context);
    _last.amOwner
        ? _confirmLeave(title: loc.room_close_title, body: loc.room_close_body, action: loc.room_close)
        : _confirmLeave(title: loc.room_leave_title, body: loc.room_leave_body);
  }

  Future<void> _exitGame(BuildContext context, Rect? from) async {
    final loc = Loc.of(context);
    if (!_last.amOwner) {
      return _confirmLeave(title: loc.game_exit_title, body: loc.room_exit_player_body, from: from);
    }
    final choice = await Nav.roomExit.dialog<Object>(context);
    if (!mounted) return;
    if (choice == RoomExit.leave) await _leave();
    if (choice == RoomExit.offline) await _continueOffline();
  }

  /// The game goes on as a normal one on this phone.
  Future<void> _continueOffline() async {
    final gameId = await _cubit.continueOffline();
    if (gameId == null || !mounted) return;
    _leaving = true;
    await Nav.board.replace<void>(context, args: BoardPageParams(gameId: gameId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RoomCubit, RoomState>(
      listener: _changed,
      builder: (context, state) {
        final view = RoomView.of(state);
        if (state.currentRoom == null) return const Scaffold(backgroundColor: AppColors.background);
        final withGame = view == RoomView.ownerBack || view == RoomView.late;
        if (withGame && state.game.data == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            body: state.game.failure == null
                ? const Center(child: AppLoader())
                : FailureView(failure: state.game.failure!, onRetry: _cubit.refresh, onHome: _leave),
          );
        }
        final page = switch (view) {
          RoomView.ownerBack || RoomView.late => RoomSummaryView(
            onBack: _leave,
            onOffline: () async {
              if (await RoomFlow.confirmOffline(context) && mounted) await _continueOffline();
            },
          ),
          RoomView.game || RoomView.paused => _board(state),
          // What was on screen stays under the last popup.
          _ when state.game.data != null => _board(state),
          _ => LobbyView(onBack: _exitLobby),
        };
        return _ConnectionLost(
          lost: state.connectionLost,
          slow: state.slow,
          child: _Busy(pending: state.pending, child: page),
        );
      },
    );
  }

  Widget _board(RoomState state) => BlocProvider<GameCubit>.value(
    value: _game,
    child: BoardPage(
      onExit: _exitGame,
      showPlayAgain: state.amOwner,
      onPlayAgain: _cubit.replay,
      boardCenter: RoomCodeBox(room: state.currentRoom!),
    ),
  );
}

/// Leaving, going offline and ending the game start from a popup that is
/// closed by then: the whole page waits, with the loader when it is slow.
class _Busy extends StatelessWidget {
  const _Busy({required this.pending, required this.child});

  final PendingMove? pending;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final busy = switch (pending?.kind) {
      MoveKind.leave || MoveKind.offline || MoveKind.finish => true,
      _ => false,
    };
    return Stack(
      children: [
        AbsorbPointer(absorbing: busy, child: child),
        SlowBuilder(
          active: busy,
          builder: (context, slow) => slow
              ? Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.background.withValues(alpha: AppDimens.busyScrimOpacity),
                    child: const Center(child: AppLoader()),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// «النت فصل عندك» over the page, as long as this phone cannot reach the
/// server, and «النت ضعيف عندك» while it catches up slowly.
class _ConnectionLost extends StatelessWidget {
  const _ConnectionLost({required this.lost, required this.slow, required this.child});

  final bool lost;
  final bool slow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (lost || slow)
          PositionedDirectional(
            top: AppDimens.space8,
            start: AppDimens.space16,
            end: AppDimens.space16,
            child: SafeArea(
              child: Center(
                child: AppBanner(
                  text: lost ? Loc.of(context).room_connection_lost : Loc.of(context).room_connection_slow,
                  icon: Icon3d.noInternet,
                  tone: lost ? BannerTone.alert : BannerTone.soft,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
