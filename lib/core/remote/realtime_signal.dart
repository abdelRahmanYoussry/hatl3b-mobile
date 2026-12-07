/// What a private Realtime broadcast channel reports (see
/// `SupabaseGateway.broadcastChannel`).
sealed class RealtimeSignal {
  const RealtimeSignal();
}

/// The channel is (re)connected. Messages sent while it was down are lost,
/// so the listener should fetch the current state now.
class RealtimeSubscribed extends RealtimeSignal {
  const RealtimeSubscribed();
}

/// The channel dropped (network, timeout or refused). The client retries by
/// itself and reports [RealtimeSubscribed] when it is back.
class RealtimeDisconnected extends RealtimeSignal {
  const RealtimeDisconnected();
}

/// One broadcast message.
class RealtimeBroadcast extends RealtimeSignal {
  const RealtimeBroadcast(this.payload);

  final Map<String, dynamic> payload;
}
