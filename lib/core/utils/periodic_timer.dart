import 'dart:async';

/// Starts a repeating timer (`Timer.periodic` in the app, a fake in tests).
typedef PeriodicTimerFactory = Timer Function(Duration every, void Function(Timer timer) tick);
