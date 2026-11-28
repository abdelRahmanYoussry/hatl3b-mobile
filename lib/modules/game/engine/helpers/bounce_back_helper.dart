import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';
import 'helper_strategy.dart';

/// Transfers the active question to the opposing team in both scoring modes.
///
/// The opposing team gains the question's points if judged correct, or loses
/// the question's points if judged wrong / nobody.
class BounceBackHelper implements HelperStrategy {
  const BounceBackHelper();

  @override
  HelperId get id => HelperId.bounceBack;

  @override
  ActiveQuestion apply({
    required ActiveQuestion activeQuestion,
    required Round round,
    required GameConfig config,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    return activeQuestion.copyWith(
      answeringTeam: activeQuestion.askingTeam.other,
      isBouncedBack: true,
      activeHelpers: [...activeQuestion.activeHelpers, id],
    );
  }
}
