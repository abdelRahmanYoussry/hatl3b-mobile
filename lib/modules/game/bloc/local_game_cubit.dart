import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../../../core/utils/states/generic_state.dart';
import '../../content/repo/content_repo.dart';
import '../../games_store/game_saver.dart';
import '../../games_store/repo/games_repo.dart';
import '../../games_store/repo/online_games_repo.dart';
import '../engine/answer_resolution.dart';
import '../engine/game_engine.dart';
import '../engine/game_engine_exception.dart';
import '../engine/helpers/helper_strategy.dart';
import '../engine/online_game_mapper.dart';
import 'game_cubit.dart';

export 'game_cubit.dart';

/// A game on one phone, over the [GameEngine]: every action goes through the engine, then the game is
/// saved on the device (and on the server for online games, by [saver]).
///
/// Also the clock: the question timer counts up every second (paused while
/// a friend is called, and in an acting category until the actor saw the
/// word), and the «كلّم صاحبك» countdown once started.
class LocalGameCubit extends GameCubit {
  LocalGameCubit({
    required this.gamesRepo,
    required this.contentRepo,
    required this.engine,
    required this.saver,
    this.onlineGamesRepo,
    this.tickEvery = const Duration(seconds: 1),
  });

  final GamesRepo gamesRepo;
  final ContentRepo contentRepo;
  final GameEngine engine;
  final GameSaver saver;

  /// `null` when the app runs without Supabase.
  final OnlineGamesRepo? onlineGamesRepo;

  final Duration tickEvery;
  Timer? _ticker;
  String? _gameId;

  @override
  GameConfig get config => engine.config;

  // ------------------------------------------------------------------ loading

  /// The game from the device (or the server) and the questions it needs.
  @override
  Future<void> load(String gameId) async {
    _gameId = gameId;
    emit(state.copyWith(game: state.game.asLoading()));

    final local = await gamesRepo.loadGame(gameId);
    if (isClosed) return;
    var game = local.getOrElse(() => null);

    GameContent? content;
    Failure? failure;
    final online = onlineGamesRepo;
    if ((game == null || game.isOnline) && online != null) {
      final result = await online.getGame(gameId);
      if (isClosed) return;
      result.fold((f) => failure = f, (server) {
        game ??= OnlineGameMapper.toGame(server);
        content = GameContent.fromOnline(server);
      });
    } else if (game != null) {
      final bundle = await contentRepo.loadContent();
      if (isClosed) return;
      bundle.fold((f) => failure = f, (b) => content = GameContent.fromBundle(b, game!));
    }

    if (game == null || content == null) {
      emit(state.copyWith(game: state.game.asFailed(failure ?? const UnknownFailure('game_not_found'))));
      return;
    }
    emit(
      GameState(
        game: GenericDataState<Game>(data: game),
        content: content,
      ),
    );
    _syncTicker();
  }

  /// Tries again after a failed [load].
  @override
  Future<void> retry() async {
    final id = _gameId;
    if (id != null) await load(id);
  }

  // -------------------------------------------------------------------- board

  /// Opens a cell for the team whose turn it is.
  @override
  void selectCell(String cellId) {
    if (_apply((g) => engine.selectCell(g, cellId))) {
      emit(state.copyWith(answerShown: false, callFriendRunning: false, actorReady: false));
      _syncTicker();
    }
  }

  /// Manual − / + on the scoreboard ([steps] × the score step).
  @override
  void adjustScore(TeamSide team, int steps) => _apply((g) => engine.adjustScore(g, team: team, steps: steps));

  // ----------------------------------------------------------------- question

  /// The other team's players, when the teams were split with names.
  @override
  List<BenchOption> get benchOptions {
    final round = state.round;
    if (round == null) return const [];
    return [
      for (final p in round.team(round.currentTurn.other).players)
        if (p.name.trim().isNotEmpty) BenchOption(id: p.name, name: p.name),
    ];
  }

