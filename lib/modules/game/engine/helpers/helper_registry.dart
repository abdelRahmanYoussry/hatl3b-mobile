import '../../../../core/config/game_config.dart';
import '../game_engine_exception.dart';
import 'bench_player_helper.dart';
import 'bounce_back_helper.dart';
import 'call_friend_helper.dart';
import 'helper_strategy.dart';
import 'two_answers_helper.dart';

/// Registry mapping each [HelperId] to its [HelperStrategy] implementation.
class HelperRegistry {
  HelperRegistry(Iterable<HelperStrategy> strategies)
      : _strategies = Map.unmodifiable({
          for (final s in strategies) s.id: s,
        });

  factory HelperRegistry.defaults() => HelperRegistry(const [
        CallFriendHelper(),
        TwoAnswersHelper(),
        BenchPlayerHelper(),
        BounceBackHelper(),
      ]);

  final Map<HelperId, HelperStrategy> _strategies;

  bool contains(HelperId id) => _strategies.containsKey(id);

  HelperStrategy strategyFor(HelperId id) {
    final strategy = _strategies[id];
    if (strategy == null) {
      throw GameEngineException('No HelperStrategy registered for $id.');
    }
    return strategy;
  }
}
