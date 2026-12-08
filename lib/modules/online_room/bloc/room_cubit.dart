import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import '../models/room_requests.dart';
import '../models/room_signal.dart';
import '../repo/room_repo.dart';
import 'room_state.dart';

export 'room_state.dart';

/// Starts a repeating timer (`Timer.periodic` in the app, a fake in tests).
typedef PeriodicTimerFactory = Timer Function(Duration every, void Function(Timer timer) tick);

/// Runs one online room for the signed-in player, from the lobby to the end
/// of its game. The server is the referee; this cubit keeps the state fresh:
///
/// - listens to the room's live channel and refetches on every signal
///   (broadcasts carry no data, and some may be missed around a reconnect);
/// - sends the heartbeat every [heartbeatEvery] ("I'm here");
/// - ticks the question countdowns every [tickEvery] from the server clock,
///   and asks the server to reveal when the reveal timer runs out.
///
/// Screens call [create] or [join] once, then the moves.
class RoomCubit extends Cubit<RoomState> {
  RoomCubit({
    required this.roomRepo,
    required this.currentUserId,
    this.heartbeatEvery = const Duration(seconds: 10),
    this.tickEvery = const Duration(seconds: 1),
    PeriodicTimerFactory? periodic,
    DateTime Function()? now,
  })  : _periodic = periodic ?? Timer.periodic,
        _now = now ?? DateTime.now,
        super(const RoomState());

  final RoomRepo roomRepo;
  final Duration heartbeatEvery;
  final Duration tickEvery;
  /// The signed-in player's id.
  final String? Function() currentUserId;
  final PeriodicTimerFactory _periodic;
  final DateTime Function() _now;

  StreamSubscription<RoomSignal>? _signals;
  Timer? _heartbeat;
  Timer? _ticker;
  bool _refreshing = false;
  bool _refreshAgain = false;

  /// The question (game id + slot) we already asked the server to reveal.
  String? _revealAsked;

  // ---------------------------------------------------------------- entering

  /// Creates a room and enters it as its owner.
  Future<bool> create(CreateRoomRequest request) => _enterWith(roomRepo.createRoom(request));

  /// Joins a room by its code and enters it.
  Future<bool> join(String code, TeamSide team) => _enterWith(roomRepo.joinRoom(code, team));

  Future<bool> _enterWith(Future<Either<Failure, Room>> call) async {
    emit(state.copyWith(action: state.action.asLoading()));
    final result = await call;
    if (isClosed) return false;
    final room = result.fold((failure) {
      emit(state.copyWith(action: state.action.asFailed(failure)));
      return null;
    }, (room) => room);
    if (room == null) return false;

    emit(state.copyWith(
      myUserId: currentUserId(),
      room: state.room.asSuccess(room),
      action: state.action.asSuccess(),
      left: false,
    ));
    _start(room.code);
    await refresh();
    return true;
  }

  void _start(String code) {
    _stop();
    _signals = roomRepo.watch(code).listen(_onSignal);
    _heartbeat = _periodic(heartbeatEvery, (_) => sendHeartbeat());
    _ticker = _periodic(tickEvery, (_) => tick());
  }

  void _stop() {
    _signals?.cancel();
    _heartbeat?.cancel();
    _ticker?.cancel();
    _signals = null;
    _heartbeat = null;
    _ticker = null;
  }

  void _onSignal(RoomSignal signal) {
    if (isClosed) return;
    switch (signal) {
      case RoomOffline():
        emit(state.copyWith(online: false));
      case RoomOnline():
        emit(state.copyWith(online: true));
        refresh();
      case RoomChanged():
        refresh();
    }
  }

  // ------------------------------------------------------------- refreshing

  /// Fetches the room (lobby) or its game (playing, finished). Calls that
  /// arrive while a fetch runs are folded into one more fetch.
  Future<void> refresh() async {
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _refreshAgain = false;
        await _fetch();
      } while (_refreshAgain && !isClosed);
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _fetch() async {
    final room = state.currentRoom;
    if (room == null || isClosed) return;

    if (room.status == RoomStatus.waiting) {
      final result = await roomRepo.getRoom(room.id);
      if (isClosed) return;
      final fresh = result.fold((failure) {
        emit(state.copyWith(room: state.room.asFailed(failure)));
        return null;
      }, (r) => r);
      if (fresh == null) return;
      _applyRoom(fresh);
      if (fresh.status == RoomStatus.waiting) return;
    }

    final result = await roomRepo.getRoomGame(room.id);
    if (isClosed) return;
    result.fold(
      (failure) => emit(state.copyWith(game: state.game.asFailed(failure))),
      _applyGame,
    );
  }

  void _applyRoom(Room room) {
    emit(state.copyWith(room: state.room.asSuccess(room)));
  }

