import 'package:supabase/supabase.dart';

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

  /// `update [table] set [values] where <eq>`.
  Future<void> update(String table, Map<String, dynamic> values, {required Map<String, Object> eq});

  /// Calls an edge function with POST and returns its decoded body.
  Future<dynamic> invokeFunction(String name, {Map<String, dynamic>? body});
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
}
