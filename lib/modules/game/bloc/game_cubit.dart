import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/config/game_config.dart';
import '../engine/answer_resolution.dart';
import 'game_state.dart';

export '../models/game_content.dart';
export '../models/game_models.dart';
export 'game_state.dart';

/// One game, for the board, question and answer screens. They only know this
/// type: `LocalGameCubit` plays a game on one phone, `RoomGameCubit` shows the
/// game of an online room (and sends its owner's moves to the server).
abstract class GameCubit extends Cubit<GameState> {
  GameCubit([super.initialState = const GameState()]);

  /// The game's numbers (timers, score step...).
  GameConfig get config;

  Future<void> load(String gameId);

  /// Tries again after a failed [load].
  Future<void> retry();

  // -------------------------------------------------------------------- board

  /// Opens a cell for the team whose turn it is.
  void selectCell(String cellId);

  /// Arms «الكمين» on the board for the team whose turn it is.
  bool armAmbush() => useHelper(HelperId.ambush);

  /// Manual − / + on the scoreboard ([steps] × the score step).
  void adjustScore(TeamSide team, int steps);

  // ----------------------------------------------------------------- question

  /// Who can sit out with «على جنب»: the players of the team whose question it
  /// is; empty when the names are not known.
  List<BenchOption> get benchOptions;

  /// Uses [helper] for its team ([HelperId.userOn]); [benched] is the
  /// [BenchOption.id] for «على جنب». `false` when it cannot be used now.
  bool useHelper(HelperId helper, {String? benched});

  /// The «كلّم صاحبك» card opened ([open]) or closed. Online, the other
  /// phones show it before «ابدأ»; offline nothing happens.
  void callFriendCardOpened({required bool open}) {}

  /// «ابدأ» on the «كلّم صاحبك» card.
  void startCallFriend();

  /// «إنهاء», «ارجع للسؤال», or the countdown ran out.
  void endCallFriend();

  /// The actor scanned the word: the timer starts.
  void actorReady();

  /// «الإجابة».
  void showAnswer();

  void backToQuestion();

  /// «رجوع للوحة»: leaves the question unanswered, before its answer shows.
  void backToBoard();

  /// «مين ياخد النقط؟».
  void award(AnswerResolution resolution);

  /// «أنهي الجيم»: the winner is the team ahead now.
  void endGame();

  /// Saves now, before leaving.
  Future<void> save();
}

/// A player «على جنب» can pick.
class BenchOption extends Equatable {
  const BenchOption({required this.id, required this.name, this.connected});

  final String id;
  final String name;

  /// Online rooms only: whether their phone is connected.
  final bool? connected;

  @override
  List<Object?> get props => [id, name, connected];
}
