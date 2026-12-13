import 'package:flutter/material.dart';

import '../../../core/di/di.dart';
import '../../../core/localization/failure_message.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../auth/bloc/account_cubit.dart';

/// P16 · Delete account: warns what is lost, asks for the password, then
/// deletes. Returns true once the account is gone.
class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.email, required this.balanceLabel});

  final String email;

  /// «2 جيم», in the warning.
  final String balanceLabel;

  static Future<bool> show(BuildContext context, {required String email, required String balanceLabel}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: AppAlertDialog.barrierColor,
      builder: (_) => DeleteAccountDialog(email: email, balanceLabel: balanceLabel),
    );
    return result == true;
  }

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  /// The password is checked by signing in again, then the account is deleted.
  Future<void> _confirm() async {
    if (_busy || _password.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final account = di<AccountCubit>();
    final ok = await account.signIn(email: widget.email, password: _password.text) && await account.deleteAccount();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
      return;
    }
    final failure = account.state.action.failure;
    setState(() {
      _busy = false;
      _error = failure?.localized(context) ?? Loc.of(context).error_unknown;
    });
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return AppAlertDialog(
      title: loc.delete_confirm_title,
      message: loc.delete_confirm_body(widget.balanceLabel),
      icon: Icon3d.error,
      confirmLabel: loc.delete_confirm_action,
      destructive: true,
      onConfirm: _confirm,
      content: AppTextField(
        label: loc.delete_confirm_password,
        controller: _password,
        obscureText: true,
        error: _error,
        enabled: !_busy,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.password],
        onSubmitted: (_) => _confirm(),
      ),
    );
  }
}
