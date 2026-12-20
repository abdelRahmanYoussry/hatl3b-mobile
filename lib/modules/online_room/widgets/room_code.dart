import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../models/room.dart';

/// Copies the code (as typed, no space) and says so.
Future<void> copyRoomCode(BuildContext context, Room room) async {
  final done = Loc.of(context).room_code_copied;
  await Clipboard.setData(ClipboardData(text: room.code));
  if (context.mounted) context.showMessage(done, tone: ToastTone.success);
}

/// «ابعت الكود»: copies a message with the code, to paste to the friends.
Future<void> copyRoomInvite(BuildContext context, Room room) async {
  final loc = Loc.of(context);
  await Clipboard.setData(ClipboardData(text: loc.room_invite(room.displayCode)));
  if (context.mounted) context.showMessage(loc.room_invite_copied, tone: ToastTone.success);
}

/// The code in the lobby's header (Figma `Room code`); a tap copies it.
class RoomCodePill extends StatelessWidget {
  const RoomCodePill({super.key, required this.room});

  final Room room;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return Semantics(
      button: true,
      label: loc.room_code_label(room.displayCode),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => copyRoomCode(context, room),
        child: Container(
          height: AppDimens.pill40,
          padding: EdgeInsetsDirectional.only(start: AppDimens.space12, end: AppDimens.space8),
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            border: Border.all(color: AppColors.borderBrandSoft, width: AppDimens.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(loc.room_code, style: styles.caption.copyWith(color: AppColors.textMuted)),
              SizedBox(width: AppDimens.space8),
              Text(
                room.displayCode,
                textDirection: TextDirection.ltr,
                style: styles.h3.copyWith(color: AppColors.textBrand, letterSpacing: AppDimens.roomCodePillSpacing),
              ),
              SizedBox(width: AppDimens.space8),
              Icon3D(Icon3d.copy, size: AppDimens.icon24),
            ],
          ),
        ),
      ),
    );
  }
}

/// «الأوضة جاهزة!» (Figma `ON10`): the code to send to the friends, before
/// the lobby.
class RoomReadyDialog extends StatelessWidget {
  const RoomReadyDialog({super.key, required this.room});

  final Room room;

  static Future<void> show(BuildContext context, Room room) =>
      Nav.roomReady.dialog<void>(context, args: room, barrierDismissible: false);

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return Dialog(
      backgroundColor: AppColors.surface,
      elevation: 0,
      insetPadding: EdgeInsets.all(AppDimens.space16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: const BorderSide(color: AppColors.focus, width: AppDimens.focusRing),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.roomReadyWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppDimens.space24, vertical: AppDimens.space20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Icon3D(Icon3d.roomCode, size: AppDimens.roomReadyIcon)),
              SizedBox(height: AppDimens.space8),
              Text(loc.room_ready_title, textAlign: TextAlign.center, style: styles.h2),
              SizedBox(height: AppDimens.space8),
              Text(
                loc.room_ready_body,
                textAlign: TextAlign.center,
                style: styles.body.copyWith(color: AppColors.textSecondary),
              ),
              SizedBox(height: AppDimens.space8),
              Container(
                padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(AppDimens.radius16),
                  border: Border.all(color: AppColors.borderBrandSoft, width: AppDimens.cardBorder),
                ),
                child: Text(
                  room.displayCode,
                  textDirection: TextDirection.ltr,
                  style: styles.h1.copyWith(
                    color: AppColors.textBrand,
                    fontSize: AppDimens.roomCodeSize,
                    letterSpacing: AppDimens.roomCodeSpacing,
                  ),
                ),
              ),
              SizedBox(height: AppDimens.space8),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: loc.room_lobby_title,
                      size: AppButtonSize.medium,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  SizedBox(width: AppDimens.space12),
                  Expanded(
                    child: AppButton(
                      label: loc.room_copy_code,
                      icon: Icon3d.copy,
                      variant: AppButtonVariant.soft,
                      size: AppButtonSize.medium,
                      expand: true,
                      onPressed: () => copyRoomCode(context, room),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
