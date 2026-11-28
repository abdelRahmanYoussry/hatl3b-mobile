import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';
import '../game_engine_exception.dart';
import 'helper_strategy.dart';

/// Sits out one player from the opposing team for the current question.
///
/// If the opposing team has named players, a valid player name must be selected.
/// Otherwise a generic banner is shown (`benchedPlayerName == null`).
class BenchPlayerHelper implements HelperStrategy {
  const BenchPlayerHelper();

  @override
  HelperId get id => HelperId.benchPlayer;

  @override
  ActiveQuestion apply({
    required ActiveQuestion activeQuestion,
    required Round round,
    required GameConfig config,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    final opponent = round.team(activeQuestion.askingTeam.other);
    String? chosenName;

    if (opponent.players.isNotEmpty) {
      final candidate = input.targetPlayerName?.trim();
      final matches = opponent.players.any((p) => p.name == candidate);
      if (candidate == null || candidate.isEmpty || !matches) {
        throw const GameEngineException(
          'benchPlayer requires selecting a valid player from the opposing team.',
        );
      }
      chosenName = candidate;
    }

    return activeQuestion.copyWith(
      benchedPlayerName: chosenName,
      clearBenchedPlayerName: chosenName == null,
      activeHelpers: [...activeQuestion.activeHelpers, id],
    );
  }
}
