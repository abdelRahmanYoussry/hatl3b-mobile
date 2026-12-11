import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/sign_up_request.dart';
import '../../../core/config/account_rules.dart';
import '../../../core/remote/backend_error.dart';
import '../../../core/remote/failure.dart';
import '../../../core/repos/account_repo.dart';
import '../../../core/utils/states/generic_state.dart';
import 'account_cubit.dart';

/// The sign-up screens (Figma A1–A5): name, contact, birthday, password,
/// then the welcome.
enum SignUpStep { name, contact, birthday, password, welcome }

enum SignUpField { firstName, lastName, email, phone, birthDate, password, confirm }

/// Why a field can't be sent, for the text under it.
enum SignUpProblem {
  invalidName,
  invalidEmail,
  emailTaken,
  invalidPhone,
  phoneTaken,
  invalidBirthDate,
  weakPassword,
  mismatch,
}

class SignUpState extends Equatable {
  const SignUpState({
    this.step = SignUpStep.name,
    this.firstName = '',
    this.lastName = '',
    this.email = '',
    this.countryCode = defaultCountryCode,
    this.phone = '',
    this.birthDate,
    this.birthDateTyped = false,
    this.password = '',
    this.confirm = '',
    this.termsAccepted = false,
    this.touched = const {},
    this.takenEmail,
    this.takenPhone,
    this.phoneCheck = const GenericState(),
    this.submit = const GenericState(),
  });

  /// Egypt.
  static const String defaultCountryCode = '+20';

  final SignUpStep step;
  final String firstName;
  final String lastName;
  final String email;
  final String countryCode;
  final String phone;

  /// `null` until the field holds a whole, real date.
  final DateTime? birthDate;

  /// Something is typed in the birthday field (complete or not).
  final bool birthDateTyped;
  final String password;
  final String confirm;
  final bool termsAccepted;

  /// Fields the user has left: their problems show from then on.
  final Set<SignUpField> touched;

  /// The server said this email / phone already has an account.
  final String? takenEmail;
  final String? takenPhone;

  /// The phone check on «التالي» of the contact step.
  final GenericState phoneCheck;

  /// Creating the account.
  final GenericState submit;

  /// The step number shown in the progress bar (1–4).
  int get stepNumber => step.index + 1;

  /// Every problem of [field], shown or not.
  SignUpProblem? problemOf(SignUpField field) => switch (field) {
    SignUpField.firstName => AccountRules.isValidName(firstName) ? null : SignUpProblem.invalidName,
    SignUpField.lastName => AccountRules.isValidName(lastName) ? null : SignUpProblem.invalidName,
    SignUpField.email =>
      !AccountRules.isValidEmail(email)
          ? SignUpProblem.invalidEmail
          : email.trim() == takenEmail
          ? SignUpProblem.emailTaken
          : null,
    SignUpField.phone =>
      !AccountRules.isValidPhone(countryCode: countryCode, phone: phone)
          ? SignUpProblem.invalidPhone
          : _phoneKey == takenPhone
          ? SignUpProblem.phoneTaken
          : null,
    SignUpField.birthDate =>
      birthDate != null && AccountRules.isValidBirthDate(birthDate!) ? null : SignUpProblem.invalidBirthDate,
    SignUpField.password => AccountRules.isValidPassword(password) ? null : SignUpProblem.weakPassword,
    SignUpField.confirm => confirm == password ? null : SignUpProblem.mismatch,
  };

  /// The problem to show under [field]: only once there is something in it
  /// and the user left it, or right away when the server refused it.
  SignUpProblem? errorOf(SignUpField field) {
    final problem = problemOf(field);
    if (problem == SignUpProblem.emailTaken || problem == SignUpProblem.phoneTaken) return problem;
    if (problem == null || !touched.contains(field) || _isEmpty(field)) return null;
    return problem;
  }

  bool _isEmpty(SignUpField field) => switch (field) {
    SignUpField.firstName => firstName.trim().isEmpty,
    SignUpField.lastName => lastName.trim().isEmpty,
    SignUpField.email => email.trim().isEmpty,
    SignUpField.phone => phone.trim().isEmpty,
    SignUpField.birthDate => !birthDateTyped,
    SignUpField.password => password.isEmpty,
    SignUpField.confirm => confirm.isEmpty,
  };

