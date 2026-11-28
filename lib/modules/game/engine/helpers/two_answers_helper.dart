import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';
import 'helper_strategy.dart';

/// Grants the active team two answer attempts (displayed as a banner; host judges).
class TwoAnswersHelper implements HelperStrategy {
  const TwoAnswersHelper();

  @override
  HelperId get id => HelperId.twoAnswers;

  @override
  ActiveQuestion apply({
    required ActiveQuestion activeQuestion,
    required Round round,
    required GameConfig config,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    return activeQuestion.copyWith(
      activeHelpers: [...activeQuestion.activeHelpers, id],
    );
  }
}
