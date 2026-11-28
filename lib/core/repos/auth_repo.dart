import 'package:dartz/dartz.dart';

import '../app/user_model.dart';
import '../remote/failure.dart';

/// Sign-in method chosen in the login sheet.
enum AuthProvider {
  google,
  apple,
  guest,
}

/// Authentication contract.
///
/// Offline v1 uses [MockAuthRepo]; a real backend auth implementation can
/// replace it via DI without touching `AppBloc` or screens.
abstract interface class AuthRepo {
  /// Returns the currently persisted user session, or `null` if signed out.
  Future<Either<Failure, UserModel?>> getCurrentUser();

  /// Signs in with [provider] (and optional [displayName]) and persists the session.
  Future<Either<Failure, UserModel>> signIn({
    required AuthProvider provider,
    String? displayName,
  });

  /// Clears the persisted session.
  Future<Either<Failure, void>> signOut();
}
