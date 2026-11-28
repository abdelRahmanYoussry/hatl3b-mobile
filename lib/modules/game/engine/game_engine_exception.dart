/// Thrown by `GameEngine` when a caller violates a game rule or invariant.
class GameEngineException implements Exception {
  const GameEngineException(this.message);

  final String message;

  @override
  String toString() => 'GameEngineException: $message';
}
