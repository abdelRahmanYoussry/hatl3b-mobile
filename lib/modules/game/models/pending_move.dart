import 'package:equatable/equatable.dart';

/// The moves of an online room that wait for the server.
enum MoveKind {
  start,
  seat,
  member,
  shuffle,
  resume,
  offline,
  replay,
  cell,
  backToBoard,
  helper,
  callCard,
  endCall,
  reveal,
  backToQuestion,
  judge,
  finish,
  leave,
}

/// A move on its way to the server: its button shows it, and no other starts
/// until the answer. [on] tells which one of many: a cell's slot, a helper, a
/// team, a player.
class PendingMove extends Equatable {
  const PendingMove(this.kind, [this.on]);

  final MoveKind kind;
  final Object? on;

  @override
  List<Object?> get props => [kind, on];
}
