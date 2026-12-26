import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/config/wait_rules.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/utils/periodic_timer.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/catalog_section.dart';
import '../../content/repo/catalog_repo.dart';
import '../../game/models/pending_move.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import '../models/room_requests.dart';
import '../models/room_signal.dart';
import '../repo/room_repo.dart';
import 'room_state.dart';

export '../../../core/utils/periodic_timer.dart';
export 'room_state.dart';

/// Runs one online room for the signed-in player, from the lobby to the end
/// of its game and "play again". Only the owner makes moves; every other
/// phone follows. This cubit keeps the state fresh:
///
/// - listens to the room's live channel and refetches on every signal
///   (broadcasts carry no data, and some may be missed around a reconnect);
/// - sends the heartbeat ("I'm here") every [heartbeatEvery], or as often as
///   the room says (`Room.heartbeatSeconds`): the game pauses when the
///   owner's stops, until they come back and [resume] it;
/// - notices when this phone cannot reach the server
///   ([RoomState.connectionLost]) or reaches it slowly ([RoomState.slow]), and
///   keeps trying until it caught up: no request may hang forever;
/// - counts the question timer and the friend call on from the server's
///   numbers every [tickEvery].
///
/// Screens call [create], [join] or [comeBack] once, then the moves.
class RoomCubit extends Cubit<RoomState> {
  RoomCubit({
    required this.roomRepo,
    required this.currentUserId,
    this.catalogRepo,
    this.heartbeatEvery = const Duration(seconds: 10),
    this.tickEvery = const Duration(seconds: 1),
    PeriodicTimerFactory? periodic,
    DateTime Function()? now,
  }) : _periodic = periodic ?? Timer.periodic,
       _now = now ?? DateTime.now,
       super(const RoomState());

  final RoomRepo roomRepo;

  /// For the pictures of the room's categories in the lobby.
  final CatalogRepo? catalogRepo;

  /// Until the room tells its own.
  final Duration heartbeatEvery;
  final Duration tickEvery;
  Duration? _heartbeatRunsEvery;

  /// The signed-in player's id.
  final String? Function() currentUserId;
  final PeriodicTimerFactory _periodic;
  final DateTime Function() _now;

  StreamSubscription<RoomSignal>? _signals;
  String? _watchedCode;
  Timer? _heartbeat;
  Timer? _ticker;
  bool _refreshing = false;
  bool _refreshAgain = false;

  /// The next [refresh] after one that failed.
  Timer? _retry;

  /// The last [refresh] failed: what the screens show may be old.
  bool _behind = false;

  /// The live channel dropped and is not back yet.
  bool _channelDown = false;
  int _beats = 0;

  /// A player's phone refetches the game every that many heartbeats, whatever
  /// the live channel says: it may be dead for a while before it notices.
  static const int _syncEveryBeats = 2;

  // ---------------------------------------------------------------- entering

  /// Creates a room and enters it as its owner.
  Future<bool> create(CreateRoomRequest request) => _enterWith(_inTime(roomRepo.createRoom(request)));

  /// Joins a room by its code and enters it.
  Future<bool> join(String code) => _enterWith(_inTime(roomRepo.joinRoom(code)));

  /// Comes back to a room this player is in (from [RoomRepo.getMyRooms]). A
  /// game paused while the owner was away waits for [resume].
  Future<bool> comeBack(String roomId) => _enterWith(_inTime(roomRepo.heartbeat(roomId)));

  Future<bool> _enterWith(Future<Either<Failure, Room>> call) async {
    emit(state.copyWith(action: state.action.asLoading()));
    final result = await call;
    if (isClosed) return false;
    final room = result.fold((failure) {
      emit(state.copyWith(action: state.action.asFailed(failure)));
      return null;
    }, (room) => room);
    if (room == null) return false;

    _stop();
    emit(
      RoomState(
        myUserId: currentUserId(),
        room: GenericDataState<Room>(data: room),
        action: state.action.asSuccess(),
      ),
    );
    _watch(room.code);
    _startHeartbeat();
    _ticker = _periodic(tickEvery, (_) => tick());
    unawaited(_loadCategoryImages(room.categoryIds));
    // Too slow: the page opens with its own loader and catches up.
    await refresh().timeout(WaitRules.giveUpAfter, onTimeout: () {});
    return true;
  }

