import 'package:dartz/dartz.dart';

import '../../../core/config/game_config.dart';
import '../../../core/remote/failure.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import '../models/room_requests.dart';
import '../models/room_signal.dart';

/// Online rooms: the lobby, the game itself and the live updates.
///
/// Every player sees the same screens, and only the room owner's moves are
/// accepted. The server checks the rules and returns the new state; [watch]
/// only says *when* to fetch it again.
///
/// Typical screen flow:
/// 1. [createRoom] / [joinRoom], then [watch] the room's code.
/// 2. On every [RoomSignal] except `RoomOffline`, fetch: [getRoom] in the
///    lobby, [getRoomGame] once the room is playing.
/// 3. Call [heartbeat] about every 10 seconds while the room is open (this is
///    what "connected" means: the game pauses when the owner's stops).
abstract interface class RoomRepo {
  // ---------- lobby ----------

  /// Creates a room (no game is used until [startRoom]). The owner is in
  /// team 1.
  Future<Either<Failure, Room>> createRoom(CreateRoomRequest request);

  /// Owner only, in the lobby: names the teams, picks their helpers.
  Future<Either<Failure, Room>> updateRoom(String roomId, UpdateRoomRequest request);

  /// Joins by the 6-digit code, also after the start, up to 12 players. A new
  /// player has no team until [pickTeam]. Also how anyone comes back.
  Future<Either<Failure, Room>> joinRoom(String code);

  /// The open rooms this player is in, newest first: to come back to.
  Future<Either<Failure, List<Room>>> getMyRooms();

  /// "I'm here". Returns the room. A paused game stays paused ([resumeRoom]).
  Future<Either<Failure, Room>> heartbeat(String roomId);

  Future<Either<Failure, Room>> getRoom(String roomId);

  /// Owner only: moves a player to [team].
  Future<Either<Failure, Room>> setMemberTeam(String roomId, String userId, TeamSide team);

  /// Takes a free seat in [team]. Free to switch in the lobby; in a running
  /// game only for a newcomer with no team yet.
  Future<Either<Failure, Room>> pickTeam(String roomId, TeamSide team);

  /// Owner only: swaps two players of different teams.
  Future<Either<Failure, Room>> swapMembers(String roomId, String userId1, String userId2);

  /// Owner only, in the lobby: splits everyone at random into two teams.
  Future<Either<Failure, Room>> shuffleTeams(String roomId);

  /// A player leaves. The owner leaving closes a lobby (nothing charged) or
  /// pauses a running game.
  Future<Either<Failure, Unit>> leaveRoom(String roomId);

  /// Owner only: uses one game from the owner's balance and starts.
  Future<Either<Failure, Room>> startRoom(String roomId);

  /// Owner only: «كمّل الجيم» after a pause, once each team has a connected
  /// player.
  Future<Either<Failure, Room>> resumeRoom(String roomId);

  /// Owner only: «كمّلها أوفلاين». The room is over for everyone and its game
  /// becomes a normal one on the owner's account. Returns the game's id.
  Future<Either<Failure, String>> continueOffline(String roomId);

  /// Owner only, after the end: "play again". Back to the lobby with the same
  /// players and setup; [startRoom] then uses a paid game.
  Future<Either<Failure, Room>> replayRoom(String roomId);

  // ---------- play ----------

  Future<Either<Failure, RoomGame>> getRoomGame(String roomId);

  /// Owner only: opens a cell for the team whose turn it is.
  Future<Either<Failure, RoomGame>> pickCell(String roomId, int slot);

  /// Owner only, before the reveal: leaves the open question unjudged.
  Future<Either<Failure, RoomGame>> returnToBoard(String roomId);

  /// Owner only, for the team whose turn it is. [targetUserId] is the player
  /// to bench (for [HelperId.benchPlayer] only).
  Future<Either<Failure, RoomGame>> useHelper(String roomId, HelperId helper, {String? targetUserId});

  /// Owner only: the «كلّم صاحبك» card is open ([open]) or closed, before
  /// «ابدأ», so the other phones show it too. Uses nothing.
  Future<Either<Failure, RoomGame>> openCallFriend(String roomId, {bool open = true});

  /// Owner only: ends the friend call before its time.
  Future<Either<Failure, RoomGame>> endCallFriend(String roomId);

  /// Owner only: shows the answer to everyone. [shown] = false goes back to
  /// the question, once revealed.
  Future<Either<Failure, RoomGame>> revealAnswer(String roomId, {bool shown = true});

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
