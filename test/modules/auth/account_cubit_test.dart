import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/account_profile.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/account_repo.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/password_reset_cubit.dart';

// ---------------------------------------------------------------- fixtures

AccountProfile profile({String first = 'منى'}) => AccountProfile(
  id: 'u1',
  email: 'mona@example.com',
  firstName: first,
  lastName: 'علي',
  countryCode: '+20',
  phone: '1001234567',
  birthDate: DateTime(1995, 3, 4),
  isAdmin: false,
);

final request = SignUpRequest(
  firstName: 'منى',
  lastName: 'علي',
  email: 'mona@example.com',
  password: 'secret123',
  countryCode: '+20',
  phone: '01001234567',
  birthDate: DateTime(1995, 3, 4),
  termsAccepted: true,
);

/// Records calls; each result is set per test.
class FakeAccountRepo implements AccountRepo {
  final calls = <String>[];
  Either<Failure, AccountProfile?> current = const Right(null);
  Either<Failure, AccountProfile> signUpResult = Right(profile());
  Either<Failure, AccountProfile> signInResult = Right(profile());
  Either<Failure, AccountProfile> updateResult = Right(profile(first: 'هند'));
  Either<Failure, void> voidResult = const Right(null);
  Either<Failure, void> sendResult = const Right(null);
  Either<Failure, void> resetResult = const Right(null);
  Either<Failure, bool> phoneResult = const Right(true);

  /// The profile kept on the device.
  AccountProfile? saved;

  @override
  AccountProfile? savedProfile() => saved;

  @override
  Future<Either<Failure, AccountProfile?>> getCurrentProfile() async {
    calls.add('getCurrentProfile');
    return current;
  }

  @override
  Future<Either<Failure, AccountProfile>> signUp(SignUpRequest request) async {
    calls.add('signUp');
    return signUpResult;
  }

  @override
  Future<Either<Failure, AccountProfile>> signIn({required String email, required String password}) async {
    calls.add('signIn $email');
    return signInResult;
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    calls.add('signOut');
    return voidResult;
  }

  @override
  Future<Either<Failure, bool>> isPhoneAvailable({required String countryCode, required String phone}) async {
    calls.add('isPhoneAvailable $countryCode $phone');
    return phoneResult;
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetCode(String email) async {
    calls.add('sendPasswordResetCode $email');
    return sendResult;
  }

  @override
  Future<Either<Failure, void>> verifyResetCode({required String email, required String code}) async {
    calls.add('verifyResetCode $email $code');
    return resetResult;
  }

  @override
  Future<Either<Failure, void>> setNewPassword(String newPassword) async {
    calls.add('setNewPassword');
    return voidResult;
  }

  @override
  Future<Either<Failure, AccountProfile>> updateName({required String firstName, required String lastName}) async {
    calls.add('updateName $firstName $lastName');
    return updateResult;
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    calls.add('deleteAccount');
    return voidResult;
  }
}

class FakeTimer implements Timer {
  FakeTimer(this.onTick);

  final void Function(Timer) onTick;
  bool cancelled = false;

