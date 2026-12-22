import 'package:dartz/dartz.dart';

import '../app/account_profile.dart';
import '../app/sign_up_request.dart';
import '../remote/failure.dart';

/// Email/password account on the Supabase backend (spec v0.3).
///
/// [SupabaseAccountRepo] talks to Supabase. Screens and cubits depend on this
/// interface only, so tests can pass a fake.
abstract interface class AccountRepo {
  /// The signed-in user's profile, or `null` when signed out.
  Future<Either<Failure, AccountProfile?>> getCurrentProfile();

  /// The signed-in user as last seen on this device (name and email only),
  /// for a start without internet. `null` when signed out.
  AccountProfile? savedProfile();

  /// Validates [request], checks the phone is free, creates the account and
  /// signs in (email confirmation is off in phase 1).
  Future<Either<Failure, AccountProfile>> signUp(SignUpRequest request);

  Future<Either<Failure, AccountProfile>> signIn({required String email, required String password});

  Future<Either<Failure, void>> signOut();

  /// For the sign-up form: `false` when the number is already registered.
  Future<Either<Failure, bool>> isPhoneAvailable({required String countryCode, required String phone});

  /// Forgot password, step 1: emails a 6-digit code.
  Future<Either<Failure, void>> sendPasswordResetCode(String email);

  /// Forgot password, step 2: checks the emailed [code]. On success the user
  /// is signed in, so [setNewPassword] can follow.
  Future<Either<Failure, void>> verifyResetCode({required String email, required String code});

  /// Forgot password, step 3: the new password of the signed-in user.
  Future<Either<Failure, void>> setNewPassword(String newPassword);

  /// Only the names can be edited after sign-up.
  Future<Either<Failure, AccountProfile>> updateName({required String firstName, required String lastName});

  /// Deletes the account (purchases stay, anonymized) and signs out.
  Future<Either<Failure, void>> deleteAccount();
}
