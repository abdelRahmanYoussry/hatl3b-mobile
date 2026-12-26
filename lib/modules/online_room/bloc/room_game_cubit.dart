import 'dart:async';

import '../../../core/config/game_config.dart';
import '../../../core/utils/safe_utils.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/models/media_set.dart';
import '../../game/bloc/game_cubit.dart';
import '../../game/engine/answer_resolution.dart';
import '../../game/engine/online_game_mapper.dart';
import '../models/room_game.dart';
import 'room_cubit.dart';

/// Shows an online room's game on the usual game screens: turns every
/// [RoomState] into a [GameState], and sends the owner's moves to the server
/// through the [RoomCubit]. A refused move is in [RoomState.action].
class RoomGameCubit extends GameCubit {
  RoomGameCubit({required this.room, required this.config})
    : super(stateOf(room.state, callFriendTotal: config.callFriendSeconds) ?? const GameState()) {
    _sub = room.stream.listen((s) {
      final next = stateOf(s, callFriendTotal: config.callFriendSeconds);
      if (next != null && !isClosed) emit(next);
    });
  }

  final RoomCubit room;

  @override
  final GameConfig config;

  late final StreamSubscription<RoomState> _sub;

  /// The game screens' state for [s]; `null` while there is no game.
  /// [callFriendTotal] is what the «كلّم صاحبك» card shows before «ابدأ».
  static GameState? stateOf(RoomState s, {int callFriendTotal = 60}) {
    final online = s.game.data;
    if (online == null) {
      final failure = s.game.failure;
      return failure == null ? null : GameState(game: GenericDataState<Game>(failure: failure));
    }
    final active = online.active;
    final activeId = active == null ? '' : OnlineGameMapper.cellIdForSlot(active.slot);
    return GameState(
      game: GenericDataState<Game>(data: gameOf(s, online, callFriendTotal: callFriendTotal)),
      content: GameContent(
        categories: {
          for (final c in online.categories)
            c.id: GameCategoryInfo(id: c.id, name: c.name, imageUrl: c.imageUrl, mode: c.mode),
        },
        questions: {
          if (active != null)
            activeId: GameQuestionContent(
              question: active.question ?? const MediaSet(text: ''),
              answer: active.answer ?? const MediaSet(text: ''),
            ),
        },
      ),
      answerShown: active?.answerShown ?? false,
      callFriendRunning: s.callFriendSeconds > 0,
      pending: s.pending,
      room: RoomSeat(
        isOwner: s.amOwner,
        ownerName: online.room.owner?.firstName ?? '',
        myName: s.me?.firstName ?? '',
        benched: active?.isBenched ?? false,
      ),
    );
  }