  /// The pictures are extra: without them the lobby shows its own icons.
  Future<void> _loadCategoryImages(List<String> ids) async {
    final sections = (await catalogRepo?.getSections())?.getOrElse(() => const <CatalogSection>[]) ?? const [];
    if (isClosed || sections.isEmpty) return;
    final images = {
      for (final s in sections)
        for (final c in s.categories) c.id: c.imageUrl,
    };
    emit(state.copyWith(categoryImages: {for (final id in ids) id: images[id] ?? ''}));
  }

  /// Listens to the room's channel. Its code (so its channel) may change when
  /// a long paused game comes back or on "play again".
  void _watch(String code) {
    if (code.isEmpty || code == _watchedCode) return;
    _signals?.cancel();
    _watchedCode = code;
    _signals = roomRepo.watch(code).listen(_onSignal);
  }

  void _startHeartbeat() {
    final seconds = state.currentRoom?.heartbeatSeconds ?? 0;
    final every = seconds > 0 ? Duration(seconds: seconds) : heartbeatEvery;
    _heartbeat?.cancel();
    _heartbeatRunsEvery = every;
    _heartbeat = _periodic(every, (_) => sendHeartbeat());
  }

  /// The server changed `online_heartbeat_seconds`.
  void _followHeartbeat(Room room) {
    final every = room.heartbeatSeconds > 0 ? Duration(seconds: room.heartbeatSeconds) : heartbeatEvery;
    if (_heartbeat != null && every != _heartbeatRunsEvery) _startHeartbeat();
  }

  void _stop() {
    _signals?.cancel();
    _heartbeat?.cancel();
    _ticker?.cancel();
    _retry?.cancel();
    _signals = null;
    _watchedCode = null;
    _heartbeat = null;
    _heartbeatRunsEvery = null;
    _ticker = null;
    _retry = null;
    _behind = false;
    _channelDown = false;
    _beats = 0;
  }

  void _onSignal(RoomSignal signal) {
    if (isClosed) return;
    switch (signal) {
      case RoomOffline():
        _channelDown = true;
        emit(state.copyWith(online: false));
        // Only the channel, or the internet? A heartbeat tells.
        sendHeartbeat();
      case RoomOnline():
        _channelDown = false;
        emit(state.copyWith(online: true));
        refresh();
      case RoomChanged():
        refresh();
    }
  }

  // ------------------------------------------------------------- refreshing

