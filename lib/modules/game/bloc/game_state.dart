import 'package:equatable/equatable.dart';

import '../../../core/utils/states/generic_state.dart';
import '../../content/models/category_mode.dart';
import '../models/game_content.dart';
import '../models/game_models.dart';

/// The game screens: the engine [Game] with its [content], and what only the
/// screen needs (the answer shown, the call running, the actor ready).
class GameState extends Equatable {
  const GameState({
    this.game = const GenericDataState<Game>(loading: true),
    this.content,
    this.answerShown = false,
    this.callFriendRunning = false,
    this.actorReady = false,
    this.offline = false,
  });

  final GenericDataState<Game> game;
  final GameContent? content;

  /// «الإجابة» was pressed: the answer and «مين ياخد النقط؟» show.
  final bool answerShown;

  /// «ابدأ» was pressed on the «كلّم صاحبك» card: its countdown runs.
  final bool callFriendRunning;

  /// In an acting category, the actor saw the word: the timer runs.
  final bool actorReady;

  /// The last step of an online game did not reach the server (no internet):
  /// it is saved on the device and sent later (Figma `SYS · Board — Offline toast`).
  final bool offline;

  bool get isLoaded => game.data != null && content != null;

  Round? get round => game.data?.currentRound;

  ActiveQuestion? get active => round?.activeQuestion;

  bool get isFinished => game.data?.status == GameStatus.finished;

  /// The open question is in an acting category.
  bool get isActing => active != null && content?.category(active!.categoryId)?.mode == CategoryMode.acting;

  /// The team the helpers on the side belong to (the one whose turn it is).
  TeamSide? get turn => round?.currentTurn;

  /// [helper] can be used by the team whose turn it is right now.
  bool canUse(HelperId helper) {
    final r = round;
    if (r == null || isFinished) return false;
    final team = r.team(r.currentTurn);
    if (!team.selectedHelpers.contains(helper) || team.usedHelpers.contains(helper)) return false;
    return helper.isUsedOnBoard ? r.activeQuestion == null && r.pendingAmbush == null : r.activeQuestion != null;
  }

  GameState copyWith({
    GenericDataState<Game>? game,
    GameContent? content,
    bool? answerShown,
    bool? callFriendRunning,
    bool? actorReady,
    bool? offline,
  }) => GameState(
    game: game ?? this.game,
    content: content ?? this.content,
    answerShown: answerShown ?? this.answerShown,
    callFriendRunning: callFriendRunning ?? this.callFriendRunning,
    actorReady: actorReady ?? this.actorReady,
    offline: offline ?? this.offline,
  );

  @override
  List<Object?> get props => [game, content, answerShown, callFriendRunning, actorReady, offline];
}
