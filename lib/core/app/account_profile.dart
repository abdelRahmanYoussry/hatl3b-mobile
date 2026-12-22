import 'package:equatable/equatable.dart';

import '../utils/data_utils.dart';

/// The signed-in user's profile (`public.profiles` + the auth email).
class AccountProfile extends Equatable {
  const AccountProfile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.countryCode,
    required this.phone,
    required this.birthDate,
    required this.isAdmin,
  });

  /// Columns read from `public.profiles`.
  static const String columns = 'id, first_name, last_name, country_code, phone, birth_date, role';

  factory AccountProfile.fromJson(Map<String, dynamic> json, {String email = ''}) {
    return AccountProfile(
      id: validateString(json['id']),
      email: email,
      firstName: validateString(json['first_name']),
      lastName: validateString(json['last_name']),
      countryCode: validateString(json['country_code']),
      phone: validateString(json['phone']),
      birthDate: DateTime.tryParse(validateString(json['birth_date'])),
      isAdmin: validateString(json['role']) == 'admin',
    );
  }

  /// What stays on the device to show the account without internet: the name
  /// and the email only.
  Map<String, dynamic> toSaved() => {'id': id, 'email': email, 'first_name': firstName, 'last_name': lastName};

  /// A profile kept with [toSaved].
  factory AccountProfile.fromSaved(Map<String, dynamic> json) =>
      AccountProfile.fromJson(json, email: validateString(json['email']));

  final String id;
  final String email;
  final String firstName;
  final String lastName;

  /// Normalized, e.g. `+20`.
  final String countryCode;

  /// National number, digits only, no leading zero, e.g. `1001234567`.
  final String phone;
  final DateTime? birthDate;
  final bool isAdmin;

  String get fullName => '$firstName $lastName'.trim();

  @override
  List<Object?> get props => [id, email, firstName, lastName, countryCode, phone, birthDate, isAdmin];
}
