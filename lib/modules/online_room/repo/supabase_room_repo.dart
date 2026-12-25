import 'package:dartz/dartz.dart';

import '../../../core/config/game_config.dart';
import '../../../core/config/wait_rules.dart';
import '../../../core/remote/failure.dart';
import '../../../core/remote/realtime_signal.dart';
import '../../../core/remote/supabase_call.dart';
import '../../../core/remote/supabase_gateway.dart';
import '../../../core/utils/data_utils.dart';
import '../../../core/utils/logger.dart';
import '../../content/models/preview_question.dart';
import '../../content/repo/supabase_catalog_repo.dart';
import '../../game/models/online_game.dart';
import '../models/room.dart';
import '../models/room_game.dart';
import '../models/room_requests.dart';
import '../models/room_signal.dart';
import 'room_repo.dart';

/// [RoomRepo] backed by the room RPCs (Migrations 0016, 0018, 0023 and 0024) and the
/// private Realtime channel `room:<code>`.
class SupabaseRoomRepo implements RoomRepo {
  SupabaseRoomRepo({required this.gateway, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final SupabaseGateway gateway;
  final DateTime Function() _clock;

  /// The server's broadcast event (`private.room_notify`).
  static const broadcastEvent = 'room_changed';

  static String topicOf(String code) => 'room:$code';

  /// Signed URLs only need to last for one question.
  static const Duration mediaUrlLifetime = Duration(hours: 1);

  /// Signed URLs already fetched, by media path. A path is signed once it is
  /// readable (question media when the cell opens, answer media after the
  /// reveal); paths the server refused are asked again on the next state.
  final Map<String, String> _signed = {};

  // ---------- lobby ----------

  @override
  Future<Either<Failure, Room>> createRoom(CreateRoomRequest request) => _room('create_room', request.toParams());

  @override
  Future<Either<Failure, Room>> updateRoom(String roomId, UpdateRoomRequest request) =>
      _room('update_room', {'p_room_id': roomId, ...request.toParams()});

  @override
  Future<Either<Failure, Room>> joinRoom(String code) =>
      _room('join_room', {'p_code': normalizeDigits(code).replaceAll(RegExp('[^0-9]'), '')});

  @override
  Future<Either<Failure, List<Room>>> getMyRooms() {
    return supabaseCall(() async => validateJsonList(await gateway.rpc('get_my_rooms'), Room.fromJson));
  }

  @override
  Future<Either<Failure, Room>> heartbeat(String roomId) => _room('room_heartbeat', {'p_room_id': roomId});

  @override
  Future<Either<Failure, Room>> getRoom(String roomId) => _room('get_room', {'p_room_id': roomId});

  @override
  Future<Either<Failure, Room>> setMemberTeam(String roomId, String userId, TeamSide team) =>
      _room('set_member_team', {'p_room_id': roomId, 'p_user_id': userId, 'p_team': teamSideToBackend(team)});

  @override
  Future<Either<Failure, Room>> pickTeam(String roomId, TeamSide team) =>
      _room('pick_team', {'p_room_id': roomId, 'p_team': teamSideToBackend(team)});

  @override
  Future<Either<Failure, Room>> swapMembers(String roomId, String userId1, String userId2) =>
      _room('swap_members', {'p_room_id': roomId, 'p_user1': userId1, 'p_user2': userId2});

  @override
  Future<Either<Failure, Room>> shuffleTeams(String roomId) => _room('shuffle_teams', {'p_room_id': roomId});

  @override
  Future<Either<Failure, Unit>> leaveRoom(String roomId) {
    return supabaseCall(() async {
      await gateway.rpc('leave_room', params: {'p_room_id': roomId});
      return unit;
    });
  }

  @override
  Future<Either<Failure, Room>> startRoom(String roomId) => _room('start_room', {'p_room_id': roomId});

  @override
  Future<Either<Failure, Room>> resumeRoom(String roomId) => _room('resume_room', {'p_room_id': roomId});

  @override
  Future<Either<Failure, String>> continueOffline(String roomId) {
    return supabaseCall(() async {
      final payload = validateMap(await gateway.rpc('continue_offline', params: {'p_room_id': roomId}));
      return validateString(validateMap(payload['game'])['id']);
    });
  }

  @override
  Future<Either<Failure, Room>> replayRoom(String roomId) => _room('replay_room', {'p_room_id': roomId});

  // ---------- play ----------

  @override
  Future<Either<Failure, RoomGame>> getRoomGame(String roomId) => _game('get_room_game', {'p_room_id': roomId});

  @override
  Future<Either<Failure, RoomGame>> pickCell(String roomId, int slot) =>
      _game('pick_cell', {'p_room_id': roomId, 'p_slot': slot});

  @override
  Future<Either<Failure, RoomGame>> returnToBoard(String roomId) => _game('return_to_board', {'p_room_id': roomId});

  @override
  Future<Either<Failure, RoomGame>> useHelper(String roomId, HelperId helper, {String? targetUserId}) =>
      _game('use_room_helper', {'p_room_id': roomId, 'p_helper': helper.name, 'p_target_user': targetUserId});

  @override
  Future<Either<Failure, RoomGame>> openCallFriend(String roomId, {bool open = true}) =>
      _game('open_call_friend', {'p_room_id': roomId, 'p_open': open});

  @override
  Future<Either<Failure, RoomGame>> endCallFriend(String roomId) => _game('end_call_friend', {'p_room_id': roomId});

  @override
  Future<Either<Failure, RoomGame>> revealAnswer(String roomId, {bool shown = true}) =>
      _game('reveal_answer', {'p_room_id': roomId, 'p_shown': shown});

  @override
  Future<Either<Failure, RoomGame>> judge(String roomId, TeamSide? winner) =>
      _game('judge', {'p_room_id': roomId, 'p_answered_by': winner == null ? 'nobody' : teamSideToBackend(winner)});

  @override
  Future<Either<Failure, RoomGame>> adjustScore(String roomId, TeamSide team, int steps) =>
      _game('adjust_room_score', {'p_room_id': roomId, 'p_team': teamSideToBackend(team), 'p_steps': steps});

  @override
  Future<Either<Failure, RoomGame>> finishRoom(String roomId) => _game('finish_room', {'p_room_id': roomId});

  // ---------- live ----------

  @override
  Stream<RoomSignal> watch(String code) {
    return gateway
        .broadcastChannel(topicOf(code), event: broadcastEvent)
        .map(
          (signal) => switch (signal) {
            RealtimeSubscribed() => const RoomOnline(),
            RealtimeDisconnected() => const RoomOffline(),
            RealtimeBroadcast(:final payload) => RoomChanged(RoomEvent.fromName(payload['event'])),
          },
        );
  }

  // ---------- helpers ----------

  Future<Either<Failure, Room>> _room(String function, Map<String, dynamic> params) {
    return supabaseCall(() async => Room.fromJson(validateMap(await gateway.rpc(function, params: params))));
  }

  Future<Either<Failure, RoomGame>> _game(String function, Map<String, dynamic> params) {
    return supabaseCall(() async {
      final json = validateMap(await gateway.rpc(function, params: params));
      final receivedAt = _clock();
      final media = await _signMedia(json);
      return RoomGame.fromJson(
        json,
        categoryImageUrl: (path) => gateway.publicStorageUrl(SupabaseCatalogRepo.categoryImagesBucket, path),
        mediaUrls: media.urls,
        mediaPending: media.pending,
        receivedAt: receivedAt,
      );
    });
  }

  /// Signs the media of the open question (and of the answer once revealed).
  /// `pending` when the links did not come: the question itself must not wait
  /// for its picture.
  Future<({Map<String, String> urls, bool pending})> _signMedia(Map<String, dynamic> json) async {
    final active = validateMap(json['active']);
    final paths = {...mediaPathsOf(validateMap(active['question'])), ...mediaPathsOf(validateMap(active['reveal']))};
    final missing = [
      for (final p in paths)
        if (!_signed.containsKey(p)) p,
    ];
    var pending = false;
    if (missing.isNotEmpty) {
      try {
        _signed.addAll(
          await gateway
              .signedStorageUrls(SupabaseCatalogRepo.questionMediaBucket, missing, expiresIn: mediaUrlLifetime)
              .timeout(WaitRules.mediaLinkGiveUpAfter),
        );
      } catch (e) {
        logger('signRoomMedia', e);
        pending = true;
      }
    }
    return (
      urls: {
        for (final p in paths)
          if (_signed[p] case final url?) p: url,
      },
      pending: pending,
    );
  }
}
