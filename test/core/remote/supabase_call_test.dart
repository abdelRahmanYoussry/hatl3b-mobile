import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/remote/supabase_call.dart';
import 'package:hatl3ab/core/utils/events.dart';
import 'package:supabase/supabase.dart';

BackendError? errorOf(Failure f) => f is BackendFailure ? f.error : null;

void main() {
  group('BackendError.fromCode', () {
    test('every enum code maps back to itself', () {
      for (final e in BackendError.values.where((e) => e != BackendError.other)) {
        expect(BackendError.fromCode(e.code), e, reason: e.code);
      }
    });

    test('aliases and unknown codes', () {
      expect(BackendError.fromCode('user_already_exists'), BackendError.emailTaken);
      expect(BackendError.fromCode('over_request_rate_limit'), BackendError.rateLimited);
      expect(BackendError.fromCode('something_new'), BackendError.other);
      expect(BackendError.fromCode(null), BackendError.other);
      expect(BackendError.fromCode(''), BackendError.other);
    });
  });

  group('mapSupabaseError: RPC errors (private.fail)', () {
    test('P0001 with a known code becomes BackendFailure', () {
      final f = mapSupabaseError(const PostgrestException(message: 'insufficient_balance', code: 'P0001'));
      expect(errorOf(f), BackendError.insufficientBalance);
      expect(f.message, 'insufficient_balance');
    });

    test('P0001 not_authenticated becomes UnauthorizedFailure', () {
      expect(
        mapSupabaseError(const PostgrestException(message: 'not_authenticated', code: 'P0001')),
        isA<UnauthorizedFailure>(),
      );
    });

    test('P0001 with an internal code becomes a generic ServerFailure', () {
      final f = mapSupabaseError(const PostgrestException(message: 'invalid_argument', code: 'P0001'));
      expect(f, isA<ServerFailure>());
      expect(f, isNot(isA<BackendFailure>()));
      expect(f.message, 'server_error');
    });

    test('expired JWT and RLS denial', () {
      expect(mapSupabaseError(const PostgrestException(message: 'JWT expired', code: 'PGRST301')),
          isA<UnauthorizedFailure>());
      expect(errorOf(mapSupabaseError(const PostgrestException(message: 'denied', code: '42501'))),
          BackendError.forbidden);
    });
  });

  group('mapSupabaseError: auth errors', () {
    test('known auth codes', () {
      expect(errorOf(mapSupabaseError(const AuthException('x', statusCode: '400', code: 'invalid_credentials'))),
          BackendError.invalidCredentials);
      expect(errorOf(mapSupabaseError(const AuthException('x', statusCode: '422', code: 'user_already_exists'))),
          BackendError.emailTaken);
      expect(errorOf(mapSupabaseError(const AuthException('x', statusCode: '422', code: 'weak_password'))),
          BackendError.weakPassword);
      expect(errorOf(mapSupabaseError(const AuthException('x', statusCode: '403', code: 'otp_expired'))),
          BackendError.invalidResetCode);
      expect(errorOf(mapSupabaseError(const AuthException('Database error saving new user', code: 'unexpected_failure'))),
          BackendError.signUpFailed);
    });

    test('missing session is Unauthorized, retryable fetch is Network', () {
      expect(mapSupabaseError(const AuthException('x', code: 'session_not_found')), isA<UnauthorizedFailure>());
      expect(mapSupabaseError(AuthRetryableFetchException()), isA<NetworkFailure>());
    });
  });

  group('mapSupabaseError: edge functions and network', () {
    test('function error body {error: code}', () {
      expect(mapSupabaseError(const FunctionException(status: 401, details: {'error': 'not_authenticated'})),
          isA<UnauthorizedFailure>());
      final f = mapSupabaseError(const FunctionException(status: 500, details: {'error': 'delete_failed'}));
      expect(f, isA<ServerFailure>());
      expect(f.statusCode, 500);
    });

    test('network errors', () {
      expect(mapSupabaseError(TimeoutException('slow')), isA<NetworkFailure>());
      expect(mapSupabaseError(Exception('ClientException: Failed host lookup')), isA<NetworkFailure>());
    });

    test('Failures pass through and anything else is Unknown', () {
      const network = NetworkFailure();
      expect(mapSupabaseError(network), same(network));
      expect(mapSupabaseError(StateError('bug')), isA<UnknownFailure>());
    });
  });

  test('supabaseCall returns Left with the mapped failure and Right on success', () async {
    final left = await supabaseCall<int>(
      () async => throw const PostgrestException(message: 'game_finished', code: 'P0001'),
    );
    expect(left.fold(errorOf, (_) => null), BackendError.gameFinished);
    final right = await supabaseCall(() async => 7);
    expect(right.getOrElse(() => 0), 7);
  });

  test('supabaseCall fires UserLoggedOutEvent only when the server ends the session', () async {
    var events = 0;
    final sub = eventBus.on<UserLoggedOutEvent>().listen((_) => events++);

    await supabaseCall<void>(() async => throw const PostgrestException(message: 'JWT expired', code: 'PGRST301'));
    await supabaseCall<void>(() async => throw const AuthException('x', code: 'session_not_found'));
    // Thrown by the repo itself ("not signed in" checked locally): no event.
    await supabaseCall<void>(() async => throw const UnauthorizedFailure());
    // Other errors: no event.
    await supabaseCall<void>(() async => throw const PostgrestException(message: 'game_finished', code: 'P0001'));
    await Future<void>.delayed(Duration.zero);

    expect(events, 2);
    await sub.cancel();
  });
}
