import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';
import 'helper_strategy.dart';

/// Opens the `callFriend` countdown panel and pauses the main question timer.
class CallFriendHelper implements HelperStrategy {
  const CallFriendHelper();

  @override
  HelperId get id => HelperId.callFriend;

  @override
  ActiveQuestion apply({
    required ActiveQuestion activeQuestion,
    required Round round,
    required GameConfig config,
    HelperActivationInput input = const HelperActivationInput(),
  }) {
    return activeQuestion.copyWith(
      isTimerPaused: true,
      callFriendRemainingSeconds: config.callFriendSeconds,
      activeHelpers: [...activeQuestion.activeHelpers, id],
    );
  }
}
