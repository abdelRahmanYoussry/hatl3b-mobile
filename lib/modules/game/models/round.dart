import 'package:equatable/equatable.dart';

import '../../../core/config/game_config.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/safe_utils.dart';
import 'active_question.dart';
import 'board_cell.dart';
import 'game_status.dart';
import 'team.dart';

/// A single playable round of a [Game] (36 cells, scores, turn, used helpers).
class Round extends Equatable {
  Round({
    required this.roundNumber,
    required this.teamA,
    required this.teamB,
    required List<BoardCell> cells,
    required this.currentTurn,
    this.activeQuestion,
    this.status = GameStatus.inProgress,
    this.winner,
    this.pendingAmbush,
  }) : cells = List.unmodifiable(cells);

  factory Round.fromJson(Map<String, dynamic> json) {
    return Round(
      roundNumber: validateInt(json['roundNumber'], 1),
      teamA: Team.fromJson(validateMap(json['teamA'])),
      teamB: Team.fromJson(validateMap(json['teamB'])),
      cells: validateJsonList(json['cells'], BoardCell.fromJson),
      currentTurn: TeamSide.values.safeByName(validateString(json['currentTurn'])) ?? TeamSide.a,
      activeQuestion: validateJson(json['activeQuestion'], ActiveQuestion.fromJson),
      status: GameStatus.values.safeByName(validateString(json['status'])) ?? GameStatus.inProgress,
      winner: TeamSide.values.safeByName(
        validString(json['winner']) ? json['winner'].toString() : null,
      ),
      pendingAmbush: TeamSide.values.safeByName(
        validString(json['pendingAmbush']) ? json['pendingAmbush'].toString() : null,
      ),
    );
  }

  final int roundNumber;
  final Team teamA;
  final Team teamB;
  final List<BoardCell> cells;
  final TeamSide currentTurn;
  final ActiveQuestion? activeQuestion;
  final GameStatus status;

  /// Winner once [status] is [GameStatus.finished] (`null` = draw or in progress).
  final TeamSide? winner;

  /// Team that armed `ambush` on the board for its next question (`null` = none).
  final TeamSide? pendingAmbush;

  Team team(TeamSide side) => side == TeamSide.a ? teamA : teamB;

  bool get allCellsClosed => cells.isNotEmpty && cells.every((c) => c.isClosed);

  bool get isDraw => status == GameStatus.finished && winner == null;

  BoardCell? cellById(String cellId) => cells.safeFirstWhere((c) => c.id == cellId);

  List<BoardCell> cellsForCategory(String categoryId) =>
      cells.where((c) => c.categoryId == categoryId).toList();

  Round copyWith({
    int? roundNumber,
    Team? teamA,
    Team? teamB,
    List<BoardCell>? cells,
    TeamSide? currentTurn,
    ActiveQuestion? activeQuestion,
    bool clearActiveQuestion = false,
    GameStatus? status,
    TeamSide? winner,
    bool clearWinner = false,
    TeamSide? pendingAmbush,
    bool clearPendingAmbush = false,
  }) {
    return Round(
      roundNumber: roundNumber ?? this.roundNumber,
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      cells: cells ?? this.cells,
      currentTurn: currentTurn ?? this.currentTurn,
      activeQuestion: clearActiveQuestion ? null : (activeQuestion ?? this.activeQuestion),
      status: status ?? this.status,
      winner: clearWinner ? null : (winner ?? this.winner),
      pendingAmbush: clearPendingAmbush ? null : (pendingAmbush ?? this.pendingAmbush),
    );
  }

  Map<String, dynamic> toJson() => {
        'roundNumber': roundNumber,
        'teamA': teamA.toJson(),
        'teamB': teamB.toJson(),
        'cells': cells.map((c) => c.toJson()).toList(),
        'currentTurn': currentTurn.name,
        'activeQuestion': activeQuestion?.toJson(),
        'status': status.name,
        'winner': winner?.name,
        'pendingAmbush': pendingAmbush?.name,
      };

  @override
  List<Object?> get props => [
        roundNumber,
        teamA,
        teamB,
        cells,
        currentTurn,
        activeQuestion,
        status,
        winner,
        pendingAmbush,
      ];
}
