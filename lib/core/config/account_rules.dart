import '../app/sign_up_request.dart';
import '../remote/backend_error.dart';

/// Account rules shared by the sign-up form and [SupabaseAccountRepo].
///
/// They mirror the backend (hatl3ab-BackEnd: `config.toml` password policy and
/// the `public.profiles` checks). The server enforces them too, but it hides the
/// reason when the sign-up trigger fails, so the app checks first.
abstract final class AccountRules {
  static const int minPasswordLength = 8;
  static const int maxNameLength = 50;

  /// Started without internet: how often the account is asked for again.
  static const Duration restoreRetryEvery = Duration(seconds: 15);
  static final DateTime minBirthDate = DateTime(1900);

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _letter = RegExp(r'[A-Za-z؀-ۿ]');
  static final RegExp _digit = RegExp(r'[0-9]');
  static final RegExp _countryCode = RegExp(r'^\+[0-9]{1,4}$');
  static final RegExp _phone = RegExp(r'^[1-9][0-9]{3,14}$');

  /// `'0020'` / `'20'` / `'+20'` -> `'+20'`.
  static String normalizeCountryCode(String value) =>
      '+${value.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^00'), '')}';

  /// `'0100 123 4567'` -> `'1001234567'`.
  static String normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[^0-9]'), '').replaceFirst(RegExp(r'^0+'), '');

  static bool isValidEmail(String value) => _email.hasMatch(value.trim());

  static bool isValidName(String value) {
    final length = value.trim().length;
    return length >= 1 && length <= maxNameLength;
  }

  static bool isValidPassword(String value) =>
      value.length >= minPasswordLength && _letter.hasMatch(value) && _digit.hasMatch(value);

  static bool isValidPhone({required String countryCode, required String phone}) =>
      _countryCode.hasMatch(normalizeCountryCode(countryCode)) && _phone.hasMatch(normalizePhone(phone));

  static bool isValidBirthDate(DateTime value, {DateTime? now}) {
    final today = now ?? DateTime.now();
    return !value.isBefore(minBirthDate) && !value.isAfter(DateTime(today.year, today.month, today.day));
  }

  /// The first problem in [request], or `null` when it can be sent.
  static BackendError? validateSignUp(SignUpRequest request, {DateTime? now}) {
    if (!isValidName(request.firstName) || !isValidName(request.lastName)) return BackendError.invalidName;
    if (!isValidEmail(request.email)) return BackendError.invalidEmail;
    if (!isValidPassword(request.password)) return BackendError.weakPassword;
    if (!isValidPhone(countryCode: request.countryCode, phone: request.phone)) return BackendError.invalidPhone;
    if (!isValidBirthDate(request.birthDate, now: now)) return BackendError.invalidBirthDate;
    if (!request.termsAccepted) return BackendError.termsNotAccepted;
    return null;
  }
}
