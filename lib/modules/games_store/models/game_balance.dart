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

  /// Games bought (or given by an admin) and not used yet.
  final int paidGames;

  /// Free games left (one per person, ever).
  final int freeGames;

  int get total => paidGames + freeGames;

  @override
  List<Object?> get props => [paidGames, freeGames];
}