  @override
  bool useHelper(HelperId helper, {String? benched}) {
    final turn = state.turn;
    if (turn == null || !state.canUse(helper)) return false;
    return _apply(
      (g) => engine.activateHelper(
        g,
        actingTeam: turn,
        helperId: helper,
        input: HelperActivationInput(targetPlayerName: benched),
      ),
    );
  }

  /// «ابدأ» on the «كلّم صاحبك» card.
  @override
  void startCallFriend() {
    if (state.active?.isCallFriendActive ?? false) emit(state.copyWith(callFriendRunning: true));
  }

  /// «إنهاء», «ارجع للسؤال», or the countdown ran out: the question timer
  /// goes on.
  @override
  void endCallFriend() {
    if (!(state.active?.isCallFriendActive ?? false)) return;
    _apply((g) => engine.updateActiveQuestionTimer(g, clearCallFriend: true, isTimerPaused: false));
    emit(state.copyWith(callFriendRunning: false));
  }

  /// The actor scanned the word: the timer starts.
  @override
  void actorReady() => emit(state.copyWith(actorReady: true));

  /// «الإجابة»: saved with the game, so the board stays out of reach even
  /// after leaving and coming back.
  @override
  void showAnswer() {
    if (_apply(engine.revealAnswer)) emit(state.copyWith(answerShown: true));
  }

  @override
  void backToQuestion() => emit(state.copyWith(answerShown: false));

  /// «رجوع للوحة»: leaves the question unanswered, before its answer shows.
  @override
  void backToBoard() {
    if (_apply(engine.returnToBoard)) {
      emit(state.copyWith(answerShown: false, callFriendRunning: false, actorReady: false));
      _syncTicker();
    }
  }

  /// «مين ياخد النقط؟»: scores, closes the cell, passes the turn; the game
  /// ends with the last cell.
  @override
  void award(AnswerResolution resolution) {
    if (_apply((g) => engine.resolveActiveQuestion(g, resolution))) {
      emit(state.copyWith(answerShown: false, callFriendRunning: false, actorReady: false));
      _syncTicker();
    }
  }

  /// «أنهي الجيم»: the winner is the team ahead now.
  @override
  void endGame() {
    _apply(engine.finishGame);
    _syncTicker();
  }

  /// Saves now (leaving the game keeps the timer where it is).
  @override
  Future<void> save() async {
    final game = state.game.data;
    if (game != null) await saver.save(game);
  }

  // -------------------------------------------------------------------- clock

  /// One second: the friend countdown when it runs, else the question timer.
  void tick() {
    final active = state.active;
    if (active == null || state.isFinished) return;
    if (active.isCallFriendActive) {
      if (!state.callFriendRunning) return;
      final left = (active.callFriendRemainingSeconds ?? 0) - 1;
      if (left <= 0) {
        endCallFriend();
      } else {
        _set(engine.updateActiveQuestionTimer(state.game.data!, callFriendRemainingSeconds: left));
      }
      return;
    }
    if (active.isTimerPaused || (state.isActing && !state.actorReady)) return;
    _set(engine.updateActiveQuestionTimer(state.game.data!, elapsedSeconds: active.elapsedSeconds + 1));
  }

  void _syncTicker() {
    final running = state.active != null && !state.isFinished;
    if (running && _ticker == null) {
      _ticker = Timer.periodic(tickEvery, (_) => tick());
    } else if (!running) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  // ------------------------------------------------------------------ helpers

  /// Runs an engine step, shows it and saves it. `false` when the engine
  /// refused it (the screens only offer allowed steps).
  bool _apply(Game Function(Game) step) {
    final game = state.game.data;
    if (game == null) return false;
    final Game next;
    try {
      next = step(game);
    } on GameEngineException {
      return false;
    }
    _set(next);
    saver.save(next).then(_saved);
    return true;
  }

  /// Right(false): an online game is waiting to reach the server.
  void _saved(Either<Failure, bool> result) {
    if (isClosed) return;
    final offline = !result.getOrElse(() => true);
    if (offline != state.offline) emit(state.copyWith(offline: offline));
  }

  void _set(Game game) => emit(state.copyWith(game: state.game.asSuccess(game)));

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
