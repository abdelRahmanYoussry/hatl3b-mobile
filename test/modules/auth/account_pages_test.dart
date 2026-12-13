import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';
import 'package:hatl3ab/core/remote/failure.dart';
import 'package:hatl3ab/modules/auth/account_flow.dart';
import 'package:hatl3ab/modules/auth/bloc/account_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/password_reset_cubit.dart';
import 'package:hatl3ab/modules/auth/bloc/sign_up_cubit.dart';
import 'package:hatl3ab/modules/auth/forgot_password_page.dart';
import 'package:hatl3ab/modules/auth/free_game_gate_page.dart';
import 'package:hatl3ab/modules/auth/sign_in_page.dart';
import 'package:hatl3ab/modules/auth/sign_up_page.dart';
import 'package:hatl3ab/modules/auth/widgets/account_pickers.dart';

import '../home/home_test_kit.dart';
import 'account_cubit_test.dart' show FakeAccountRepo;
import 'account_test_kit.dart';

/// Opens [open] from a button and keeps what it returned in [result].
class _Opener extends StatelessWidget {
  const _Opener(this.open, this.result);

  final Future<bool> Function(BuildContext context) open;
  final List<bool> result;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: TextButton(onPressed: () async => result.add(await open(context)), child: const Text('open')),
    ),
  );
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  late FakeAccountRepo repo;

  setUp(() async => repo = await setUpAccountDi());

  testWidgets('a guest starting a game sees the gate, then logs in', (tester) async {
    final result = <bool>[];
    await pumpScreen(tester, _Opener(AccountFlow.requireAccount, result));
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.byType(FreeGameGatePage), findsOneWidget);
    expect(find.text('أول جيم مجاني'), findsOneWidget);
    // Figma A0: the logo, the gift and the buttons fit without a scroll.
    expect(find.descendant(of: find.byType(FreeGameGatePage), matching: find.byType(Scrollable)), findsNothing);

    await tester.tap(find.text('عندي حساب'));
    await settle(tester);
    expect(find.byType(SignInPage), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'mona@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.pump();
    await tester.tap(find.text('ادخل الملعب'));
    await settle(tester);
    expect(repo.calls.last, 'signIn mona@example.com');
    expect(result, [true]);
    expect(find.byType(FreeGameGatePage), findsNothing);
  });

  testWidgets('a signed-in player skips the gate', (tester) async {
    await di<AccountCubit>().signIn(email: 'mona@example.com', password: 'secret123');
    final result = <bool>[];
    await pumpScreen(tester, _Opener(AccountFlow.requireAccount, result));
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(result, [true]);
    expect(find.byType(FreeGameGatePage), findsNothing);
  });

  testWidgets('closing the gate starts nothing', (tester) async {
    final result = <bool>[];
    await pumpScreen(tester, _Opener(AccountFlow.requireAccount, result));
    await tester.tap(find.text('open'));
    await settle(tester);
    await tester.tap(find.byTooltip('اقفل'));
    await settle(tester);
    expect(result, [false]);
  });

  testWidgets('wrong log in changes the guide and shows the error', (tester) async {
    repo.signInResult = Left(BackendFailure(BackendError.invalidCredentials));
    await pumpScreen(tester, const SignInPage(email: 'mona@example.com'));
    expect(find.text('رجعت يا بطل!'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(1), 'wrongpass1');
    await tester.pump();
    await tester.tap(find.text('ادخل الملعب'));
    await settle(tester);
    expect(find.text('جرّب تاني يا بطل!'), findsOneWidget);
    expect(find.text('إجابة غلط! الإيميل أو كلمة السر مش مظبوطين'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'wrongpass2');
    await tester.pump();
    expect(find.text('رجعت يا بطل!'), findsOneWidget);
  });

  testWidgets('sign up walks the three steps from the form', (tester) async {
    await pumpScreen(tester, BlocProvider(create: (_) => di<SignUpCubit>(), child: const SignUpPage()));
    expect(find.text('اسمك إيه يا بطل؟'), findsOneWidget);
    expect(find.text('الاسم بالكامل'), findsOneWidget);

    // One word is not enough: the server keeps a first and a family name.
    await tester.enterText(find.byType(TextField).at(0), 'منى');
    // The birthday is picked, never typed: the field opens the wheels.
    await tester.tap(find.text('دوس واختار اليوم والشهر والسنة'));
    await settle(tester);
    expect(find.text('تاريخ ميلادك'), findsOneWidget);
    await tester.tap(find.text('تمام'));
    await settle(tester);
    final birthday = tester.element(find.byType(SignUpPage)).read<SignUpCubit>().state.birthDate!;
    final shown = BirthDateText.of(birthday);
    expect(find.text(shown), findsOneWidget);
    expect(find.text('اكتب اسمك واسم العيلة، لحد 50 حرف لكل واحد'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'منى أحمد علي');
    await tester.pump();
    expect(find.text('اكتب اسمك واسم العيلة، لحد 50 حرف لكل واحد'), findsNothing);
    await tester.tap(find.text('التالي'));
    await settle(tester);
    expect(find.text('إزاي نوصلك؟'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'mona@example.com');
    await tester.enterText(find.byType(TextField).at(1), '1001234567');
    await tester.pump();
    await tester.tap(find.text('التالي'));
    await settle(tester);
    expect(repo.calls.last, 'isPhoneAvailable +20 1001234567');
    expect(find.text('آخر خطوة! اختار كلمة سر'), findsOneWidget);

    // Back twice returns to the first step, keeping the name and the birthday.
    await tester.tap(find.byTooltip('رجوع'));
    await settle(tester);
    await tester.tap(find.byTooltip('رجوع'));
    await settle(tester);
    expect(find.text('منى أحمد علي'), findsOneWidget);
    expect(find.text(shown), findsOneWidget);
  });

  testWidgets('a taken email after the last step shows on the contact step', (tester) async {
    repo.signUpResult = Left(BackendFailure(BackendError.emailTaken));
    final cubit = di<SignUpCubit>()
      ..fullNameChanged('منى علي')
      ..emailChanged('mona@example.com')
      ..phoneChanged('1001234567')
      ..birthDateChanged('04 / 03 / 1995', DateTime(1995, 3, 4))
      ..passwordChanged('secret123')
      ..confirmChanged('secret123')
      ..termsChanged(true);
    cubit.emit(cubit.state.copyWith(step: SignUpStep.password));
    await pumpScreen(tester, BlocProvider.value(value: cubit, child: const SignUpPage()));
    await tester.tap(find.text('افتح جيمي المجاني'));
    await settle(tester);
    expect(find.text('إزاي نوصلك؟'), findsOneWidget);
    expect(find.text('الإيميل ده عليه حساب'), findsOneWidget);

    await tester.tap(find.text('ادخل بالإيميل ده'));
    await settle(tester);
    expect(find.byType(SignInPage), findsOneWidget);
    expect(find.text('mona@example.com'), findsOneWidget);
  });

  testWidgets('a new account ends on the welcome', (tester) async {
    final cubit = di<SignUpCubit>()..fullNameChanged('منى علي');
    cubit.emit(cubit.state.copyWith(step: SignUpStep.welcome));
    await pumpScreen(tester, BlocProvider.value(value: cubit, child: const SignUpPage()));
    expect(find.text('أهلًا يا منى!'), findsOneWidget);
    expect(find.text('يلا على الملعب'), findsOneWidget);
  });

  testWidgets('forgot password: email, a wrong code, then the right one', (tester) async {
    await pumpScreen(tester, BlocProvider(create: (_) => di<PasswordResetCubit>(), child: const ForgotPasswordPage()));
    expect(find.text('نسيت كلمة السر؟ ولا يهمك'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'mona@example.com');
    await tester.pump();
    await tester.tap(find.text('ابعت الكود'));
    await settle(tester);
    expect(find.text('شوف إيميلك!'), findsOneWidget);
    expect(find.textContaining('ابعت كود جديد بعد 0:5'), findsOneWidget);

    repo.resetResult = Left(BackendFailure(BackendError.invalidResetCode));
    await tester.enterText(find.byType(TextField), '000000');
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await settle(tester);
    expect(find.text('الكود ده غلط، صلّحه وجرّب تاني'), findsOneWidget);

    repo.resetResult = const Right(null);
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(find.text('الكود ده غلط، صلّحه وجرّب تاني'), findsNothing);
    await tester.tap(find.text('تأكيد'));
    await settle(tester);
    expect(find.text('كلمة سر جديدة، وارجع للعب'), findsOneWidget);
  });

  testWidgets('the pickers return what was chosen', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Center(child: CountryPickerDialog(selected: '+20')),
      ),
    );
    await tester.enterText(find.byType(TextField), 'كويت');
    await tester.pump();
    expect(find.text('الكويت'), findsOneWidget);
    expect(find.text('مصر'), findsNothing);

    await pumpScreen(
      tester,
      Scaffold(
        body: Center(child: BirthDatePickerDialog(initial: DateTime(1995, 3, 15))),
      ),
    );
    expect(find.text('مارس'), findsOneWidget);
    expect(find.text('1995'), findsOneWidget);
  });

  testWidgets('without the server account the old test login opens', (tester) async {
    await setUpScreenDi();
    final result = <bool>[];
    await pumpScreen(tester, _Opener(AccountFlow.signIn, result));
    await tester.tap(find.text('open'));
    await settle(tester);
    expect(find.byType(SignInPage), findsNothing);
    expect(find.text('سجّل دخول عشان تبدأ'), findsOneWidget);
  });
}
