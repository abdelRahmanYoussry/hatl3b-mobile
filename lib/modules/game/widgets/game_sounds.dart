import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sound/sound_player.dart';
import '../bloc/game_cubit.dart';

/// The board's sound effects, read from what changed in the game: a cell
/// opens, a helper is used, the answer shows, a call ends, the timer turns
/// red, the points go to a team or to nobody, and the end (win or draw). Also keeps the background music
/// quiet while the game is on screen.
class GameSounds extends StatefulWidget {
  const GameSounds({super.key, required this.child});

  final Widget child;

  /// How long before the red the timer sound starts (the length of
  /// `time_warning.mp3`).
  static const int timeWarningLeadSeconds = 7;

  /// The sound for going from [before] to [after], if any.
  static SoundEffect? effectFor(GameState before, GameState after, {required int warnSeconds}) {
    if (!before.isLoaded || !after.isLoaded) return null;
    if (!before.isFinished && after.isFinished) {
      final round = after.round!;
      return round.teamA.score == round.teamB.score ? SoundEffect.draw : SoundEffect.win;
    }
    final was = before.active;
    final now = after.active;
    if (was == null && now != null) return SoundEffect.cellOpen;
    if (was != null && now == null) {
      // Back to the board: nothing was judged.
      if (_closedCells(after) == _closedCells(before)) return null;
      final gained = _total(after) > _total(before) || _anyGained(before, after);
      return gained ? SoundEffect.correct : SoundEffect.wrong;
    }
    if (_usedHelpers(after) > _usedHelpers(before)) return SoundEffect.helper;
    if (!before.answerShown && after.answerShown) return SoundEffect.answerReveal;
    if (before.callFriendRunning && !after.callFriendRunning) return SoundEffect.callEnd;
    // The warning sound lasts about 7 seconds: it starts that much before
    // the timer turns red, so it ends as the red comes.
    final soundAt = warnSeconds - timeWarningLeadSeconds;
    if (was != null && now != null && was.elapsedSeconds < soundAt && now.elapsedSeconds >= soundAt) {
      return SoundEffect.timeWarning;
    }
    return null;
  }

  static int _total(GameState s) => s.round!.teamA.score + s.round!.teamB.score;

  /// With «كمين» one team gains what the other loses, so the total stays.
  static bool _anyGained(GameState before, GameState after) =>
      _score(after, TeamSide.a) > _score(before, TeamSide.a) || _score(after, TeamSide.b) > _score(before, TeamSide.b);

  static int _score(GameState s, TeamSide side) => s.round!.team(side).score;

  static int _closedCells(GameState s) => s.round!.cells.where((c) => c.isClosed).length;

  static int _usedHelpers(GameState s) => s.round!.teamA.usedHelpers.length + s.round!.teamB.usedHelpers.length;

  @override
  State<GameSounds> createState() => _GameSoundsState();
}

class _GameSoundsState extends State<GameSounds> {
  late final GameCubit _cubit;
  late GameState _last;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<GameCubit>();
    _last = _cubit.state;
  }

  void _changed(BuildContext context, GameState state) {
    final effect = GameSounds.effectFor(_last, state, warnSeconds: _cubit.engine.config.questionWarnSeconds);
    _last = state;
    if (effect != null) SoundPlayer.playEffect(effect);
  }

  @override
  Widget build(BuildContext context) {
    return MusicMute(
      child: BlocListener<GameCubit, GameState>(listener: _changed, child: widget.child),
    );
  }
}
