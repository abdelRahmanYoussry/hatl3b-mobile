import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/buttons/app_link_button.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/forms/app_checkbox.dart';
import '../../core/widgets/forms/app_text_field.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../home/widgets/home_banner.dart';
import 'bloc/sign_up_cubit.dart';
import 'models/country.dart';
import 'sign_in_page.dart';
import 'widgets/account_stage.dart';

/// Sign up (Figma A1–A5) on a [SignUpCubit]. Pops `true` once the account
/// exists (from the welcome, or when the user signs in instead).
class SignUpPage extends StatelessWidget {
  const SignUpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SignUpCubit, SignUpState>(
      listenWhen: (a, b) => a.submit.failure != b.submit.failure || a.phoneCheck.failure != b.phoneCheck.failure,
      listener: (context, state) {
        final failure = state.submit.failure ?? state.phoneCheck.failure;
        if (failure != null) context.showFailure(failure);
      },
      buildWhen: (a, b) => a.step != b.step,
      builder: (context, state) {
        if (state.step == SignUpStep.welcome) return const _Welcome();
        final loc = Loc.of(context);
        final (title, body, mascot) = switch (state.step) {
          SignUpStep.name => (loc.signup_name_title, loc.signup_name_body, Icon3d.profileOrange),
          SignUpStep.contact => (loc.signup_contact_title, loc.signup_contact_body, Icon3d.chat),
          SignUpStep.birthday => (loc.signup_birthday_title, loc.signup_birthday_body, Icon3d.celebration),
          _ => (loc.signup_password_title, loc.password_rule, Icon3d.key),
        };
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _back(context);
          },
          child: AccountStage(
            title: title,
            body: body,
            mascot: mascot,
            decor: state.step == SignUpStep.birthday ? BannerDecor.sparks : BannerDecor.plain,
            onBack: () => _back(context),
            card: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: KeyedSubtree(
                key: ValueKey(state.step),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    StepProgress(step: state.stepNumber),
                    SizedBox(height: AppDimens.space12),
                    switch (state.step) {
                      SignUpStep.name => const _NameStep(),
                      SignUpStep.contact => const _ContactStep(),
                      SignUpStep.birthday => const _BirthdayStep(),
                      _ => const _PasswordStep(),
                    },
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static void _back(BuildContext context) {
    if (!context.read<SignUpCubit>().back()) Navigator.of(context).pop(false);
  }
}

/// «التالي» (or the step's own label), enabled when the step is complete.
class _NextButton extends StatelessWidget {
  const _NextButton({this.label, this.icon = Icon3d.arrowLeft});

  final String? label;
  final Icon3d icon;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SignUpCubit>().state;
    return AppButton(
      label: label ?? Loc.of(context).next,
      icon: icon,
      expand: true,
      loading: state.phoneCheck.loading || state.submit.loading,
      onPressed: state.canContinue ? () => context.read<SignUpCubit>().next() : null,
    );
  }
}

/// A sign-up text field bound to [field]: keeps its own controller, shows
/// the field's problem once the user leaves it.
class _Field extends StatefulWidget {
  const _Field({
    required this.field,
    required this.label,
    required this.initial,
    required this.onChanged,
    this.icon,
    this.hint,
    this.keyboardType,
    this.textDirection,
    this.obscure = false,
    this.last = false,
    this.formatters,
    this.suffix,
    this.leading,
    this.belowAction,
    this.autofill,
  });

  final SignUpField field;
  final String label;
  final String initial;
  final ValueChanged<String> onChanged;
  final Icon3d? icon;
  final String? hint;
  final TextInputType? keyboardType;
  final TextDirection? textDirection;
  final bool obscure;
  final bool last;
  final List<TextInputFormatter>? formatters;
  final Widget? suffix;
  final Widget? leading;
  final Widget? belowAction;
  final String? autofill;

  @override
  State<_Field> createState() => _FieldState();
}

class _FieldState extends State<_Field> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SignUpCubit>();
    final problem = context.select((SignUpCubit c) => c.state.errorOf(widget.field));
    return AppTextField(
      label: widget.label,
      controller: _controller,
      icon: widget.icon,
      hint: widget.hint,
      error: problem == null ? null : problemText(Loc.of(context), problem),
      keyboardType: widget.keyboardType,
      textDirection: widget.textDirection,
      obscureText: widget.obscure,
      inputFormatters: widget.formatters,
      suffix: widget.suffix,
      leading: widget.leading,
      belowAction: problem == SignUpProblem.emailTaken ? widget.belowAction : null,
      autofillHints: widget.autofill == null ? null : [widget.autofill!],
      textInputAction: widget.last ? TextInputAction.done : TextInputAction.next,
      onChanged: widget.onChanged,
      onFocusLost: () => cubit.touch(widget.field),
      onSubmitted: widget.last ? (_) => cubit.next() : null,
    );
  }
}

