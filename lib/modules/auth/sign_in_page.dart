import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/account_rules.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/remote/backend_error.dart';
import '../../core/remote/failure.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/buttons/app_link_button.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/forms/app_text_field.dart';
import '../../core/widgets/icons/icon_3d.dart';
import 'bloc/account_cubit.dart';
import 'widgets/account_stage.dart';

class SignInPageParams {
  const SignInPageParams({this.email});

  /// Filled in (Figma A6.4: from «ادخل بالإيميل ده» on sign-up).
  final String? email;
}

/// Log in (Figma A6): email and password over the app-wide [AccountCubit].
/// Pops `true` once signed in.
class SignInPage extends StatefulWidget {
  const SignInPage({super.key, this.email});

  final String? email;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  late final _email = TextEditingController(text: widget.email);
  final _password = TextEditingController();
  late final _passwordFocus = FocusNode();
  bool _hidden = true;

  /// The last try was refused (Figma A6.3); cleared on typing.
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    if (widget.email != null) WidgetsBinding.instance.addPostFrameCallback((_) => _passwordFocus.requestFocus());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool get _ready => AccountRules.isValidEmail(_email.text) && _password.text.isNotEmpty;

  void _changed(String _) => setState(() => _wrong = false);

  Future<void> _submit() async {
    if (!_ready) return;
    final account = di<AccountCubit>();
    final ok = await account.signIn(email: _email.text, password: _password.text);
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop(true);
    final failure = account.state.actionOf(AccountAction.signIn).failure;
    if (failure is BackendFailure && failure.error == BackendError.invalidCredentials) {
      setState(() => _wrong = true);
    } else if (failure != null) {
      context.showFailure(failure);
    }
  }

  Future<void> _forgot() async {
    final done = await Nav.forgotPassword.push<bool>(context);
    if (done == true && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _signUp() async {
    final done = await Nav.signUp.push<bool>(context);
    if (done == true && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return BlocBuilder<AccountCubit, AccountState>(
      bloc: di<AccountCubit>(),
      builder: (context, state) {
        final loading = state.actionOf(AccountAction.signIn).loading;
        return AccountStage(
          title: _wrong ? loc.signin_wrong_title : loc.signin_title,
          body: _wrong ? loc.signin_wrong_body : loc.signin_body,
          mascot: Icon3d.crown,
          onBack: () => Navigator.of(context).pop(false),
          guideFooter: _NoAccount(onPressed: _signUp),
          card: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: loc.email,
                  controller: _email,
                  icon: Icon3d.email,
                  hint: 'name@email.com',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.email],
                  onChanged: _changed,
                ),
                SizedBox(height: AppDimens.space12),
                AppTextField(
                  label: loc.password,
                  controller: _password,
                  focusNode: _passwordFocus,
                  obscureText: _hidden,
                  error: _wrong ? loc.signin_wrong : null,
                  textInputAction: TextInputAction.done,
                  textDirection: TextDirection.ltr,
                  autofillHints: const [AutofillHints.password],
                  leading: PasswordEye(hidden: _hidden, onPressed: () => setState(() => _hidden = !_hidden)),
                  onChanged: _changed,
                  onSubmitted: (_) => _submit(),
                ),
                SizedBox(height: AppDimens.space8),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AppLinkButton(label: loc.forgot_password, small: true, onPressed: _forgot),
                ),
                SizedBox(height: AppDimens.space12),
                AppButton(
                  label: loc.signin_action,
                  expand: true,
                  loading: loading,
                  onPressed: _ready && !_wrong ? _submit : null,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// «معندكش حساب؟ سجّل» under the mascot.
class _NoAccount extends StatelessWidget {
  const _NoAccount({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final style = AppTextStyles.of(context).button.copyWith(color: AppColors.textOnBrand);
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space4),
          child: Text('${loc.no_account} ${loc.sign_up}', style: style),
        ),
      ),
    );
  }
}
