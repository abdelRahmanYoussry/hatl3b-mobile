import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/sign_up_cubit.dart';

import 'account_cubit_test.dart' show FakeAccountRepo;

void main() {
  late FakeAccountRepo repo;
  late AccountCubit account;
  late SignUpCubit cubit;

  setUp(() {
    repo = FakeAccountRepo();
    account = AccountCubit(accountRepo: repo);
    cubit = SignUpCubit(accountRepo: repo, account: account);
  });
  tearDown(() async {
    await cubit.close();
    await account.close();
  });

  Future<void> fillToPassword() async {
    cubit
      ..fullNameChanged('  منى   أحمد علي ')
      ..birthDateChanged('04 / 03 / 1995', DateTime(1995, 3, 4));
    await cubit.next();
    cubit
      ..emailChanged(' mona@example.com ')
      ..phoneChanged('0100 123 4567');
    await cubit.next();
    cubit
      ..passwordChanged('secret123')
      ..confirmChanged('secret123')
      ..termsChanged(true);
  }

  test('each step waits for its fields', () async {
    expect(cubit.state.canContinue, isFalse);
    expect(await cubit.next(), isFalse);
    expect(cubit.state.step, SignUpStep.name);

    cubit.fullNameChanged('منى');
    expect(cubit.state.problemOf(SignUpField.fullName), SignUpProblem.invalidName, reason: 'one word');
    cubit.fullNameChanged('منى علي');
    expect(cubit.state.canContinue, isFalse, reason: 'no birthday yet');
    cubit.birthDateChanged('04 / 03 / 1995', DateTime(1995, 3, 4));
    expect(await cubit.next(), isTrue);
    expect(cubit.state.step, SignUpStep.contact);
    expect(cubit.state.stepNumber, 2);
    expect(SignUpState.stepCount, 3);
  });

  test('a problem shows only after the user leaves a filled field', () {
    cubit.emailChanged('mona@example');
    expect(cubit.state.errorOf(SignUpField.email), isNull);
    cubit.touch(SignUpField.email);
    expect(cubit.state.errorOf(SignUpField.email), SignUpProblem.invalidEmail);

    cubit.touch(SignUpField.phone);
    expect(cubit.state.errorOf(SignUpField.phone), isNull, reason: 'empty');
    cubit.phoneChanged('10');
    expect(cubit.state.errorOf(SignUpField.phone), SignUpProblem.invalidPhone);
  });

  test('the contact step checks the phone on the server', () async {
    cubit
      ..fullNameChanged('منى علي')
      ..birthDateChanged('04 / 03 / 1995', DateTime(1995, 3, 4));
    await cubit.next();
    cubit
      ..emailChanged('mona@example.com')
      ..phoneChanged('01001234567');

    repo.phoneResult = const Right(false);
    expect(await cubit.next(), isFalse);
    expect(repo.calls.last, 'isPhoneAvailable +20 1001234567');
    expect(cubit.state.errorOf(SignUpField.phone), SignUpProblem.phoneTaken);
    expect(cubit.state.canContinue, isFalse);

    cubit.phoneChanged('01001234568');
    expect(cubit.state.errorOf(SignUpField.phone), isNull);
    repo.phoneResult = const Right(true);
    expect(await cubit.next(), isTrue);
    expect(cubit.state.step, SignUpStep.password);
  });

  test('the password step needs a strong password, a match and the terms', () async {
    await fillToPassword();
    expect(cubit.state.step, SignUpStep.password);
    cubit.termsChanged(false);
    expect(cubit.state.canContinue, isFalse);
    cubit
      ..termsChanged(true)
      ..confirmChanged('secret12')
      ..touch(SignUpField.confirm);
    expect(cubit.state.errorOf(SignUpField.confirm), SignUpProblem.mismatch);
    cubit
      ..passwordChanged('short')
      ..touch(SignUpField.password);
    expect(cubit.state.errorOf(SignUpField.password), SignUpProblem.weakPassword);
  });

  test('sign-up sends the clean request and shows the welcome', () async {
    await fillToPassword();
    expect(await cubit.next(), isTrue);
    expect(repo.calls.last, 'signUp');
    expect(cubit.state.step, SignUpStep.welcome);
    expect(account.state.isSignedIn, isTrue);
    final request = cubit.state.toRequest();
    expect(request.firstName, 'منى');
    expect(request.lastName, 'أحمد علي');
    expect(request.email, 'mona@example.com');
    expect(request.phone, '1001234567');
    expect(cubit.back(), isFalse);
  });

  test('a taken email goes back to the contact step with the error', () async {
    await fillToPassword();
    repo.signUpResult = Left(BackendFailure(BackendError.emailTaken));
    expect(await cubit.next(), isFalse);
    expect(cubit.state.step, SignUpStep.contact);
    expect(cubit.state.errorOf(SignUpField.email), SignUpProblem.emailTaken);

    cubit.emailChanged('mona2@example.com');
    expect(cubit.state.errorOf(SignUpField.email), isNull);
  });

  test('another failure stays on the password step', () async {
    await fillToPassword();
    repo.signUpResult = const Left(NetworkFailure());
    expect(await cubit.next(), isFalse);
    expect(cubit.state.step, SignUpStep.password);
    expect(cubit.state.submit.failure, const NetworkFailure());
  });

  test('back walks the steps and closes on the first', () async {
    expect(cubit.back(), isFalse);
    cubit
      ..fullNameChanged('منى علي')
      ..birthDateChanged('04 / 03 / 1995', DateTime(1995, 3, 4));
    await cubit.next();
    expect(cubit.back(), isTrue);
    expect(cubit.state.step, SignUpStep.name);
  });

  group('BirthDateText', () {
    test('adds the separators while typing', () {
      expect(BirthDateText.format('1'), '1');
      expect(BirthDateText.format('150'), '15 / 0');
      expect(BirthDateText.format('15031995'), '15 / 03 / 1995');
      expect(BirthDateText.format('150319951'), '15 / 03 / 1995');
    });

    test('parses only real dates', () {
      expect(BirthDateText.parse('15 / 03 / 1995'), DateTime(1995, 3, 15));
      expect(BirthDateText.parse('31 / 02 / 1995'), isNull);
      expect(BirthDateText.parse('15 / 03 / 19'), isNull);
      expect(BirthDateText.of(DateTime(1995, 3, 4)), '04 / 03 / 1995');
    });
  });
}