String problemText(Loc loc, SignUpProblem problem) => switch (problem) {
  SignUpProblem.invalidName => loc.name_invalid,
  SignUpProblem.invalidEmail => loc.email_invalid,
  SignUpProblem.emailTaken => loc.email_taken,
  SignUpProblem.invalidPhone => loc.phone_invalid,
  SignUpProblem.phoneTaken => loc.error_backend_phone_taken,
  SignUpProblem.invalidBirthDate => loc.birthday_invalid,
  SignUpProblem.weakPassword => loc.password_rule,
  SignUpProblem.mismatch => loc.password_mismatch,
};

// ---------------------------------------------------------------- A1 name

class _NameStep extends StatelessWidget {
  const _NameStep();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final cubit = context.read<SignUpCubit>();
    final s = cubit.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          field: SignUpField.firstName,
          label: loc.first_name,
          initial: s.firstName,
          icon: Icon3d.profile,
          keyboardType: TextInputType.name,
          autofill: AutofillHints.givenName,
          onChanged: cubit.firstNameChanged,
        ),
        SizedBox(height: AppDimens.space12),
        _Field(
          field: SignUpField.lastName,
          label: loc.last_name,
          initial: s.lastName,
          icon: Icon3d.profile,
          keyboardType: TextInputType.name,
          autofill: AutofillHints.familyName,
          last: true,
          onChanged: cubit.lastNameChanged,
        ),
        SizedBox(height: AppDimens.space16),
        const _NextButton(),
      ],
    );
  }
}

// ---------------------------------------------------------------- A2 contact

class _ContactStep extends StatelessWidget {
  const _ContactStep();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final cubit = context.read<SignUpCubit>();
    final s = cubit.state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Field(
          field: SignUpField.email,
          label: loc.email,
          initial: s.email,
          icon: Icon3d.email,
          hint: 'name@email.com',
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          autofill: AutofillHints.email,
          onChanged: cubit.emailChanged,
          belowAction: AppLinkButton(
            label: loc.email_taken_sign_in,
            icon: Icon3d.arrowLeft,
            small: true,
            onPressed: () => _signInInstead(context),
          ),
        ),
        SizedBox(height: AppDimens.space12),
        _Field(
          field: SignUpField.phone,
          label: loc.phone,
          initial: s.phone,
          icon: Icon3d.phone,
          hint: '10 1234 5678',
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          autofill: AutofillHints.telephoneNumberNational,
          formatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]'))],
          last: true,
          suffix: const _CountryButton(),
          onChanged: cubit.phoneChanged,
        ),
        SizedBox(height: AppDimens.space16),
        const _NextButton(),
      ],
    );
  }

  /// «ادخل بالإيميل ده»: the log-in page with the email filled in.
  static Future<void> _signInInstead(BuildContext context) async {
    final email = context.read<SignUpCubit>().state.email.trim();
    final done = await Nav.signIn.push<bool>(context, args: SignInPageParams(email: email));
    if (done == true && context.mounted) Navigator.of(context).pop(true);
  }
}

/// `+20 ▾` at the end of the phone field; opens the country picker.
class _CountryButton extends StatelessWidget {
  const _CountryButton();

  @override
  Widget build(BuildContext context) {
    final code = context.select((SignUpCubit c) => c.state.countryCode);
    final style = AppTextStyles.of(context).body.copyWith(color: AppColors.textSecondary);
    return Semantics(
      button: true,
      label: Loc.of(context).country_pick,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () async {
          final cubit = context.read<SignUpCubit>();
          final country = await Nav.countryPicker.dialog<Country>(context, args: code);
          if (country != null) cubit.countryChanged(country.dialCode);
        },
        child: Padding(
          padding: EdgeInsetsDirectional.only(end: AppDimens.space16, start: AppDimens.space8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            // Figma (Arabic), left to right: «+20 ▾ |».
            children: [
              Container(width: AppDimens.borderMedium, height: AppDimens.icon20, color: AppColors.border),
              SizedBox(width: AppDimens.space8),
              Icon3D(Icon3d.chevronDown, size: AppDimens.icon16),
              SizedBox(width: AppDimens.space4),
              Text(code, style: style, textDirection: TextDirection.ltr),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- A3 birthday

class _BirthdayStep extends StatefulWidget {
  const _BirthdayStep();

  @override
  State<_BirthdayStep> createState() => _BirthdayStepState();
}

class _BirthdayStepState extends State<_BirthdayStep> {
  late final _controller = TextEditingController(
    text: context.read<SignUpCubit>().state.birthDate == null
        ? ''
        : BirthDateText.of(context.read<SignUpCubit>().state.birthDate!),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _typed(String text) => context.read<SignUpCubit>().birthDateChanged(text, BirthDateText.parse(text));

  Future<void> _pick() async {
    final cubit = context.read<SignUpCubit>();
    final date = await Nav.birthDatePicker.dialog<DateTime>(context, args: cubit.state.birthDate);
    if (date == null) return;
    final text = BirthDateText.of(date);
    _controller.text = text;
    cubit
      ..birthDateChanged(text, date)
      ..touch(SignUpField.birthDate);
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final cubit = context.read<SignUpCubit>();
    final problem = context.select((SignUpCubit c) => c.state.errorOf(SignUpField.birthDate));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: loc.birthday,
          controller: _controller,
          hint: 'DD / MM / YYYY',
          helper: loc.signup_birthday_body,
          error: problem == null ? null : problemText(loc, problem),
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.birthday],
          inputFormatters: [_BirthDateFormatter()],
          leading: Semantics(
            button: true,
            label: loc.birthday_open_picker,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _pick,
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: AppDimens.space16, end: AppDimens.space12),
                child: Icon3D(Icon3d.calendar, size: AppDimens.icon24),
              ),
            ),
          ),
          onChanged: _typed,
          onFocusLost: () => cubit.touch(SignUpField.birthDate),
          onSubmitted: (_) => cubit.next(),
        ),
        SizedBox(height: AppDimens.space16),
        const _NextButton(),
      ],
    );
  }
}

