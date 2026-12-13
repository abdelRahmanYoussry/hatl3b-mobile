import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/account_rules.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/forms/app_text_field.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../home/widgets/home_banner.dart';
import 'bloc/password_reset_cubit.dart';
import 'widgets/account_stage.dart';
import 'widgets/code_input.dart';

/// Forgot password (Figma A7–A9) on a [PasswordResetCubit]: the email, the
/// 6-digit code, then the new password. Pops `true` when done (signed in).
class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PasswordResetCubit, PasswordResetState>(
      listenWhen: (a, b) => a.step != b.step || a.send.failure != b.send.failure || a.save.failure != b.save.failure,
      listener: (context, state) {
        if (state.step == PasswordResetStep.done) return Navigator.of(context).pop(true);
        // The email is checked before sending, so these are the server's
        // (too many tries, no internet).
        final failure = state.save.failure ?? state.send.failure;
        if (failure != null) context.showFailure(failure);
      },
      buildWhen: (a, b) => a.step != b.step || a.codeExpired != b.codeExpired,
      builder: (context, state) {
        final loc = Loc.of(context);
        final (title, body, mascot) = switch (state.step) {
          PasswordResetStep.email => (loc.reset_email_title, loc.reset_email_body, Icon3d.key),
          PasswordResetStep.code when state.codeExpired => (
            loc.code_expired_title,
            loc.code_expired_body,
            Icon3d.email,
          ),
          PasswordResetStep.code => (loc.code_title, loc.code_body, Icon3d.email),
          _ => (loc.new_password_title, loc.password_rule, Icon3d.key),
        };
        return PopScope(
          canPop: state.step != PasswordResetStep.code,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) context.read<PasswordResetCubit>().changeEmail();
          },
          child: AccountStage(
            title: title,
            body: body,
            mascot: mascot,
            decor: state.step == PasswordResetStep.password ? BannerDecor.plain : BannerDecor.sparks,
            onBack: () => state.step == PasswordResetStep.code
                ? context.read<PasswordResetCubit>().changeEmail()
                : Navigator.of(context).pop(false),
            card: switch (state.step) {
              PasswordResetStep.email => const _EmailStep(),
              PasswordResetStep.code => const _CodeStep(),
              _ => const _NewPasswordStep(),
            },
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- A7 email

class _EmailStep extends StatefulWidget {
  const _EmailStep();

  @override
  State<_EmailStep> createState() => _EmailStepState();
}

class _EmailStepState extends State<_EmailStep> {
  late final _email = TextEditingController(text: context.read<PasswordResetCubit>().state.email);
  bool _left = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<PasswordResetCubit>();
    final loading = context.select((PasswordResetCubit c) => c.state.send.loading);
    final valid = AccountRules.isValidEmail(_email.text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.reset_email_hint, style: styles.caption.copyWith(color: AppColors.textSecondary)),
        SizedBox(height: AppDimens.space12),
        AppTextField(
          label: loc.email,
          controller: _email,
          icon: Icon3d.email,
          hint: 'name@email.com',
          error: _left && _email.text.trim().isNotEmpty && !valid ? loc.email_invalid : null,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          textInputAction: TextInputAction.send,
          autofillHints: const [AutofillHints.email],
          onChanged: (_) => setState(() {}),
          onFocusLost: () => setState(() => _left = true),
          onSubmitted: (_) => cubit.sendCode(_email.text),
        ),
        SizedBox(height: AppDimens.space16),
        AppButton(
          label: loc.reset_send,
          icon: Icon3d.email,
          expand: true,
          loading: loading,
          onPressed: valid ? () => cubit.sendCode(_email.text) : null,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- A8 code

class _CodeStep extends StatefulWidget {
  const _CodeStep();

  @override
  State<_CodeStep> createState() => _CodeStepState();
}

class _CodeStepState extends State<_CodeStep> {
  final _input = GlobalKey<CodeInputState>();
  String _code = '';

  Future<void> _resend() async {
    final cubit = context.read<PasswordResetCubit>();
    final ok = await cubit.resendCode();
    if (!ok || !mounted) return;
    _input.currentState?.clear();
    context.showMessage(Loc.of(context).code_sent(cubit.state.email), tone: ToastTone.success);
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final cubit = context.read<PasswordResetCubit>();
    final state = context.watch<PasswordResetCubit>().state;
    final wrong = state.verify.failure != null && !state.codeExpired;
    final complete = _code.length == PasswordResetCubit.codeLength;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(loc.code_hint(state.email), style: styles.caption.copyWith(color: AppColors.textPrimary)),
        SizedBox(height: AppDimens.space12),
        CodeInput(
          key: _input,
          length: PasswordResetCubit.codeLength,
          error: wrong,
          disabled: state.codeExpired,
          onChanged: (v) {
            setState(() => _code = v);
            cubit.codeChanged();
          },
        ),
        if (wrong || state.codeExpired) ...[
          SizedBox(height: AppDimens.space8),
          Text(
            state.codeExpired ? loc.code_expired : loc.code_wrong,
            textAlign: TextAlign.center,
            style: styles.caption.copyWith(color: AppColors.error),
          ),
        ],
        SizedBox(height: AppDimens.space16),
        AppButton(
          label: loc.confirm,
          icon: Icon3d.check,
          expand: true,
          loading: state.verify.loading,
          onPressed: complete && !wrong && !state.codeExpired ? () => cubit.verifyCode(_code) : null,
        ),
        SizedBox(height: AppDimens.space8),
        _Resend(state: state, onPressed: _resend),
      ],
    );
  }
}

/// «الكود مش واصل؟ ابعت كود جديد (بعد 0:45)».
class _Resend extends StatelessWidget {
  const _Resend({required this.state, required this.onPressed});

  final PasswordResetState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final left = state.resendIn;
    final time = '${left.inMinutes}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    final can = state.canResend;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppDimens.space4,
      children: [
        Text(loc.code_not_arrived, style: styles.caption.copyWith(color: AppColors.textMuted)),
        Semantics(
          button: true,
          enabled: can,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: can ? onPressed : null,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
              child: Text(
                can ? loc.code_resend : loc.code_resend_in(time),
                style: styles.label.copyWith(color: can ? AppColors.textBrand : AppColors.textMuted),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- A9 new password

class _NewPasswordStep extends StatefulWidget {
  const _NewPasswordStep();

  @override
  State<_NewPasswordStep> createState() => _NewPasswordStepState();
}

class _NewPasswordStepState extends State<_NewPasswordStep> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _hidden = true;
  bool _leftPassword = false;
  bool _leftConfirm = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final cubit = context.read<PasswordResetCubit>();
    final loading = context.select((PasswordResetCubit c) => c.state.save.loading);
    final strong = AccountRules.isValidPassword(_password.text);
    final match = _confirm.text == _password.text;
    final eye = PasswordEye(hidden: _hidden, onPressed: () => setState(() => _hidden = !_hidden));
    void changed(String _) => setState(() {});
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: loc.new_password,
            controller: _password,
            obscureText: _hidden,
            error: _leftPassword && _password.text.isNotEmpty && !strong ? loc.password_rule : null,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.newPassword],
            leading: eye,
            onChanged: changed,
            onFocusLost: () => setState(() => _leftPassword = true),
          ),
          SizedBox(height: AppDimens.space12),
          AppTextField(
            label: loc.password_confirm,
            hint: loc.password_confirm_hint,
            controller: _confirm,
            obscureText: _hidden,
            error: _leftConfirm && _confirm.text.isNotEmpty && !match ? loc.password_mismatch : null,
            textDirection: TextDirection.ltr,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
            leading: eye,
            onChanged: changed,
            onFocusLost: () => setState(() => _leftConfirm = true),
            onSubmitted: (_) => strong && match ? cubit.savePassword(_password.text) : null,
          ),
          SizedBox(height: AppDimens.space16),
          AppButton(
            label: loc.new_password_save,
            expand: true,
            loading: loading,
            onPressed: strong && match ? () => cubit.savePassword(_password.text) : null,
          ),
        ],
      ),
    );
  }
}
