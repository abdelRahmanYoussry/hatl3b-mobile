import '../../../core/utils/data_utils.dart';

/// What happened in a room, from the server's `room_changed` broadcast.
enum RoomEvent {
  // lobby
  joined,
  members,
  setup,
  started,
  closed,
  // play
  question,
  helper,
  board,
  revealed,
  judged,
  score,
  paused,
  resumed,
  finished,
  replay,

  /// The owner took the game to their own phone.
  offline,

  /// An event this app version does not know: refetch anyway.
  other;

  static RoomEvent fromName(dynamic value) {
    final name = validateString(value);
    return values.firstWhere((e) => e.name == name && e != other, orElse: () => other);
  }
}

/// What `RoomRepo.watch` reports. Every signal except [RoomOffline] means
/// "fetch the state now" (`getRoom` in the lobby, `getRoomGame` in play):
/// broadcasts carry no data, and some may be missed around a reconnect.
sealed class RoomSignal {
  const RoomSignal();
}

/// Listening (again). Fetch the state: anything sent while offline is lost.
class RoomOnline extends RoomSignal {
  const RoomOnline();
}

/// The channel dropped; it reconnects by itself. Keep the heartbeat going.
class RoomOffline extends RoomSignal {
  const RoomOffline();
}

class RoomChanged extends RoomSignal {
  const RoomChanged(this.event);

  final RoomEvent event;

  @override
  bool operator ==(Object other) => other is RoomChanged && other.event == event;

  @override
  int get hashCode => event.hashCode;

  @override
  String toString() => 'RoomChanged($event)';
}