  static const Map<SignUpStep, List<SignUpField>> fieldsOf = {
    SignUpStep.name: [SignUpField.firstName, SignUpField.lastName],
    SignUpStep.contact: [SignUpField.email, SignUpField.phone],
    SignUpStep.birthday: [SignUpField.birthDate],
    SignUpStep.password: [SignUpField.password, SignUpField.confirm],
    SignUpStep.welcome: [],
  };

  /// «التالي» is enabled (Figma: greyed until the step is complete).
  bool get canContinue {
    if (phoneCheck.loading || submit.loading) return false;
    final ok = fieldsOf[step]!.every((f) => problemOf(f) == null);
    return step == SignUpStep.password ? ok && termsAccepted : ok;
  }

  String get _phoneKey => '${AccountRules.normalizeCountryCode(countryCode)} ${AccountRules.normalizePhone(phone)}';

  SignUpRequest toRequest() => SignUpRequest(
    firstName: firstName.trim(),
    lastName: lastName.trim(),
    email: email.trim(),
    password: password,
    countryCode: AccountRules.normalizeCountryCode(countryCode),
    phone: AccountRules.normalizePhone(phone),
    birthDate: birthDate!,
    termsAccepted: termsAccepted,
  );

  SignUpState copyWith({
    SignUpStep? step,
    String? firstName,
    String? lastName,
    String? email,
    String? countryCode,
    String? phone,
    DateTime? Function()? birthDate,
    bool? birthDateTyped,
    String? password,
    String? confirm,
    bool? termsAccepted,
    Set<SignUpField>? touched,
    String? Function()? takenEmail,
    String? Function()? takenPhone,
    GenericState? phoneCheck,
    GenericState? submit,
  }) => SignUpState(
    step: step ?? this.step,
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    countryCode: countryCode ?? this.countryCode,
    phone: phone ?? this.phone,
    birthDate: birthDate != null ? birthDate() : this.birthDate,
    birthDateTyped: birthDateTyped ?? this.birthDateTyped,
    password: password ?? this.password,
    confirm: confirm ?? this.confirm,
    termsAccepted: termsAccepted ?? this.termsAccepted,
    touched: touched ?? this.touched,
    takenEmail: takenEmail != null ? takenEmail() : this.takenEmail,
    takenPhone: takenPhone != null ? takenPhone() : this.takenPhone,
    phoneCheck: phoneCheck ?? this.phoneCheck,
    submit: submit ?? this.submit,
  );

  @override
  List<Object?> get props => [
    step,
    firstName,
    lastName,
    email,
    countryCode,
    phone,
    birthDate,
    birthDateTyped,
    password,
    confirm,
    termsAccepted,
    touched,
    takenEmail,
    takenPhone,
    phoneCheck,
    submit,
  ];
}

/// Runs the sign-up screens (a fresh cubit each time they open). The account
/// is created through the app-wide [account], so every screen sees it.
class SignUpCubit extends Cubit<SignUpState> {
  SignUpCubit({required this.accountRepo, required this.account}) : super(const SignUpState());

  final AccountRepo accountRepo;
  final AccountCubit account;

  void firstNameChanged(String value) => emit(state.copyWith(firstName: value));
  void lastNameChanged(String value) => emit(state.copyWith(lastName: value));
  void emailChanged(String value) => emit(state.copyWith(email: value));
  void countryChanged(String code) => emit(state.copyWith(countryCode: code));
  void phoneChanged(String value) => emit(state.copyWith(phone: value));
  void passwordChanged(String value) => emit(state.copyWith(password: value));
  void confirmChanged(String value) => emit(state.copyWith(confirm: value));
  void termsChanged(bool value) => emit(state.copyWith(termsAccepted: value));

  /// [text] is what the field shows; [date] is `null` until it is a whole date.
  void birthDateChanged(String text, DateTime? date) =>
      emit(state.copyWith(birthDate: () => date, birthDateTyped: text.trim().isNotEmpty));

