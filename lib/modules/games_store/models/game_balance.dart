import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// How many games the user can start (`get_balance`).
class GameBalance extends Equatable {
  const GameBalance({required this.paidGames, required this.freeGames});

  factory GameBalance.fromJson(Map<String, dynamic> json) {
    return GameBalance(
      paidGames: validateInt(json['paid_games']),
      freeGames: validateInt(json['free_games']),
    );
  }

  /// Games bought (or given by an admin) and not used yet. Negative after a
  /// refund of games already played: the next purchase pays that first.
  final int paidGames;

  /// Free games left (one per person, ever).
  final int freeGames;

  /// Games owed from a refund (0 when none), e.g. for "you owe 1 game".
  int get owedGames => paidGames < 0 ? -paidGames : 0;

  /// Games the player can start now. A debt never hides the free game.
  int get total => (paidGames < 0 ? 0 : paidGames) + freeGames;

  bool get canStartGame => total > 0;

  @override
  List<Object?> get props => [paidGames, freeGames];
}
