import 'package:dartz/dartz.dart';

import '../app/account_profile.dart';
import '../app/sign_up_request.dart';
import '../cache/cache_helper.dart';
import '../config/account_rules.dart';
import '../constants/cache_keys.dart';
import '../remote/backend_error.dart';
import '../remote/failure.dart';
import '../remote/supabase_call.dart';
import '../remote/supabase_gateway.dart';
import '../utils/data_utils.dart';
import 'account_repo.dart';

/// [AccountRepo] backed by Supabase Auth, `public.profiles`,
/// `is_phone_available` and the `delete-account` edge function.
class SupabaseAccountRepo implements AccountRepo {
  SupabaseAccountRepo({required this.gateway, this.cacheHelper});

  final SupabaseGateway gateway;

  /// Keeps the name on the device ([savedProfile]).
  final CacheHelper? cacheHelper;

  static const String _profiles = 'profiles';

  @override
  Future<Either<Failure, AccountProfile?>> getCurrentProfile() async {
    final result = await supabaseCall<AccountProfile?>(() async {
      if (gateway.currentUserId == null) return null;
      return _loadProfile();
    });
    // The server refused the session: the saved name goes with it.
    if (result.fold((f) => f is UnauthorizedFailure, (_) => false)) {
      await cacheHelper?.clear(CacheKeys.accountProfile);
    }
    return result;
  }

  @override
  AccountProfile? savedProfile() {
    final id = gateway.currentUserId;
    final json = validateMap(cacheHelper?.get(CacheKeys.accountProfile));
    if (id == null || json.isEmpty) return null;
    final saved = AccountProfile.fromSaved(json);
    return saved.id == id ? saved : null;
  }

  @override
  Future<Either<Failure, AccountProfile>> signUp(SignUpRequest request) {
    return supabaseCall(() async {
      final invalid = AccountRules.validateSignUp(request);
      if (invalid != null) throw BackendFailure(invalid);

      final countryCode = AccountRules.normalizeCountryCode(request.countryCode);
      final phone = AccountRules.normalizePhone(request.phone);
      if (!await _phoneAvailable(countryCode, phone)) throw BackendFailure(BackendError.phoneTaken);

      await gateway.signUp(
        email: request.email.trim(),
        password: request.password,
        data: {
          'first_name': request.firstName.trim(),
          'last_name': request.lastName.trim(),
          'country_code': countryCode,
          'phone': phone,
          'birth_date': _isoDate(request.birthDate),
          'terms_accepted': request.termsAccepted,
        },
      );
      return _loadProfile();
    });
  }

  @override
  Future<Either<Failure, AccountProfile>> signIn({required String email, required String password}) {
    return supabaseCall(() async {
      await gateway.signIn(email: email.trim(), password: password);
      return _loadProfile();
    });
  }

  @override
  Future<Either<Failure, void>> signOut() => supabaseCall(() async {
    await gateway.signOut();
    await cacheHelper?.clear(CacheKeys.accountProfile);
  });

  @override
  Future<Either<Failure, bool>> isPhoneAvailable({required String countryCode, required String phone}) {
    return supabaseCall(() async {
      if (!AccountRules.isValidPhone(countryCode: countryCode, phone: phone)) {
        throw BackendFailure(BackendError.invalidPhone);
      }
      return _phoneAvailable(AccountRules.normalizeCountryCode(countryCode), AccountRules.normalizePhone(phone));
    });
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetCode(String email) {
    return supabaseCall(() async {
      if (!AccountRules.isValidEmail(email)) throw BackendFailure(BackendError.invalidEmail);
      await gateway.sendPasswordResetCode(email.trim());
    });
  }

  @override
  Future<Either<Failure, void>> verifyResetCode({required String email, required String code}) {
    return supabaseCall(() => gateway.verifyPasswordResetCode(email: email.trim(), code: code.trim()));
  }

  @override
  Future<Either<Failure, void>> setNewPassword(String newPassword) {
    return supabaseCall(() async {
      if (!AccountRules.isValidPassword(newPassword)) throw BackendFailure(BackendError.weakPassword);
      await gateway.updatePassword(newPassword);
    });
  }

  @override
  Future<Either<Failure, AccountProfile>> updateName({required String firstName, required String lastName}) {
    return supabaseCall(() async {
      if (!AccountRules.isValidName(firstName) || !AccountRules.isValidName(lastName)) {
        throw BackendFailure(BackendError.invalidName);
      }
      await gateway.update(
        _profiles,
        {'first_name': firstName.trim(), 'last_name': lastName.trim()},
        eq: {'id': _requireUserId()},
      );
      return _loadProfile();
    });
  }

  @override
  Future<Either<Failure, void>> deleteAccount() {
    return supabaseCall(() async {
      _requireUserId();
      await gateway.invokeFunction('delete-account');
      // The server already removed the user; clearing the local session can
      // fail because the token is gone, which is fine.
      try {
        await gateway.signOut();
      } catch (_) {}
      await cacheHelper?.clear(CacheKeys.accountProfile);
    });
  }

  Future<bool> _phoneAvailable(String countryCode, String phone) async {
    final result = await gateway.rpc('is_phone_available', params: {'p_country_code': countryCode, 'p_phone': phone});
    return validateBool(result);
  }

  Future<AccountProfile> _loadProfile() async {
    final row = await gateway.selectOne(_profiles, columns: AccountProfile.columns, eq: {'id': _requireUserId()});
    if (row == null) throw const UnauthorizedFailure();
    final profile = AccountProfile.fromJson(row, email: gateway.currentUserEmail ?? '');
    await cacheHelper?.put(CacheKeys.accountProfile, profile.toSaved());
    return profile;
  }

  String _requireUserId() {
    final id = gateway.currentUserId;
    if (id == null || id.isEmpty) throw const UnauthorizedFailure();
    return id;
  }

  /// `YYYY-MM-DD`, the format the sign-up trigger reads.
  static String _isoDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-${two(date.month)}-${two(date.day)}';
  }
}
