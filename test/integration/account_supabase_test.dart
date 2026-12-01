// Runs SupabaseAccountRepo against a LOCAL Supabase (Docker), end to end.
//
// Skipped unless built with the local env file:
//   flutter test test/integration --dart-define-from-file=env/local.json
// env/local.json (git-ignored): SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY, MAILPIT_URL
// from `npx supabase status` in hatl3ab-BackEnd. Never point it at the cloud:
// it creates and deletes real users and reads the reset code from Mailpit.
@Tags(['supabase'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_config.dart';
import 'package:hatl3ab/core/remote/supabase_gateway.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:supabase/supabase.dart';

const _mailpitUrl = String.fromEnvironment('MAILPIT_URL');

bool get _isLocal =>
    SupabaseConfig.isConfigured &&
    (SupabaseConfig.url.contains('127.0.0.1') || SupabaseConfig.url.contains('localhost')) &&
    _mailpitUrl.isNotEmpty;

T valueOf<T>(Either<Failure, T> result) =>
    result.fold((f) => throw StateError('expected Right, got $f (${f.message})'), (v) => v);

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

/// Reads the newest 6-digit code sent to [email] from Mailpit.
Future<String> _latestCode(String email) async {
  final http = HttpClient();
  try {
    Future<Map<String, dynamic>> getJson(String path) async {
      final res = await (await http.getUrl(Uri.parse('$_mailpitUrl$path'))).close();
      return jsonDecode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
    }

    final search = await getJson('/api/v1/search?query=${Uri.encodeQueryComponent('to:$email')}');
    final id = (search['messages'] as List).first['ID'];
    final message = await getJson('/api/v1/message/$id');
    return RegExp(r'\b(\d{6})\b').firstMatch('${message['Text']}')!.group(1)!;
  } finally {
    http.close();
  }
}

void main() {
  test('sign up, sign in, reset password with the emailed code, rename and delete', () async {
    final client = SupabaseClient(
      SupabaseConfig.url,
      SupabaseConfig.publishableKey,
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    final repo = SupabaseAccountRepo(gateway: SupabaseClientGateway(client));
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final email = 'it_$stamp@example.com';
    final phone = '10${stamp.toString().substring(5)}';

    final request = SignUpRequest(
      firstName: 'Test',
      lastName: 'User',
      email: email,
      password: 'firstpass1',
      countryCode: '+20',
      phone: '0$phone',
      birthDate: DateTime(1999, 1, 2),
      termsAccepted: true,
    );

    // Sign up -> signed in with a profile.
    final profile = valueOf(await repo.signUp(request));
    expect(profile.email, email);
    expect(profile.phone, phone);
    expect(profile.birthDate, DateTime(1999, 1, 2));

    // The same phone (any format) is now taken.
    expect(valueOf(await repo.isPhoneAvailable(countryCode: '20', phone: '0$phone')), isFalse);
    expect(errorOf(await repo.signUp(request)), BackendError.phoneTaken);

    // Wrong password, then right password.
    valueOf(await repo.signOut());
    expect(errorOf(await repo.signIn(email: email, password: 'wrongpass1')), BackendError.invalidCredentials);
    valueOf(await repo.signIn(email: email, password: 'firstpass1'));
    valueOf(await repo.signOut());

    // Forgot password with the 6-digit code from the email.
    valueOf(await repo.sendPasswordResetCode(email));
    final code = await _latestCode(email);
    expect(errorOf(await repo.resetPassword(email: email, code: '000000', newPassword: 'secondpass2')),
        BackendError.invalidResetCode);
    valueOf(await repo.resetPassword(email: email, code: code, newPassword: 'secondpass2'));
    valueOf(await repo.signOut());
    valueOf(await repo.signIn(email: email, password: 'secondpass2'));

    // Only the names can change.
    final renamed = valueOf(await repo.updateName(firstName: 'Renamed', lastName: 'User'));
    expect(renamed.firstName, 'Renamed');
    expect(renamed.phone, phone);

    // Delete the account; signing in again fails.
    valueOf(await repo.deleteAccount());
    expect(valueOf(await repo.getCurrentProfile()), isNull);
    expect(errorOf(await repo.signIn(email: email, password: 'secondpass2')), BackendError.invalidCredentials);

    await client.dispose();
  }, skip: _isLocal ? false : 'needs a local Supabase: --dart-define-from-file=env/local.json');
}
