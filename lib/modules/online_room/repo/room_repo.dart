import 'package:dartz/dartz.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import '../models/room_requests.dart';
import '../models/room_signal.dart';

/// Online rooms: the lobby, the game itself and the live updates.
///
/// The server is the referee: every move is an RPC that checks the rules and
/// returns the new state. [watch] only says *when* to fetch it again.
///
/// Typical screen flow:
/// 1. [createRoom] / [joinRoom], then [watch] the room's code.
/// 2. On every [RoomSignal] except `RoomOffline`, fetch: [getRoom] in the
///    lobby, [getRoomGame] once the room is playing.
/// 3. Call [heartbeat] about every 10 seconds while the room is open (this is
///    what "connected" means, and it hands the owner/captain role over).
abstract interface class RoomRepo {
  // ---------- lobby ----------

  /// Creates a room (no game is used until [startRoom]). The owner joins
  /// [CreateRoomRequest.ownerTeam] as its captain.
  Future<Either<Failure, Room>> createRoom(CreateRoomRequest request);

  /// Joins by code (`HT-4821`), also after the start, up to 12 players.
  Future<Either<Failure, Room>> joinRoom(String code, TeamSide team);

  /// "I'm here". Returns the room.
  Future<Either<Failure, Room>> heartbeat(String roomId);

  Future<Either<Failure, Room>> getRoom(String roomId);

  /// Owner only: moves a player to [team].
  Future<Either<Failure, Room>> setMemberTeam(String roomId, String userId, TeamSide team);

  /// Owner only: makes [userId] their team's captain.
  Future<Either<Failure, Room>> setCaptain(String roomId, String userId);

  Future<Either<Failure, Unit>> leaveRoom(String roomId);

  /// Owner only: uses one game from the owner's balance and starts.
  Future<Either<Failure, Room>> startRoom(String roomId);

  // ---------- play ----------

  Future<Either<Failure, RoomGame>> getRoomGame(String roomId);

  /// Captain of the team whose turn it is: opens a cell.
  Future<Either<Failure, RoomGame>> pickCell(String roomId, int slot);

  /// Captain of the team whose turn it is. [targetUserId] is the player to
  /// bench (for [HelperId.benchPlayer] only).
  Future<Either<Failure, RoomGame>> useHelper(String roomId, HelperId helper, {String? targetUserId});

  /// Any player of a team that may answer; the first send is final.
  Future<Either<Failure, RoomGame>> submitAnswer(String roomId, List<String> answers);

  /// Asks the server to reveal when the timer is over (call it when the local
  /// countdown reaches zero).
  Future<Either<Failure, RoomGame>> revealIfDue(String roomId);

  /// Owner only, after the reveal: [winner] gets the points; `null` = nobody.
  Future<Either<Failure, RoomGame>> judge(String roomId, TeamSide? winner);

  /// Owner only: adds [steps] × the score step (negative to remove).
  Future<Either<Failure, RoomGame>> adjustScore(String roomId, TeamSide team, int steps);

  /// Owner only: ends the game now.
  Future<Either<Failure, RoomGame>> finishRoom(String roomId);

  // ---------- live ----------

  /// Live signals of the room [code]. Cancel the subscription to stop.
  Stream<RoomSignal> watch(String code);
}
