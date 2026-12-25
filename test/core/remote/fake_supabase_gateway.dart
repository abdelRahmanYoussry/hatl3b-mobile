import 'dart:async';

import 'package:hatl3ab/core/remote/realtime_signal.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';

/// In-memory [SupabaseGateway] for repo tests. Records every call in [calls]
/// and throws [nextError] (once) from the next call when it is set.
class FakeSupabaseGateway implements SupabaseGateway {
  String? userId;
  String? email;
  final Map<String, Map<String, dynamic>> profiles = {};

  /// Rows returned by [select], by table name (filtered by `eq`).
  final Map<String, List<Map<String, dynamic>>> tables = {};

  /// Objects [signedStorageUrls] can sign, as `bucket/path`.
  final Set<String> storageObjects = {};
  final Map<String, dynamic> rpcResults = {};
  final List<String> calls = [];
  Object? nextError;
  Object? signUpError;

  /// Thrown by every [signedStorageUrls] while it is set.
  Object? signError;
  Map<String, dynamic>? lastSignUpData;
  Map<String, dynamic>? lastRpcParams;

  void _call(String name) {
    calls.add(name);
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  String? get currentUserId => userId;

  @override
  String? get currentUserEmail => email;

  @override
  Future<String> signUp({required String email, required String password, required Map<String, dynamic> data}) async {
    _call('signUp');
    final error = signUpError;
    if (error != null) throw error;
    lastSignUpData = data;
    userId = 'new-user';
    this.email = email;
    profiles[userId!] = {'id': userId, ...data, 'role': 'user'};
    return userId!;
  }

  @override
  Future<String> signIn({required String email, required String password}) async {
    _call('signIn');
    userId = profiles.keys.first;
    this.email = email;
    return userId!;
  }

  @override
  Future<void> signOut() async {
    _call('signOut');
    userId = null;
    email = null;
  }

  @override
  Future<void> sendPasswordResetCode(String email) async => _call('sendPasswordResetCode');

  @override
  Future<void> verifyPasswordResetCode({required String email, required String code}) async {
    _call('verifyPasswordResetCode');
    userId = profiles.keys.first;
  }

  @override
  Future<void> updatePassword(String password) async => _call('updatePassword');

  @override
  Future<dynamic> rpc(String function, {Map<String, dynamic>? params}) async {
    _call('rpc:$function');
    lastRpcParams = params;
    return rpcResults[function];
  }

  @override
  Future<Map<String, dynamic>?> selectOne(
    String table, {
    required String columns,
    required Map<String, Object> eq,
  }) async {
    _call('select:$table');
    return profiles[eq['id']];
  }

  @override
  Future<void> update(String table, Map<String, dynamic> values, {required Map<String, Object> eq}) async {
    _call('update:$table');
    profiles[eq['id']]?.addAll(values);
  }

  /// Results of [invokeFunction] by function name (default `{'ok': true}`).
  final Map<String, dynamic> functionResults = {};
  Map<String, dynamic>? lastFunctionBody;

  @override
  Future<dynamic> invokeFunction(String name, {Map<String, dynamic>? body}) async {
    _call('function:$name');
    lastFunctionBody = body;
    return functionResults[name] ?? {'ok': true};
  }

  @override
  Future<List<Map<String, dynamic>>> select(
    String table, {
    required String columns,
    Map<String, Object> eq = const {},
  }) async {
    _call('select:$table');
    return [
      for (final row in tables[table] ?? const <Map<String, dynamic>>[])
        if (eq.entries.every((e) => row[e.key] == e.value)) row,
    ];
  }

  @override
  String publicStorageUrl(String bucket, String path) => 'https://storage.test/public/$bucket/$path';

  @override
  Future<Map<String, String>> signedStorageUrls(
    String bucket,
    List<String> paths, {
    required Duration expiresIn,
  }) async {
    _call('sign:$bucket');
    if (signError case final error?) throw error;
    return {
      for (final path in paths)
        if (storageObjects.contains('$bucket/$path'))
          path: 'https://storage.test/signed/$bucket/$path?ttl=${expiresIn.inSeconds}',
    };
  }

  /// Open [broadcastChannel] streams by topic; tests push signals into them.
  final Map<String, StreamController<RealtimeSignal>> channels = {};

  /// The broadcast event each topic listens to.
  final Map<String, String> channelEvents = {};

  @override
  Stream<RealtimeSignal> broadcastChannel(String topic, {required String event}) {
    calls.add('channel:$topic');
    channelEvents[topic] = event;
    final controller = StreamController<RealtimeSignal>();
    controller.onCancel = () {
      channels.remove(topic);
      return controller.close();
    };
    channels[topic] = controller;
    return controller.stream;
  }
}
