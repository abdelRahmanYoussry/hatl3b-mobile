import 'package:equatable/equatable.dart';

import 'backend_error.dart';

/// Base class for every error returned from a repo (`Either<Failure, T>`).
/// The UI shows [message] or branches on the failure type.
sealed class Failure extends Equatable implements Exception {
  const Failure(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  List<Object?> get props => [runtimeType, message, statusCode];
}

/// The server answered with an error (4xx / 5xx).
class ServerFailure extends Failure {
  const ServerFailure([super.message = 'server_error', int? statusCode]) : super(statusCode: statusCode);
}

/// The Supabase backend rejected the request with a known error code
/// (for example `insufficient_balance`). Show it with `localized(context)`.
class BackendFailure extends ServerFailure {
  BackendFailure(this.error, {String? code, int? statusCode})
      : super(code ?? error.code, statusCode);

  final BackendError error;
}

/// No internet / timeout.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'network_error']);
}

/// 401: session expired. ApiHelper also fires `UserLoggedOutEvent`.
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'unauthorized']) : super(statusCode: 401);
}

/// Anything unexpected (parsing errors, bugs...).
class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'unknown_error']);
}