  void fire() {
    if (!cancelled) onTick(this);
  }

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 0;
}

final networkDown = const NetworkFailure();

void main() {
  late FakeAccountRepo repo;

  setUp(() => repo = FakeAccountRepo());

  group('AccountCubit', () {
    late AccountCubit cubit;

    setUp(() => cubit = AccountCubit(accountRepo: repo));
    tearDown(() => cubit.close());

    test('restore: signed out', () async {
      await cubit.restore();
      expect(cubit.state.restored, isTrue);
      expect(cubit.state.isSignedIn, isFalse);
    });

    test('restore: the saved session', () async {
      repo.current = Right(profile());
      await cubit.restore();
      expect(cubit.state.me, profile());
      expect(cubit.state.isSignedIn, isTrue);
    });

    test('restore: a failure still lets the app go on, signed out', () async {
      repo.current = const Left(NetworkFailure());
      await cubit.restore();
      expect(cubit.state.restored, isTrue);
      expect(cubit.state.isSignedIn, isFalse);
      expect(cubit.state.profile.failure, networkDown);
    });

    test('restore without internet: signed in with the saved name, asked again until the server answers', () async {
      final retrying = AccountCubit(accountRepo: repo, retryEvery: const Duration(milliseconds: 5));
      addTearDown(retrying.close);
      repo
        ..current = const Left(NetworkFailure())
        ..saved = profile(first: 'منى');
      await retrying.restore();
      expect(retrying.state.restored, isTrue);
      expect(retrying.state.isSignedIn, isTrue);
      expect(retrying.state.me!.firstName, 'منى');
      expect(retrying.state.profile.failure, networkDown);

      repo.current = Right(profile(first: 'هند'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(retrying.state.me!.firstName, 'هند');
      expect(retrying.state.profile.failure, isNull);
      final asked = repo.calls.length;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(repo.calls, hasLength(asked), reason: 'no more tries');
    });

    test('restore: the saved name shows before the server answers', () async {
      repo
        ..current = Right(profile(first: 'هند'))
        ..saved = profile(first: 'منى');
      final restoring = cubit.restore();
      expect(cubit.state.me!.firstName, 'منى');
      expect(cubit.state.profile.loading, isTrue);
      expect(cubit.state.restored, isFalse);
      await restoring;
      expect(cubit.state.me!.firstName, 'هند');
      expect(cubit.state.profile.loading, isFalse);
    });

    test('back to the front asks again at once, only when it is needed', () async {
      repo.current = const Left(NetworkFailure());
      await cubit.restore();
      repo.current = Right(profile());
      await cubit.retryRestore();
      expect(cubit.state.isSignedIn, isTrue);
      final asked = repo.calls.length;
      await cubit.retryRestore();
      expect(repo.calls, hasLength(asked));
    });

    test('an answer that comes after the sign out does not sign in again', () async {
      repo.current = Right(profile());
      final restoring = cubit.restore();
      await cubit.signOut();
      await restoring;
      expect(cubit.state.isSignedIn, isFalse);
    });

    test('restore: a session the server refuses signs out, whatever is saved', () async {
      repo
        ..current = const Left(UnauthorizedFailure())
        ..saved = profile();
      await cubit.restore();
      expect(cubit.state.isSignedIn, isFalse);
    });

    test('sign up signs in', () async {
      expect(await cubit.signUp(request), isTrue);
      expect(cubit.state.me, profile());
      expect(cubit.state.actionOf(AccountAction.signUp).success, isTrue);
    });

    test('sign up failure stays on its action only', () async {
      final taken = BackendFailure(BackendError.phoneTaken);
      repo.signUpResult = Left(taken);
      expect(await cubit.signUp(request), isFalse);
      expect(cubit.state.isSignedIn, isFalse);
      expect(cubit.state.actionOf(AccountAction.signUp).failure, taken);
      expect(cubit.state.actionOf(AccountAction.signIn).failure, isNull);
    });

    test('sign in trims the email', () async {
      expect(await cubit.signIn(email: '  mona@example.com ', password: 'secret123'), isTrue);
      expect(repo.calls, ['signIn mona@example.com']);
      expect(cubit.state.isSignedIn, isTrue);
    });

    test('loading while the action runs', () async {
      final states = <AccountState>[];
      final sub = cubit.stream.listen(states.add);
      await cubit.signIn(email: 'mona@example.com', password: 'secret123');
      await Future<void>.delayed(Duration.zero); // let the stream deliver
      await sub.cancel();
      expect(states.first.actionOf(AccountAction.signIn).loading, isTrue);
      expect(states.last.actionOf(AccountAction.signIn).success, isTrue);
    });

    test('sign out clears the profile', () async {
      repo.current = Right(profile());
      await cubit.restore();
      expect(await cubit.signOut(), isTrue);
      expect(cubit.state.isSignedIn, isFalse);
    });

    test('update name keeps the new profile', () async {
      repo.current = Right(profile());
      await cubit.restore();
      expect(await cubit.updateName(firstName: ' هند ', lastName: 'علي'), isTrue);
      expect(repo.calls.last, 'updateName هند علي');
      expect(cubit.state.me!.firstName, 'هند');
    });

    test('delete account signs out; a failure keeps the account', () async {
      repo.current = Right(profile());
      await cubit.restore();

      repo.voidResult = const Left(NetworkFailure());
      expect(await cubit.deleteAccount(), isFalse);
      expect(cubit.state.isSignedIn, isTrue);
      expect(cubit.state.actionOf(AccountAction.deleteAccount).failure, networkDown);

      repo.voidResult = const Right(null);
      expect(await cubit.deleteAccount(), isTrue);
      expect(cubit.state.isSignedIn, isFalse);
    });

    test('phone check', () async {
      repo.phoneResult = const Right(false);
      await cubit.checkPhone(countryCode: '+20', phone: '1001234567');
      expect(cubit.state.phoneAvailable.data, isFalse);

      repo.phoneResult = const Left(NetworkFailure());
      await cubit.checkPhone(countryCode: '+20', phone: '1001234567');
      expect(cubit.state.phoneAvailable.data, isNull);
      expect(cubit.state.phoneAvailable.failure, networkDown);
    });
  });

  group('PasswordResetCubit', () {
    late PasswordResetCubit cubit;
    late List<FakeTimer> timers;
    late int signedIn;

    setUp(() {
      timers = [];
      signedIn = 0;
      cubit = PasswordResetCubit(
        accountRepo: repo,
        onSignedIn: () async => signedIn++,
        resendAfter: const Duration(seconds: 3),
        periodic: (every, onTick) {
          final timer = FakeTimer(onTick);
          timers.add(timer);
          return timer;
        },
      );
    });
    tearDown(() => cubit.close());

    test('a bad email is refused without calling the server', () async {
      expect(await cubit.sendCode('not-an-email'), isFalse);
      expect((cubit.state.send.failure! as BackendFailure).error, BackendError.invalidEmail);
      expect(repo.calls, isEmpty);
      expect(cubit.state.step, PasswordResetStep.email);
    });

    test('sending the code moves to the code step and starts the resend countdown', () async {
      expect(await cubit.sendCode(' mona@example.com '), isTrue);
      expect(repo.calls, ['sendPasswordResetCode mona@example.com']);
      expect(cubit.state.step, PasswordResetStep.code);
      expect(cubit.state.email, 'mona@example.com');
      expect(cubit.state.resendIn, const Duration(seconds: 3));
      expect(cubit.state.canResend, isFalse);
      expect(await cubit.resendCode(), isFalse);

      for (var i = 0; i < 3; i++) {
        timers.single.fire();
      }
      expect(cubit.state.resendIn, Duration.zero);
      expect(timers.single.cancelled, isTrue);
      expect(cubit.state.canResend, isTrue);

      expect(await cubit.resendCode(), isTrue);
      expect(repo.calls.last, 'sendPasswordResetCode mona@example.com');
      expect(cubit.state.resendIn, const Duration(seconds: 3));
    });

    test('a send failure stays on the email step', () async {
      repo.sendResult = const Left(NetworkFailure());
      expect(await cubit.sendCode('mona@example.com'), isFalse);
      expect(cubit.state.step, PasswordResetStep.email);
      expect(cubit.state.send.failure, networkDown);
    });

    test('a wrong code stays on the code step', () async {
      await cubit.sendCode('mona@example.com');
      repo.resetResult = const Left(ServerFailure('otp_expired'));
      expect(await cubit.verifyCode('000000'), isFalse);
      expect(cubit.state.step, PasswordResetStep.code);
      expect(cubit.state.verify.failure, isNotNull);
      expect(cubit.state.codeExpired, isFalse);
      expect(signedIn, 0);

      cubit.codeChanged();
      expect(cubit.state.verify.failure, isNull);
    });

    test('a short code is not sent', () async {
      await cubit.sendCode('mona@example.com');
      expect(await cubit.verifyCode('123'), isFalse);
      expect(repo.calls.where((c) => c.startsWith('verifyResetCode')), isEmpty);
    });

    test('a code older than an hour is expired without calling the server', () async {
      var now = DateTime(2026, 12, 12, 10);
      final timed = PasswordResetCubit(
        accountRepo: repo,
        onSignedIn: () async {},
        now: () => now,
        periodic: (_, _) => FakeTimer((_) {}),
      );
      addTearDown(timed.close);
      await timed.sendCode('mona@example.com');
      now = now.add(const Duration(hours: 1, seconds: 1));
      expect(await timed.verifyCode('123456'), isFalse);
      expect(timed.state.codeExpired, isTrue);
      expect(repo.calls.where((c) => c.startsWith('verifyResetCode')), isEmpty);

      await timed.sendCode('mona@example.com');
      expect(timed.state.codeExpired, isFalse);
    });

    test('the right code signs in, then the new password is saved', () async {
      await cubit.sendCode('mona@example.com');
      expect(await cubit.verifyCode(' 123456 '), isTrue);
      expect(repo.calls.last, 'verifyResetCode mona@example.com 123456');
      expect(signedIn, 1);
      expect(cubit.state.step, PasswordResetStep.password);
      expect(timers.single.cancelled, isTrue);

      expect(await cubit.savePassword('short'), isFalse);
      expect((cubit.state.save.failure! as BackendFailure).error, BackendError.weakPassword);
      expect(repo.calls.last, isNot('setNewPassword'));

      expect(await cubit.savePassword('newpass123'), isTrue);
      expect(repo.calls.last, 'setNewPassword');
      expect(cubit.state.step, PasswordResetStep.done);
    });

    test('change email goes back to the start', () async {
      await cubit.sendCode('mona@example.com');
      cubit.changeEmail();
      expect(cubit.state, const PasswordResetState());
      expect(timers.single.cancelled, isTrue);
    });
  });
}
