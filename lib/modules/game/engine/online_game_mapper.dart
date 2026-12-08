import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';
import '../models/game_models.dart';
import '../models/online_game.dart';
import '../models/online_game_requests.dart';

/// Converts between a backend game ([OnlineGame], from `start_game` /
/// `get_game`) and the engine's [Game], and builds the [GameProgress] that
/// `save_game_progress` stores.
///
/// The server keeps scores, turn, helpers, the armed ambush and cell results.
/// The rest of the engine state (players, the open question) travels in the
/// game's `state` snapshot, so "Continue" works on another device too.
abstract final class OnlineGameMapper {
  static const String _playersKey = 'players';
  static const String _activeQuestionKey = 'activeQuestion';

  /// Board cell ids for online games: `slot-<server slot>`.
  static String cellIdForSlot(int slot) => 'slot-$slot';

  static int? slotOf(String cellId) => cellId.startsWith('slot-') ? int.tryParse(cellId.substring(5)) : null;

  /// The `state` snapshot `start_game` stores for a new game (the players of
  /// "split the teams"; no open question yet).
  static Map<String, dynamic> initialState({
    List<Player> teamAPlayers = const [],
    List<Player> teamBPlayers = const [],
  }) =>
      {
        _playersKey: {
          TeamSide.a.name: teamAPlayers.map((p) => p.toJson()).toList(),
          TeamSide.b.name: teamBPlayers.map((p) => p.toJson()).toList(),
        },
      };

  /// The engine [Game] for a backend game.
  static Game toGame(OnlineGame online) {
    final categories = [...online.categories]..sort((a, b) => a.position.compareTo(b.position));

    // slotIndex = 0 / 1 among the cells of the same category and value.
    final seen = <String, int>{};
    final cells = [
      for (final cell in [...online.cells]..sort((a, b) => a.slot.compareTo(b.slot)))
        BoardCell(
          id: cellIdForSlot(cell.slot),
          categoryId: cell.categoryId,
          questionId: cell.questionId,
          points: cell.points,
          slotIndex: seen.update('${cell.categoryId}|${cell.points}', (v) => v + 1, ifAbsent: () => 0),
          isClosed: cell.isClosed,
          awardedTo: cell.awardedTo,
        ),
    ];

    final state = online.state;
    final players = validateMap(state[_playersKey]);
    Team team(TeamSide side, String name, List<String> picked, List<String> used) => Team(
          side: side,
          name: name,
          score: side == TeamSide.a ? online.team1Score : online.team2Score,
          players: validateJsonList(players[side.name], Player.fromJson),
          selectedHelpers: _helpers(picked),
          usedHelpers: _helpers(used).toSet(),
        );

    final teamA = team(TeamSide.a, online.team1Name, online.team1Helpers, online.team1UsedHelpers);
    final teamB = team(TeamSide.b, online.team2Name, online.team2Helpers, online.team2UsedHelpers);
    final finished = online.status == GameStatus.finished;

    // Restore the open question only if its cell is still open.
    var active = validateJson(state[_activeQuestionKey], ActiveQuestion.fromJson);
    if (finished || active == null || cells.safeFirstWhere((c) => c.id == active!.cellId && !c.isClosed) == null) {
      active = null;
    }

    return Game(
      id: online.id,
      name: online.name,
      categoryIds: categories.map((c) => c.id).toList(),
      createdAt: online.updatedAt ?? DateTime.now().toUtc(),
      updatedAt: online.updatedAt ?? DateTime.now().toUtc(),
      replayOf: online.replayOf,
      isOnline: true,
      currentRound: Round(
        roundNumber: 1,
        teamA: teamA,
        teamB: teamB,
        cells: cells,
        currentTurn: online.turn,
        activeQuestion: active,
        pendingAmbush: online.pendingAmbush,
        status: finished ? GameStatus.finished : GameStatus.inProgress,
        winner: finished ? _winner(teamA, teamB) : null,
      ),
    );
  }

  /// What `save_game_progress` stores for [game]: every closed cell (the call
  /// is idempotent), the helpers, the armed ambush and the snapshot.
  static GameProgress toProgress(Game game) {
    final round = game.currentRound;
    return GameProgress(
      gameId: game.id,
      team1Score: round.teamA.score,
      team2Score: round.teamB.score,
      turn: round.currentTurn,
      team1UsedHelpers: _names(round.teamA.usedHelpers),
      team2UsedHelpers: _names(round.teamB.usedHelpers),
      pendingAmbush: round.pendingAmbush,
      state: {
        _playersKey: {
          TeamSide.a.name: round.teamA.players.map((p) => p.toJson()).toList(),
          TeamSide.b.name: round.teamB.players.map((p) => p.toJson()).toList(),
        },
        _activeQuestionKey: round.activeQuestion?.toJson(),
      },
      cells: [
        for (final cell in round.cells)
          if (cell.isClosed && slotOf(cell.id) != null)
            CellResult(slot: slotOf(cell.id)!, isClosed: true, awardedTo: cell.awardedTo),
      ],
      finish: game.status == GameStatus.finished,
    );
  }

  static List<HelperId> _helpers(List<String> names) =>
      names.map(HelperId.values.safeByName).whereType<HelperId>().toList();

  static List<String> _names(Iterable<HelperId> helpers) =>
      HelperId.values.where(helpers.contains).map((h) => h.name).toList();

  static TeamSide? _winner(Team a, Team b) => a.score == b.score ? null : (a.score > b.score ? TeamSide.a : TeamSide.b);
}
