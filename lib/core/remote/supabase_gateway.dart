import 'dart:async';

import 'package:supabase/supabase.dart';

import 'realtime_signal.dart';

/// The only gateway to Supabase, like [ApiHelper] is for REST. Repos depend on
/// the abstract [SupabaseGateway] so it can be faked in tests.
///
/// Methods return decoded JSON or throw the Supabase client's exceptions;
/// repos wrap their body in `supabaseCall`, which turns them into a `Failure`.
/// The session token is attached by the Supabase client itself.
abstract class SupabaseGateway {
  /// Signed-in user id, or `null` when signed out.
  String? get currentUserId;

  /// Signed-in user email, or `null` when signed out.
  String? get currentUserEmail;

  /// Creates the auth user; [data] becomes the user metadata the sign-up
  /// trigger reads. Returns the new user id.
  Future<String> signUp({required String email, required String password, required Map<String, dynamic> data});

  /// Returns the signed-in user id.
  Future<String> signIn({required String email, required String password});

  Future<void> signOut();

  /// Emails the 6-digit password reset code.
  Future<void> sendPasswordResetCode(String email);

  /// Checks the reset code; on success the user is signed in.
  Future<void> verifyPasswordResetCode({required String email, required String code});

  /// Changes the signed-in user's password.
  Future<void> updatePassword(String password);

  /// Calls a Postgres function (`supabase.rpc`).
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params});

  /// `select [columns] from [table] where <eq>`; at most one row, or `null`.
  Future<Map<String, dynamic>?> selectOne(String table, {required String columns, required Map<String, Object> eq});

  /// `select [columns] from [table] where <eq>` (all matching rows).
  Future<List<Map<String, dynamic>>> select(String table, {required String columns, Map<String, Object> eq = const {}});

  /// `update [table] set [values] where <eq>`.
  Future<void> update(String table, Map<String, dynamic> values, {required Map<String, Object> eq});

  /// Calls an edge function with POST and returns its decoded body.
  Future<dynamic> invokeFunction(String name, {Map<String, dynamic>? body});

  /// URL of an object in a public bucket (no request is made).
  String publicStorageUrl(String bucket, String path);

  /// Temporary URLs for objects in a private bucket, keyed by path.
  /// Paths the caller may not read are left out.
  Future<Map<String, String>> signedStorageUrls(String bucket, List<String> paths, {required Duration expiresIn});

  /// Listens to the broadcast [event] on the private Realtime channel [topic]
  /// (RLS decides who may join). Emits [RealtimeSubscribed] on every
  /// (re)connect, [RealtimeDisconnected] when it drops, and a
  /// [RealtimeBroadcast] per message. Cancelling the subscription leaves the
  /// channel. The stream never errors.
  Stream<RealtimeSignal> broadcastChannel(String topic, {required String event});
}

class SupabaseClientGateway implements SupabaseGateway {
  SupabaseClientGateway(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  String? get currentUserId => _auth.currentUser?.id;

  @override
  String? get currentUserEmail => _auth.currentUser?.email;

  @override
  Future<String> signUp({
    required String email,
    required String password,
    required Map<String, dynamic> data,
  }) async {
    final res = await _auth.signUp(email: email, password: password, data: data);
    return res.user?.id ?? '';
  }

  @override
  Future<String> signIn({required String email, required String password}) async {
    final res = await _auth.signInWithPassword(email: email, password: password);
    return res.user?.id ?? '';
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> sendPasswordResetCode(String email) => _auth.resetPasswordForEmail(email);

  @override
  Future<void> verifyPasswordResetCode({required String email, required String code}) =>
      _auth.verifyOTP(type: OtpType.recovery, email: email, token: code);

  @override
  Future<void> updatePassword(String password) => _auth.updateUser(UserAttributes(password: password));

  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) => _client.rpc(function, params: params);

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    required Map<String, Object> eq,
  }) async {
    PostgrestFilterBuilder<List<Map<String, dynamic>>> query = _client.from(table).select(columns);
    eq.forEach((column, value) => query = query.eq(column, value));
    return query.maybeSingle();
  }

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object> eq = const {},
  }) async {
    PostgrestFilterBuilder<List<Map<String, dynamic>>> query = _client.from(table).select(columns);
    eq.forEach((column, value) => query = query.eq(column, value));
    return query;
  }

  @override
  Future<void> update(String table, Map<String, dynamic> values, {required Map<String, Object> eq}) async {
    PostgrestFilterBuilder<dynamic> query = _client.from(table).update(values);
    eq.forEach((column, value) => query = query.eq(column, value));
    await query;
  }

  @override
  Future<dynamic> invokeFunction(String name, {Map<String, dynamic>? body}) async {
    final res = await _client.functions.invoke(name, body: body, method: HttpMethod.post);
    return res.data;
  }

  @override
  String publicStorageUrl(String bucket, String path) => _client.storage.from(bucket).getPublicUrl(path);

  @override
  Future<Map<String, String>> signedStorageUrls(
    String bucket,
    List<String> paths, {
    required Duration expiresIn,
  }) async {
    if (paths.isEmpty) return const {};
    final results = await _client.storage.from(bucket).createSignedUrlsResult(paths, expiresIn.inSeconds);
    return {
      for (final result in results)
        if (result is SignedUrlSuccess) result.path: result.signedUrl,
    };
  }

  @override
  Stream<RealtimeSignal> broadcastChannel(String topic, {required String event}) {
    RealtimeChannel? channel;
    late final StreamController<RealtimeSignal> controller;
    controller = StreamController<RealtimeSignal>(
      onListen: () {
        channel = _client
            .channel(topic, opts: const RealtimeChannelConfig(private: true))
            .onBroadcast(
              event: event,
              // The client hands over the whole message ({type, event,
              // payload}); the sender's data is its `payload`.
              callback: (message) => controller.add(RealtimeBroadcast(
                message['payload'] is Map ? Map<String, dynamic>.from(message['payload'] as Map) : const {},
              )),
            )
            .subscribe((status, _) {
          if (controller.isClosed) return;
          controller.add(
            status == RealtimeSubscribeStatus.subscribed ? const RealtimeSubscribed() : const RealtimeDisconnected(),
          );
        });
      },
      onCancel: () async {
        final current = channel;
        channel = null;
        if (current != null) await _client.removeChannel(current);
        await controller.close();
      },
    );
    return controller.stream;
  }
}
