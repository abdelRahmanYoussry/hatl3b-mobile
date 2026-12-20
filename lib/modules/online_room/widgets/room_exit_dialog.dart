import 'package:flutter/material.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/dialogs/app_alert_dialog/app_alert_dialog.dart';
import '../../../core/widgets/icons/icon_3d.dart';

/// What the owner chose in [RoomExitDialog].
enum RoomExit { leave, offline }

/// «عايز تخرج؟» for the owner of a running game (Figma `ON22`): finish it on
/// this phone, leave (the game waits), or stay.
class RoomExitDialog extends StatelessWidget {
  const RoomExitDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return AppAlertDialog(
      title: loc.room_exit_title,
      message: loc.room_exit_body,
      icon: Icon3d.exit,
      destructive: true,
      confirmLabel: loc.game_exit,
      onConfirm: () => Navigator.of(context).pop(RoomExit.leave),
      content: AppButton(
        label: loc.room_offline_action,
        icon: Icon3d.phoneOrange,
        variant: AppButtonVariant.secondary,
        size: AppButtonSize.medium,
        expand: true,
        onPressed: () => Navigator.of(context).pop(RoomExit.offline),
      ),
    );
  }
}