  static Game gameOf(RoomState s, RoomGame online, {int callFriendTotal = 60}) {
    final info = online.game;
    final active = online.active;
    final seen = <String, int>{};

    Team team(TeamSide side) => Team(
      side: side,
      name: side == TeamSide.a ? info.team1Name : info.team2Name,
      score: info.scoreOf(side),
      selectedHelpers: _helpers(side == TeamSide.a ? info.team1Helpers : info.team2Helpers),
      usedHelpers: _helpers(side == TeamSide.a ? info.team1UsedHelpers : info.team2UsedHelpers).toSet(),
    );

    return Game(
      id: info.id,
      name: info.name,
      categoryIds: [for (final c in online.categories) c.id],
      createdAt: online.receivedAt,
      updatedAt: online.receivedAt,
      isOnline: true,
      currentRound: Round(
        roundNumber: 1,
        teamA: team(TeamSide.a),
        teamB: team(TeamSide.b),
        cells: [
          for (final c in online.cells)
            BoardCell(
              id: OnlineGameMapper.cellIdForSlot(c.slot),
              categoryId: c.categoryId,
              questionId: OnlineGameMapper.cellIdForSlot(c.slot),
              points: c.points,
              slotIndex: seen.update('${c.categoryId}|${c.points}', (v) => v + 1, ifAbsent: () => 0),
              isClosed: c.isClosed,
              awardedTo: c.awardedTo,
            ),
        ],
        currentTurn: info.turn,
        pendingAmbush: info.pendingAmbush,
        status: info.status,
        winner: switch (info.winner) {
          RoomWinner.team1 => TeamSide.a,
          RoomWinner.team2 => TeamSide.b,
          _ => null,
        },
        activeQuestion: active == null
            ? null
            : ActiveQuestion(
                cellId: OnlineGameMapper.cellIdForSlot(active.slot),
                categoryId: active.categoryId,
                questionId: OnlineGameMapper.cellIdForSlot(active.slot),
                points: active.points,
                askingTeam: active.askingTeam,
                answeringTeam: active.answeringTeam,
                elapsedSeconds: s.elapsedSeconds,
                isTimerPaused: s.callFriendSeconds > 0 || s.isPaused,
                activeHelpers: [
                  if (active.benchedUserId != null) HelperId.benchPlayer,
                  if (active.twoAnswersTeam != null) HelperId.twoAnswers,
                  if (active.bouncedBack) HelperId.bounceBack,
                ],
                // The owner opened the card: every phone shows it, full.
                callFriendRemainingSeconds: s.callFriendSeconds > 0
                    ? s.callFriendSeconds
                    : active.callFriendWaiting
                    ? callFriendTotal
                    : null,
                // Told by the player's team: an owner on an older version
                // still benches on the team's own question.
                benchedTeam: active.benchedUserId == null
                    ? null
                    : online.room.member(active.benchedUserId!)?.team ?? active.askingTeam,
                benchedPlayerName: active.benchedUserId == null
                    ? null
                    : online.room.member(active.benchedUserId!)?.firstName,
                isBouncedBack: active.bouncedBack,
                ambushBy: active.ambushBy,
                answerRevealed: active.isRevealed,
              ),
      ),
    );
  }

  static List<HelperId> _helpers(List<String> names) =>
      names.map(HelperId.values.safeByName).whereType<HelperId>().toList();

  /// The owner, with no other move on its way (a double tap sends one).
  bool get _mayAct => state.canAct && room.state.pending == null;

  void _move(Future<bool> Function() call) {
    if (_mayAct) call();
  }

  @override
  Future<void> load(String gameId) => room.refresh();

  @override
  Future<void> retry() => room.refresh();

  @override
  void selectCell(String cellId) {
    final slot = OnlineGameMapper.slotOf(cellId);
    if (slot != null && room.state.canPickCell) _move(() => room.pickCell(slot));
  }

  /// Quick taps on − / + all count, so they never wait for each other.
  @override
  void adjustScore(TeamSide team, int steps) {
    if (state.canAct) room.adjustScore(team, steps);
  }

  @override
  List<BenchOption> get benchOptions {
    final turn = state.turn;
    if (turn == null) return const [];
    return [
      for (final m in room.state.currentRoom?.membersOf(turn) ?? const [])
        BenchOption(id: m.userId, name: m.firstName, connected: m.connected),
    ];
  }

  @override
  bool useHelper(HelperId helper, {String? benched}) {
    if (!_mayAct || !room.state.canUse(helper)) return false;
    room.useHelper(helper, targetUserId: benched);
    return true;
  }

  /// Tells the other phones, so they show the card before «ابدأ».
  @override
  void callFriendCardOpened({required bool open}) {
    if (room.isClosed || !state.canAct) return;
    if (open ? room.state.canUse(HelperId.callFriend) : (room.state.active?.callFriendWaiting ?? false)) {
      room.openCallFriend(open: open);
    }
  }

  /// The server starts the call with the helper.
  @override
  void startCallFriend() {}

  @override
  void endCallFriend() {
    if (state.callFriendRunning && !room.isClosed && !room.state.isPaused) _move(room.endCallFriend);
  }

  /// No acting categories online.
  @override
  void actorReady() {}

  @override
  void showAnswer() => _move(room.showAnswer);

  @override
  void backToQuestion() => _move(room.backToQuestion);

  @override
  void backToBoard() {
    if (room.state.canReturnToBoard) _move(room.backToBoard);
  }

  @override
  void award(AnswerResolution resolution) {
    if (!room.state.canJudge) return;
    _move(
      () => room.judge(switch (resolution) {
        AwardToTeam(:final team) => team,
        NoWinner() => null,
      }),
    );
  }

  @override
  void endGame() => _move(room.finish);

  /// The server has every move already.
  @override
  Future<void> save() async {}

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
