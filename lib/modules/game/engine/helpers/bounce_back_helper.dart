import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';
import 'helper_strategy.dart';

/// Transfers the active question to the opposing team.
///
/// The opposing team gains the question's points if awarded, or loses them
/// when the host picks "nobody" (spec v0.3, section 5).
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
