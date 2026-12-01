import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import 'online_game.dart';

/// What the create-game flow sends to `start_game`.
class StartGameRequest extends Equatable {
  const StartGameRequest({
    required this.categoryIds,
    required this.name,
    required this.team1Name,
    required this.team2Name,
    required this.team1Helpers,
    required this.team2Helpers,
    this.state = const {},
    this.replayOf,
  });

  /// The 6 categories in board order.
  final List<String> categoryIds;
  final String name;
  final String team1Name;
  final String team2Name;

  /// 3 distinct helper ids per team (from `GameSettings.availableHelpers`).
  final List<String> team1Helpers;
  final List<String> team2Helpers;

  /// The app's own snapshot (players, timer...).
  final Map<String, dynamic> state;

  /// "Play again": the finished game this one replays. Always a paid game.
  final String? replayOf;

  Map<String, dynamic> toParams() => {
        'p_category_ids': categoryIds,
        'p_name': name.trim(),
        'p_team1_name': team1Name.trim(),
        'p_team2_name': team2Name.trim(),
        'p_team1_helpers': team1Helpers,
        'p_team2_helpers': team2Helpers,
        'p_state': state,
        'p_replay_of': replayOf,
      };

  @override
  List<Object?> get props => [categoryIds, name, team1Name, team2Name, team1Helpers, team2Helpers, state, replayOf];
}

/// The result of one board cell, sent with [GameProgress].
class CellResult extends Equatable {
  const CellResult({required this.slot, required this.isClosed, this.awardedTo});

  final int slot;

  /// `false` re-opens the cell.
  final bool isClosed;

  /// `null` on a closed cell means nobody got the points.
  final TeamSide? awardedTo;

  Map<String, dynamic> toJson() => {
        'slot': slot,
        'answered_by': !isClosed ? null : (awardedTo == null ? 'nobody' : teamSideToBackend(awardedTo!)),
      };

  @override
  List<Object?> get props => [slot, isClosed, awardedTo];
}

/// A snapshot of a running game for `save_game_progress`.
class GameProgress extends Equatable {
  const GameProgress({
    required this.gameId,
    required this.team1Score,
    required this.team2Score,
    required this.turn,
    required this.team1UsedHelpers,
    required this.team2UsedHelpers,
    this.pendingAmbush,
    this.state,
    this.cells = const [],
    this.finish = false,
  });

  final String gameId;
  final int team1Score;
  final int team2Score;
  final TeamSide turn;

  /// All helpers each team has used so far (a used helper stays used).
  final List<String> team1UsedHelpers;
  final List<String> team2UsedHelpers;
  final TeamSide? pendingAmbush;

  /// `null` keeps the saved snapshot.
  final Map<String, dynamic>? state;

  /// Cells whose result changed since the last save.
  final List<CellResult> cells;

  /// True ends the game.
  final bool finish;

  Map<String, dynamic> toParams() => {
        'p_game_id': gameId,
        'p_team1_score': team1Score,
        'p_team2_score': team2Score,
        'p_turn': teamSideToBackend(turn),
        'p_team1_used_helpers': team1UsedHelpers,
        'p_team2_used_helpers': team2UsedHelpers,
        'p_pending_ambush': pendingAmbush == null ? null : teamSideToBackend(pendingAmbush!),
        'p_state': state,
        'p_answers': cells.map((c) => c.toJson()).toList(),
        'p_finish': finish,
      };

  @override
  List<Object?> get props => [
        gameId,
        team1Score,
        team2Score,
        turn,
        team1UsedHelpers,
        team2UsedHelpers,
        pendingAmbush,
        state,
        cells,
        finish,
      ];
}