  /// The user left [field]: its problem shows from now on.
  void touch(SignUpField field) {
    if (state.touched.contains(field)) return;
    emit(state.copyWith(touched: {...state.touched, field}));
  }

  /// «التالي» / «افتح جيمي المجاني». Returns `true` when the step moved on.
  Future<bool> next() async {
    if (!state.canContinue) {
      emit(state.copyWith(touched: {...state.touched, ...SignUpState.fieldsOf[state.step]!}));
      return false;
    }
    switch (state.step) {
      case SignUpStep.contact:
        return _checkPhone();
      case SignUpStep.password:
        return _submit();
      case SignUpStep.welcome:
        return false;
      case SignUpStep.name:
      case SignUpStep.birthday:
        emit(state.copyWith(step: SignUpStep.values[state.step.index + 1]));
        return true;
    }
  }

  /// The back arrow: `false` on the first step (the page closes).
  bool back() {
    if (state.step == SignUpStep.name || state.step == SignUpStep.welcome || state.submit.loading) return false;
    emit(state.copyWith(step: SignUpStep.values[state.step.index - 1]));
    return true;
  }

  Future<bool> _checkPhone() async {
    emit(state.copyWith(phoneCheck: const GenericState(loading: true)));
    final result = await accountRepo.isPhoneAvailable(
      countryCode: AccountRules.normalizeCountryCode(state.countryCode),
      phone: AccountRules.normalizePhone(state.phone),
    );
    if (isClosed) return false;
    return result.fold(
      (failure) {
        emit(state.copyWith(phoneCheck: GenericState(failure: failure)));
        return false;
      },
      (available) {
        if (!available) {
          emit(state.copyWith(phoneCheck: const GenericState(), takenPhone: () => state._phoneKey));
          return false;
        }
        emit(state.copyWith(phoneCheck: const GenericState(success: true), step: SignUpStep.birthday));
        return true;
      },
    );
  }

  Future<bool> _submit() async {
    emit(state.copyWith(submit: const GenericState(loading: true)));
    final ok = await account.signUp(state.toRequest());
    if (isClosed) return ok;
    if (ok) {
      emit(state.copyWith(submit: const GenericState(success: true), step: SignUpStep.welcome));
      return true;
    }
    final failure = account.state.actionOf(AccountAction.signUp).failure;
    final error = failure is BackendFailure ? failure.error : null;
    // The server finds a taken email or phone only now: back to the contact
    // step with the error under the field (Figma A2.3).
    if (error == BackendError.emailTaken) {
      emit(
        state.copyWith(submit: const GenericState(), step: SignUpStep.contact, takenEmail: () => state.email.trim()),
      );
    } else if (error == BackendError.phoneTaken) {
      emit(state.copyWith(submit: const GenericState(), step: SignUpStep.contact, takenPhone: () => state._phoneKey));
    } else {
      emit(state.copyWith(submit: GenericState(failure: failure ?? const UnknownFailure())));
    }
    return false;
  }
}

/// The birthday field's text: `15 / 03 / 1995` (day / month / year).
abstract final class BirthDateText {
  static const String separator = ' / ';

  /// Typed digits → the field text, separators added as the user types.
  static String format(String input) {
    final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
    final d = digits.length > 8 ? digits.substring(0, 8) : digits;
    final parts = <String>[
      if (d.isNotEmpty) d.substring(0, d.length.clamp(0, 2)),
      if (d.length > 2) d.substring(2, d.length.clamp(2, 4)),
      if (d.length > 4) d.substring(4),
    ];
    return parts.join(separator);
  }

  static String of(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}$separator${date.month.toString().padLeft(2, '0')}$separator${date.year}';

  /// A real date, or `null` while incomplete or impossible (31 / 02).
  static DateTime? parse(String text) {
    final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length != 8) return null;
    final day = int.parse(digits.substring(0, 2));
    final month = int.parse(digits.substring(2, 4));
    final year = int.parse(digits.substring(4));
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day ? date : null;
  }
}
