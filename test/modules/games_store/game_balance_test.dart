import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/games_store/models/game_balance.dart';

void main() {
  test('normal balance', () {
    const balance = GameBalance(paidGames: 2, freeGames: 1);
    expect((balance.total, balance.owedGames, balance.canStartGame), (3, 0, true));
  });

  test('a refund debt is owed and does not hide the free game', () {
    const balance = GameBalance(paidGames: -1, freeGames: 1);
    expect((balance.total, balance.owedGames, balance.canStartGame), (1, 1, true));
  });

  test('a debt with no free game: nothing to start', () {
    const balance = GameBalance(paidGames: -2, freeGames: 0);
    expect((balance.total, balance.owedGames, balance.canStartGame), (0, 2, false));
  });

  test('fromJson keeps a negative paid balance', () {
    expect(GameBalance.fromJson({'paid_games': -1, 'free_games': 0}).paidGames, -1);
  });
}
