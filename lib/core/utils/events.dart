import 'package:event_bus/event_bus.dart';

/// App-wide events between modules that don't know each other.
final EventBus eventBus = EventBus();

/// Fired on 401 or manual logout. `main.dart` listens and resets navigation.
class UserLoggedOutEvent {}