/// Keeps the birthday text as `DD / MM / YYYY` while typing.
class _BirthDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Deleting a separator deletes the digit before it.
    final removing = newValue.text.length < oldValue.text.length;
    var text = BirthDateText.format(newValue.text);
    if (removing && text == oldValue.text) text = BirthDateText.format(text.substring(0, text.length - 1));
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

// ---------------------------------------------------------------- A4 password

class _PasswordStep extends StatefulWidget {
  const _PasswordStep();

  @override
  State<_PasswordStep> createState() => _PasswordStepState();
}

class _PasswordStepState extends State<_PasswordStep> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<SignUpCubit>();
    final terms = context.select((SignUpCubit c) => c.state.termsAccepted);
    final eye = PasswordEye(hidden: _hidden, onPressed: () => setState(() => _hidden = !_hidden));
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Field(
            field: SignUpField.password,
            label: loc.password,
            initial: cubit.state.password,
            obscure: _hidden,
            textDirection: TextDirection.ltr,
            autofill: AutofillHints.newPassword,
            leading: eye,
            onChanged: cubit.passwordChanged,
          ),
          SizedBox(height: AppDimens.space12),
          _Field(
            field: SignUpField.confirm,
            label: loc.password_confirm,
            hint: loc.password_confirm_hint,
            initial: cubit.state.confirm,
            obscure: _hidden,
            textDirection: TextDirection.ltr,
            autofill: AutofillHints.newPassword,
            leading: eye,
            last: true,
            onChanged: cubit.confirmChanged,
          ),
          SizedBox(height: AppDimens.space8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppCheckbox(
              value: terms,
              onChanged: cubit.termsChanged,
              label: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('${loc.terms_agree} ', style: styles.caption.copyWith(color: AppColors.textSecondary)),
                  GestureDetector(
                    onTap: () => Nav.terms.push(context),
                    child: Text(loc.terms, style: styles.label.copyWith(color: AppColors.textBrand)),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: AppDimens.space12),
          _NextButton(label: loc.signup_submit, icon: Icon3d.newGame),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- A5 welcome

/// «أهلًا يا أحمد!» after the account is made (Figma A5).
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final name = context.select((SignUpCubit c) => c.state.firstName.trim());
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(true);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(AppDimens.space16),
            child: HomeBanner(
              decor: BannerDecor.sparks,
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: -AppDimens.space8,
                    end: -AppDimens.space8,
                    child: Transform.flip(
                      flipX: !rtl,
                      child: Icon3D(Icon3d.celebration, size: AppDimens.icon72),
                    ),
                  ),
                  Center(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(AppDimens.space16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon3D(Icon3d.celebration, size: AppDimens.welcomeIcon),
                          SizedBox(height: AppDimens.space8),
                          Text(
                            loc.welcome_title(name),
                            textAlign: TextAlign.center,
                            style: styles.display.copyWith(color: AppColors.textOnBrand),
                          ),
                          SizedBox(height: AppDimens.space12),
                          Text(
                            loc.welcome_body,
                            textAlign: TextAlign.center,
                            style: styles.body.copyWith(color: AppColors.textOnBrandSoft),
                          ),
                          SizedBox(height: AppDimens.space24),
                          SizedBox(
                            width: AppDimens.welcomeButtonWidth,
                            child: AppButton(
                              label: loc.welcome_action,
                              icon: Icon3d.newGame,
                              expand: true,
                              onPressed: () => Navigator.of(context).pop(true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