  /// Fetches the room (lobby) or its game (playing, finished). Calls that
  /// arrive while a fetch runs are folded into one more fetch. One that fails
  /// or hangs is tried again until it works: a player has no button for it.
  Future<void> refresh() async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    _retry?.cancel();
    final slow = Timer(WaitRules.showSlowAfter, () {
      if (!_gone) emit(state.copyWith(slow: true));
    });
    var done = false;
    try {
      do {
        _refreshAgain = false;
        done = await _fetch();
      } while (_refreshAgain && !isClosed);
    } finally {
      _refreshing = false;
      slow.cancel();
    }
    if (isClosed) return;
    _behind = !done;
    emit(state.copyWith(slow: false, connectionLost: done ? false : null));
    if (!done) _retrySoon();
  }

  void _retrySoon() {
    if (_gone) return;
    _retry?.cancel();
    _retry = Timer(WaitRules.retryAfter, refresh);
  }

  /// Nothing to fetch for anymore.
  bool get _gone => isClosed || state.left || state.removed;

  /// `false` when it should be tried again.
  Future<bool> _fetch() async {
    final room = state.currentRoom;
    if (room == null || _gone) return true;

    // A running game comes with its room. No game there anymore: the room is
    // back in the lobby, or this player is out; the room tells which.
    if (room.status == RoomStatus.playing) {
      final game = await _fetchGame(room.id);
      if (game != _Fetched.missing) return game == _Fetched.done;
    }

    final result = await _inTime(roomRepo.getRoom(room.id), WaitRules.fetchGiveUpAfter);
    if (_gone) return true;
    final failure = result.fold<Failure?>((f) => f, (_) => null);
    if (failure != null) {
      if (_isNotFound(failure)) {
        _onRemoved();
        return true;
      }
      emit(state.copyWith(room: state.room.asFailed(failure)));
      return _failed(failure) == _Fetched.done;
    }
    final fresh = result.getOrElse(() => room);
    _applyRoom(fresh);
    if (fresh.status == RoomStatus.waiting || fresh.gameId == null) return true;
    return await _fetchGame(room.id) != _Fetched.failed;
  }

  /// [_Fetched.missing] when the server has no game for this player in the
  /// room.
  Future<_Fetched> _fetchGame(String roomId) async {
    final result = await _inTime(roomRepo.getRoomGame(roomId), WaitRules.fetchGiveUpAfter);
    if (_gone) return _Fetched.done;
    return result.fold(
      (failure) {
        if (_isNotFound(failure)) return _Fetched.missing;
        emit(state.copyWith(game: state.game.asFailed(failure)));
        return _failed(failure);
      },
      (game) {
        _applyGame(game);
        return _Fetched.done;
      },
    );
  }

  /// Signed out: trying again changes nothing, and the app says so itself.
  _Fetched _failed(Failure failure) {
    if (failure is NetworkFailure) _lost();
    return failure is UnauthorizedFailure ? _Fetched.done : _Fetched.failed;
  }

  static bool _isNotFound(Failure failure) => failure is BackendFailure && failure.error == BackendError.roomNotFound;

  void _onRemoved() {
    _stop();
    emit(state.copyWith(removed: true, online: false));
  }

  void _applyRoom(Room room) {
    emit(
      state.copyWith(
        room: state.room.asSuccess(room),
        // "Play again": the last game is over for good.
        game: room.status == RoomStatus.waiting ? const GenericDataState<RoomGame>() : null,
      ),
    );
    _watch(room.code);
    _followHeartbeat(room);
  }

  void _applyGame(RoomGame game) {
    // The game and its timers in one state: between the two, a friend call that
    // just started would look finished, and its card would close.
    final next = state.copyWith(room: state.room.asSuccess(game.room), game: state.game.asSuccess(game));
    emit(_withTimers(next, _timersStopped(next) ? Duration.zero : _now().difference(game.receivedAt)));
    _watch(game.room.code);
    _followHeartbeat(game.room);
    if (game.mediaPending) _retrySoon();
  }

  // ------------------------------------------------------------ live timers

  /// "I'm here". Also notices what a missed signal would have told. Screens
  /// call it as well when the app comes back to the front.
  Future<void> sendHeartbeat() async {
    final room = state.currentRoom;
    if (room == null || _gone) return;
    final result = await _inTime(roomRepo.heartbeat(room.id), WaitRules.fetchGiveUpAfter);
    if (_gone) return;
    result.fold(
      (failure) {
        if (_isNotFound(failure)) _onRemoved();
        if (failure is NetworkFailure) _lost();
      },
      (fresh) {
        final known = state.currentRoom;
        final wasLost = state.connectionLost;
        final sync = ++_beats % _syncEveryBeats == 0 && state.isPlaying && !state.amOwner;
        final changed =
            wasLost ||
            _behind ||
            _channelDown ||
            sync ||
            fresh.status != known?.status ||
            fresh.paused != known?.paused ||
            fresh.gameId != known?.gameId ||
            (fresh.gameId != null && state.game.data == null);
        // Still behind: the screen is old until a fetch works.
        if (wasLost && !_behind) emit(state.copyWith(connectionLost: false));
        _applyRoom(fresh);
        // Back: whatever the owner did meanwhile.
        if (changed && fresh.gameId != null) refresh();
      },
    );
  }

  /// This phone cannot reach the server. The timers wait where they are.
  void _lost() {
    if (state.connectionLost || _gone) return;
    emit(state.copyWith(connectionLost: true));
    _retrySoon();
  }

  /// The question timer stands still while the owner is away and after the
  /// reveal.
  static bool _timersStopped(RoomState s) =>
      s.isPaused || s.connectionLost || !s.isPlaying || (s.active?.isRevealed ?? false);

  /// One second: counts the open question's timers on.
  void tick() {
    final game = state.game.data;
    if (isClosed || game == null || _timersStopped(state)) return;
    emit(_withTimers(state, _now().difference(game.receivedAt)));
  }

  static RoomState _withTimers(RoomState s, Duration since) {
    final timers = s.active?.timersAfter(since) ?? (elapsed: 0, callFriend: 0);
    return s.copyWith(elapsedSeconds: timers.elapsed, callFriendSeconds: timers.callFriend);
  }

  // ------------------------------------------------------- everyone's move

  /// Takes a free seat in [team].
  Future<bool> pickTeam(TeamSide team) =>
      _move((id) => roomRepo.pickTeam(id, team), _applyRoom, as: PendingMove(MoveKind.seat, team));

  // ---------------------------------------------------- the owner's moves

  /// In the lobby: team names, helpers...
  Future<bool> updateSetup(UpdateRoomRequest request) => _move((id) => roomRepo.updateRoom(id, request), _applyRoom);

  /// Moves a player to [team].
  Future<bool> moveMember(String userId, TeamSide team) =>
      _move((id) => roomRepo.setMemberTeam(id, userId, team), _applyRoom, as: PendingMove(MoveKind.member, userId));

  /// Swaps two players of different teams (also when both are full).
  Future<bool> swap(String userId1, String userId2) =>
      _move((id) => roomRepo.swapMembers(id, userId1, userId2), _applyRoom, as: PendingMove(MoveKind.member, userId2));

  /// «قسّملي»: everyone at random into two teams.
  Future<bool> shuffle() => _move(roomRepo.shuffleTeams, _applyRoom, as: const PendingMove(MoveKind.shuffle));

  /// Starts the game (uses one game from the owner's balance).
  Future<bool> start() => _move(roomRepo.startRoom, (room) {
    _applyRoom(room);
    refresh();
  }, as: const PendingMove(MoveKind.start));

  /// «كمّل الجيم»: takes the game off its pause.
  Future<bool> resume() => _move(roomRepo.resumeRoom, (room) {
    _applyRoom(room);
    refresh();
  }, as: const PendingMove(MoveKind.resume));

  /// «كمّلها أوفلاين»: the room is over, and its game goes on on this phone.
  /// Returns the game's id, or `null` on failure.
  Future<String?> continueOffline() async {
    String? gameId;
    await _move(roomRepo.continueOffline, (id) {
      gameId = id;
      _stop();
      emit(state.copyWith(left: true, online: false));
    }, as: const PendingMove(MoveKind.offline));
    return gameId;
  }

  /// «العب تاني»: back to the lobby with the same players.
  Future<bool> replay() => _move(roomRepo.replayRoom, _applyRoom, as: const PendingMove(MoveKind.replay));

  Future<bool> pickCell(int slot) =>
      _move((id) => roomRepo.pickCell(id, slot), _applyGame, as: PendingMove(MoveKind.cell, slot));

  /// «رجوع للوحة», before the reveal.
  Future<bool> backToBoard() => _move(roomRepo.returnToBoard, _applyGame, as: const PendingMove(MoveKind.backToBoard));

  /// For [HelperId.userOn] this turn ([targetUserId] for benchPlayer only).
  Future<bool> useHelper(HelperId helper, {String? targetUserId}) => _move(
    (id) => roomRepo.useHelper(id, helper, targetUserId: targetUserId),
    _applyGame,
    as: PendingMove(MoveKind.helper, helper),
  );

  /// The «كلّم صاحبك» card is open ([open]) or closed, before «ابدأ».
  Future<bool> openCallFriend({bool open = true}) => _move(
    (id) => roomRepo.openCallFriend(id, open: open),
    _applyGame,
    as: const PendingMove(MoveKind.callCard),
    always: true,
  );

  Future<bool> endCallFriend() => _move(roomRepo.endCallFriend, _applyGame, as: const PendingMove(MoveKind.endCall));

  /// «الإجابة», for everyone.
  Future<bool> showAnswer() => _move(roomRepo.revealAnswer, _applyGame, as: const PendingMove(MoveKind.reveal));

  /// «ارجع للسؤال», for everyone, after the reveal.
  Future<bool> backToQuestion() => _move(
    (id) => roomRepo.revealAnswer(id, shown: false),
    _applyGame,
    as: const PendingMove(MoveKind.backToQuestion),
  );

  /// [winner] gets the points; `null` = nobody.
  Future<bool> judge(TeamSide? winner) =>
      _move((id) => roomRepo.judge(id, winner), _applyGame, as: PendingMove(MoveKind.judge, winner));

  /// Adds [steps] × the score step (negative to remove).
  Future<bool> adjustScore(TeamSide team, int steps) =>
      _move((id) => roomRepo.adjustScore(id, team, steps), _applyGame);

  /// Ends the game now.
  Future<bool> finish() => _move(roomRepo.finishRoom, _applyGame, as: const PendingMove(MoveKind.finish));

  // ---------------------------------------------------------------- leaving

  /// Leaves the room and stops listening. The owner leaving pauses a running
  /// game, so their heartbeat stops first: one after it would show them here.
  Future<bool> leave() async {
    if (state.currentRoom == null) return false;
    _heartbeat?.cancel();
    _retry?.cancel();
    final ok = await _move(
      roomRepo.leaveRoom,
      (_) {
        _stop();
        emit(state.copyWith(left: true, online: false));
      },
      as: const PendingMove(MoveKind.leave),
      always: true,
      within: WaitRules.leaveGiveUpAfter,
    );
    if (!ok && !_gone) _startHeartbeat();
    return ok;
  }

  /// Sends a move. With [as], one at a time: taps on it or on another one are
  /// ignored until the answer ([always] sends it anyway). Without it (names
  /// while typing, − / +) moves do not wait for each other.
  Future<bool> _move<T>(
    Future<Either<Failure, T>> Function(String roomId) call,
    void Function(T value) apply, {
    PendingMove? as,
    bool always = false,
    Duration within = WaitRules.giveUpAfter,
  }) async {
    final room = state.currentRoom;
    if (room == null) return false;
    if (as != null && !always && state.pending != null) return false;
    emit(state.copyWith(action: state.action.asLoading(), pending: as == null ? null : () => as));
    final result = await _inTime(call(room.id), within);
    if (isClosed) return false;
    final done = as != null && state.pending == as ? () => null : null;
    return result.fold(
      (failure) {
        emit(state.copyWith(action: state.action.asFailed(failure), pending: done));
        if (failure is NetworkFailure) _lost();
        return false;
      },
      (value) {
        emit(state.copyWith(action: state.action.asSuccess(), pending: done));
        apply(value);
        return true;
      },
    );
  }

  /// A connection that hangs is no connection: the button must work again.
  static Future<Either<Failure, T>> _inTime<T>(
    Future<Either<Failure, T>> call, [
    Duration within = WaitRules.giveUpAfter,
  ]) => call.timeout(within, onTimeout: () => Left<Failure, T>(const NetworkFailure()));

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}

/// How a fetch of the room's game ended.
enum _Fetched { done, missing, failed }
