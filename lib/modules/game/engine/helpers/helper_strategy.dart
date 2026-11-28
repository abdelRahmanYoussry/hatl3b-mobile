import '../../../../core/config/game_config.dart';
import '../../models/game_models.dart';

/// Optional arguments supplied when activating a helper.
class HelperActivationInput {
  const HelperActivationInput({this.targetPlayerName});

  /// Selected opposing player name for `benchPlayer`.
  final String? targetPlayerName;
}

/// Strategy contract for a single in-game helper.
///
/// Adding or removing a helper requires one implementation of this interface,
/// its ARB strings, and its entry in `GameConfig.availableHelpers`.
abstract interface class HelperStrategy {
  HelperId get id;

  /// Applies this helper's effect to [activeQuestion] and returns the updated state.
  ActiveQuestion apply({
    required ActiveQuestion activeQuestion,
    required Round round,
    required GameConfig config,
    HelperActivationInput input = const HelperActivationInput(),
  });
}
