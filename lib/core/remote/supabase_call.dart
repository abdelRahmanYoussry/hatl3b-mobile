import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:supabase/supabase.dart';

import '../utils/events.dart';
import 'backend_error.dart';
import 'failure.dart';
import 'safe_call.dart';

/// Like [safeCall], but turns Supabase exceptions into typed [Failure]s first.
///
/// When the server says the session is gone, it fires `UserLoggedOutEvent`,
/// like `ApiHelper` does on 401. A [Failure] thrown by the repo itself (for
/// example "not signed in" checked locally) passes through without the event.
///
/// ```dart
/// Future<Either<Failure, int>> getBalance() => supabaseCall(() async {
///   final json = await client.rpc('get_balance');
///   return validateInt(validateMap(json)['paid_games']);
/// });
/// ```
Future<Either<Failure, T>> supabaseCall<T>(Future<T> Function() body) => safeCall(() async {
      try {
        return await body();
      } on Failure {
        rethrow;
      } catch (e) {
        final failure = mapSupabaseError(e);
        if (failure is UnauthorizedFailure) eventBus.fire(UserLoggedOutEvent());
        throw failure;
      }
    });

/// Maps any error thrown by the Supabase client to a [Failure].
Failure mapSupabaseError(Object error) {
  return switch (error) {
    Failure() => error,
    TimeoutException() || AuthRetryableFetchException() => const NetworkFailure(),
    PostgrestException() => _fromPostgrest(error),
    AuthException() => _fromAuth(error),
    FunctionException() => _fromFunction(error),
    StorageException() => _fromStorage(error),
    _ when _looksLikeNetwork(error) => const NetworkFailure(),
    _ => UnknownFailure(error.toString()),
  };
}

Failure _fromPostgrest(PostgrestException e) {
  // private.fail('<code>') raises errcode P0001 with the code as the message.
  if (e.code == 'P0001') return _fromCode(e.message);
  // Expired or invalid JWT.
  if (e.code == 'PGRST301' || e.code == 'PGRST303') return const UnauthorizedFailure();
  // RLS / missing grant.
  if (e.code == '42501') return BackendFailure(BackendError.forbidden);
  return ServerFailure('server_error', int.tryParse(e.code ?? ''));
}

Failure _fromAuth(AuthException e) {
  final code = e.code;
  if (code == 'session_not_found' || code == 'refresh_token_not_found' || code == 'bad_jwt') {
    return const UnauthorizedFailure();
  }
  final error = BackendError.fromCode(code);
  if (error != BackendError.other) {
    return BackendFailure(error, code: code, statusCode: int.tryParse(e.statusCode ?? ''));
  }
  return ServerFailure('server_error', int.tryParse(e.statusCode ?? ''));
}

Failure _fromFunction(FunctionException e) {
  if (e.status == 401) return const UnauthorizedFailure();
  final details = e.details;
  final code = details is Map ? details['error']?.toString() : null;
  return code == null ? ServerFailure('server_error', e.status) : _fromCode(code, statusCode: e.status);
}

Failure _fromStorage(StorageException e) {
  final status = int.tryParse(e.statusCode ?? '');
  if (status == 401) return const UnauthorizedFailure();
  if (status == 403) return BackendFailure(BackendError.forbidden, statusCode: status);
  return ServerFailure('server_error', status);
}

Failure _fromCode(String code, {int? statusCode}) {
  if (code == 'not_authenticated') return const UnauthorizedFailure();
  final error = BackendError.fromCode(code);
  return error == BackendError.other
      ? ServerFailure('server_error', statusCode)
      : BackendFailure(error, code: code, statusCode: statusCode);
}

/// Socket errors arrive as `http`'s ClientException or a SocketException
/// (matched by name so this file stays free of dart:io and works on web).
bool _looksLikeNetwork(Object error) {
  final text = error.toString();
  return text.contains('ClientException') ||
      text.contains('SocketException') ||
      text.contains('Failed host lookup') ||
      text.contains('Connection refused');
}
