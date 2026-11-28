import 'package:flutter/material.dart';

import '../../../localization/gen/loc.dart';
import 'app_alert_dialog_theme.dart';

/// Confirm dialog. Open it with `Nav.alert(context, title: ...)`, which returns a bool.
class AppAlertDialog extends StatelessWidget {
  const AppAlertDialog({super.key, required this.title, this.message});

  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = AppAlertDialogTheme.of(context);
    final loc = Loc.of(context);
    return AlertDialog(
      title: Text(title, style: theme.titleStyle),
      content: message == null ? null : Text(message!, style: theme.messageStyle),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(loc.cancel)),
        TextButton(onPressed: () => Navigator.pop(context, true), child: Text(loc.confirm)),
      ],
    );
  }
}
