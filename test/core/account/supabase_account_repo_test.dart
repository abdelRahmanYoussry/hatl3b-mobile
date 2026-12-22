import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/app/account_profile.dart';
import 'package:hatl3ab/core/app/sign_up_request.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/constants/cache_keys.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/core/repos/supabase_account_repo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase/supabase.dart';

import '../remote/fake_supabase_gateway.dart';

SignUpRequest request({
  String firstName = 'Mona',
  String email = 'mona@example.com',
  String password = 'secret123',
  String phone = '0100 123 4567',
  bool terms = true,
  DateTime? birthDate,
}) => SignUpRequest(
  firstName: firstName,
  lastName: 'Ali',
  email: email,
  password: password,
  countryCode: '0020',
  phone: phone,
  birthDate: birthDate ?? DateTime(2000, 5, 9),
  termsAccepted: terms,
);

BackendError? errorOf<T>(Either<Failure, T> result) =>
    result.fold((f) => f is BackendFailure ? f.error : null, (_) => null);

Failure? failureOf<T>(Either<Failure, T> result) => result.fold((f) => f, (_) => null);

T valueOf<T>(Either<Failure, T> result) => result.getOrElse(() => throw StateError('expected Right'));

void main() {
  late FakeSupabaseGateway gateway;
  late SupabaseAccountRepo repo;

  setUp(() {
    gateway = FakeSupabaseGateway()..rpcResults['is_phone_available'] = true;
    repo = SupabaseAccountRepo(gateway: gateway);
  });

  test('the name stays on the device for the signed-in user only, and goes with the sign out', () async {
    SharedPreferences.setMockInitialValues({});
    final cache = CacheHelper(await SharedPreferences.getInstance());
    repo = SupabaseAccountRepo(gateway: gateway, cacheHelper: cache);
    expect(repo.savedProfile(), isNull);

    final profile = valueOf(await repo.signUp(request()));
    final saved = repo.savedProfile()!;
    expect((saved.id, saved.firstName, saved.email), (profile.id, profile.firstName, profile.email));
    expect(cache.get(CacheKeys.accountProfile).toString(), isNot(contains(profile.phone)));

    final id = gateway.userId;
    gateway.userId = 'someone-else';
    expect(repo.savedProfile(), isNull);
    gateway.userId = id;

    await repo.signOut();
    expect(cache.has(CacheKeys.accountProfile), isFalse);

    // An account deleted on the server: refused, and forgotten here too.
    await repo.signUp(request());
    gateway.profiles.clear();
    expect(failureOf(await repo.getCurrentProfile()), isA<UnauthorizedFailure>());
    expect(repo.savedProfile(), isNull);
  });

  group('signUp', () {
    test('normalizes the form, checks the phone, signs up and returns the profile', () async {
      final profile = valueOf(await repo.signUp(request()));

      expect(gateway.calls, ['rpc:is_phone_available', 'signUp', 'select:profiles']);
      expect(gateway.lastRpcParams, {'p_country_code': '+20', 'p_phone': '1001234567'});
      expect(gateway.lastSignUpData, {
        'first_name': 'Mona',
        'last_name': 'Ali',
        'country_code': '+20',
        'phone': '1001234567',
        'birth_date': '2000-05-09',
        'terms_accepted': true,
      });
      expect(profile.firstName, 'Mona');
      expect(profile.email, 'mona@example.com');
      expect(profile.birthDate, DateTime(2000, 5, 9));
      expect(profile.isAdmin, isFalse);
    });

    test('a taken phone stops before creating the account', () async {
      gateway.rpcResults['is_phone_available'] = false;
      expect(errorOf(await repo.signUp(request())), BackendError.phoneTaken);
      expect(gateway.calls, isNot(contains('signUp')));
    });

    test('invalid forms never reach the server', () async {
      final cases = {
        request(firstName: ' '): BackendError.invalidName,
        request(email: 'not-an-email'): BackendError.invalidEmail,
        request(password: 'onlyletters'): BackendError.weakPassword,
        request(password: 'abc12'): BackendError.weakPassword,
        request(phone: '12'): BackendError.invalidPhone,
        request(birthDate: DateTime.now().add(const Duration(days: 2))): BackendError.invalidBirthDate,
        request(terms: false): BackendError.termsNotAccepted,
      };
      for (final entry in cases.entries) {
        expect(errorOf(await repo.signUp(entry.key)), entry.value, reason: '${entry.value}');
      }
      expect(gateway.calls, isEmpty);
    });

    test('an already registered email maps to emailTaken', () async {
      gateway.signUpError = const AuthException(
        'User already registered',
        statusCode: '422',
        code: 'user_already_exists',
      );
      expect(errorOf(await repo.signUp(request())), BackendError.emailTaken);
    });
  });

  group('signIn / session', () {
    test('signIn returns the profile; signOut clears the session', () async {
      gateway.profiles['u1'] = {'id': 'u1', 'first_name': 'A', 'last_name': 'B', 'role': 'admin'};
      expect(valueOf(await repo.getCurrentProfile()), isNull);

      final profile = valueOf(await repo.signIn(email: ' a@b.com ', password: 'x'));
      expect(profile.id, 'u1');
      expect(profile.email, 'a@b.com');
      expect(profile.isAdmin, isTrue);
      expect(valueOf(await repo.getCurrentProfile()), isA<AccountProfile>());

      expect((await repo.signOut()).isRight(), isTrue);
      expect(valueOf(await repo.getCurrentProfile()), isNull);
    });

    test('wrong password maps to invalidCredentials', () async {
      gateway.nextError = const AuthException(
        'Invalid login credentials',
        statusCode: '400',
        code: 'invalid_credentials',
      );
      expect(errorOf(await repo.signIn(email: 'a@b.com', password: 'bad')), BackendError.invalidCredentials);
    });
  });

  group('isPhoneAvailable', () {
    test('validates, normalizes and returns the RPC result', () async {
      gateway.rpcResults['is_phone_available'] = false;
      expect(valueOf(await repo.isPhoneAvailable(countryCode: '+20', phone: '01001234567')), isFalse);
      expect(gateway.lastRpcParams, {'p_country_code': '+20', 'p_phone': '1001234567'});
      expect(errorOf(await repo.isPhoneAvailable(countryCode: '+20', phone: 'abc')), BackendError.invalidPhone);
    });
  });

  group('forgot password', () {
    test('send code, then verify code and set the new password', () async {
      gateway.profiles['u1'] = {'id': 'u1'};
      expect((await repo.sendPasswordResetCode('a@b.com')).isRight(), isTrue);
      expect((await repo.verifyResetCode(email: 'a@b.com', code: ' 123456 ')).isRight(), isTrue);
      expect((await repo.setNewPassword('newpass99')).isRight(), isTrue);
      expect(gateway.calls, ['sendPasswordResetCode', 'verifyPasswordResetCode', 'updatePassword']);
    });

    test('weak new password is rejected before calling the server', () async {
      expect(errorOf(await repo.setNewPassword('short')), BackendError.weakPassword);
      expect(gateway.calls, isEmpty);
    });

    test('expired code maps to invalidResetCode', () async {
      gateway.nextError = const AuthException(
        'Token has expired or is invalid',
        statusCode: '403',
        code: 'otp_expired',
      );
      expect(errorOf(await repo.verifyResetCode(email: 'a@b.com', code: '000000')), BackendError.invalidResetCode);
    });

    test('invalid email is rejected locally', () async {
      expect(errorOf(await repo.sendPasswordResetCode('nope')), BackendError.invalidEmail);
    });
  });

  group('profile and deletion', () {
    setUp(() {
      gateway
        ..userId = 'u1'
        ..profiles['u1'] = {'id': 'u1', 'first_name': 'Old', 'last_name': 'Name'};
    });

    test('updateName trims and returns the updated profile', () async {
      final profile = valueOf(await repo.updateName(firstName: ' New ', lastName: 'Last'));
      expect(profile.fullName, 'New Last');
      expect(errorOf(await repo.updateName(firstName: '', lastName: 'x')), BackendError.invalidName);
    });

    test('deleteAccount calls the edge function and signs out', () async {
      expect((await repo.deleteAccount()).isRight(), isTrue);
      expect(gateway.calls, ['function:delete-account', 'signOut']);
      expect(gateway.userId, isNull);
    });

    test('signed-out calls return UnauthorizedFailure', () async {
      gateway.userId = null;
      expect(failureOf(await repo.deleteAccount()), isA<UnauthorizedFailure>());
      expect(failureOf(await repo.updateName(firstName: 'a', lastName: 'b')), isA<UnauthorizedFailure>());
    });
  });
}