  void _applyGame(RoomGame game) {
    emit(state.copyWith(room: state.room.asSuccess(game.room), game: state.game.asSuccess(game)));
    tick();
  }

  // ------------------------------------------------------------ live timers

  /// "I'm here". Also notices the start of the game if a signal was missed.
  Future<void> sendHeartbeat() async {
    final room = state.currentRoom;
    if (room == null || state.left) return;
    final result = await roomRepo.heartbeat(room.id);
    if (isClosed) return;
    result.fold((_) {}, (fresh) {
      final started = fresh.status != RoomStatus.waiting && state.game.data == null;
      _applyRoom(fresh);
      if (started) refresh();
    });
  }

  /// Recomputes the countdowns; when the reveal time is up, asks the server
  /// to reveal (once per question, again only if that failed).
  void tick() {
    if (isClosed) return;
    final game = state.game.data;
    final question = game?.active;
    if (game == null || question == null) {
      if (state.revealIn != Duration.zero || state.callFriendLeft != Duration.zero) {
        emit(state.copyWith(revealIn: Duration.zero, callFriendLeft: Duration.zero));
      }
      return;
    }

    final serverNow = game.serverTime(_now());
    final revealIn = question.revealIn(serverNow);
    final callFriendLeft = question.callFriendLeft(serverNow);
    if (revealIn != state.revealIn || callFriendLeft != state.callFriendLeft) {
      emit(state.copyWith(revealIn: revealIn, callFriendLeft: callFriendLeft));
    }

    final key = '${game.game.id}:${question.slot}';
    if (state.isPlaying &&
        !question.isRevealed &&
        question.revealDueAt != null &&
        revealIn == Duration.zero &&
        _revealAsked != key) {
      _revealAsked = key;
      _askReveal(game.room.id, key);
    }
  }

  Future<void> _askReveal(String roomId, String key) async {
    final result = await roomRepo.revealIfDue(roomId);
    if (isClosed) return;
    result.fold(
      (_) {
        if (_revealAsked == key) _revealAsked = null; // try again on the next tick
      },
      _applyGame,
    );
  }

  // ------------------------------------------------------------------ moves

  /// Owner: starts the game (uses one game from the owner's balance).
  Future<bool> start() => _move((id) => roomRepo.startRoom(id), _applyStarted);

  /// Owner: moves a player to [team].
  Future<bool> moveMember(String userId, TeamSide team) =>
      _move((id) => roomRepo.setMemberTeam(id, userId, team), _applyRoom);

  /// Owner: makes [userId] their team's captain.
  Future<bool> makeCaptain(String userId) => _move((id) => roomRepo.setCaptain(id, userId), _applyRoom);

  /// Captain on turn: opens a cell.
  Future<bool> pickCell(int slot) => _move((id) => roomRepo.pickCell(id, slot), _applyGame);

  /// Captain on turn: uses a helper ([targetUserId] for benchPlayer only).
  Future<bool> useHelper(HelperId helper, {String? targetUserId}) =>
      _move((id) => roomRepo.useHelper(id, helper, targetUserId: targetUserId), _applyGame);

  /// Any player of a team that may answer; the first send is final.
  Future<bool> submitAnswer(List<String> answers) => _move((id) => roomRepo.submitAnswer(id, answers), _applyGame);

  /// Owner, after the reveal: [winner] gets the points; `null` = nobody.
  Future<bool> judge(TeamSide? winner) => _move((id) => roomRepo.judge(id, winner), _applyGame);

  /// Owner: adds [steps] × the score step (negative to remove).
  Future<bool> adjustScore(TeamSide team, int steps) =>
      _move((id) => roomRepo.adjustScore(id, team, steps), _applyGame);

  /// Owner: ends the game now.
  Future<bool> finish() => _move((id) => roomRepo.finishRoom(id), _applyGame);

  /// Leaves the room and stops listening.
  Future<bool> leave() => _move((id) => roomRepo.leaveRoom(id), (_) {
        _stop();
        emit(state.copyWith(left: true, online: false));
      });

  void _applyStarted(Room room) {
    _applyRoom(room);
    refresh();
  }

  Future<bool> _move<T>(Future<Either<Failure, T>> Function(String roomId) call, void Function(T value) apply) async {
    final room = state.currentRoom;
    if (room == null) return false;
    emit(state.copyWith(action: state.action.asLoading()));
    final result = await call(room.id);
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(action: state.action.asFailed(failure)));
        return false;
      },
      (value) {
        emit(state.copyWith(action: state.action.asSuccess()));
        apply(value);
        return true;
      },
    );
  }

  @override
  Future<void> close() {
    _stop();
    return super.close();
  }
}
