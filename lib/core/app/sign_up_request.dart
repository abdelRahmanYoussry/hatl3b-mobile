import 'package:equatable/equatable.dart';

/// What the sign-up form sends. Validate it with `AccountRules.validateSignUp`.
class SignUpRequest extends Equatable {
  const SignUpRequest({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.password,
    required this.countryCode,
    required this.phone,
    required this.birthDate,
    required this.termsAccepted,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String password;

  /// Any format: `+20`, `20`, `0020` are all accepted and normalized.
  final String countryCode;

  /// Any format: `0100 123 4567` is normalized to `1001234567`.
  final String phone;
  final DateTime birthDate;
  final bool termsAccepted;

  @override
  List<Object?> get props => [firstName, lastName, email, password, countryCode, phone, birthDate, termsAccepted];
}
