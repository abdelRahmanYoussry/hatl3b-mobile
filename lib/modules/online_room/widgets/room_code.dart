import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/utils/logger.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/buttons/pressable_3d.dart';
import '../../../core/widgets/feedback/app_snack_bar.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../models/room.dart';

/// Copies the code (as typed, no space) and says so.
Future<void> copyRoomCode(BuildContext context, Room room) async {
  final done = Loc.of(context).room_code_copied;
  await Clipboard.setData(ClipboardData(text: room.code));
  if (context.mounted) context.showMessage(done, tone: ToastTone.success);
}

/// «ابعت الكود»: the phone's share sheet (WhatsApp and the rest) with a
/// message that has the code. Where there is none, the message is copied.
/// The code goes without its space: other apps may turn it into a normal one,
/// and in an Arabic sentence the two halves would swap places.
Future<void> shareRoomInvite(BuildContext context, Room room) async {
  // iPad opens the sheet from the button.
  final box = context.findRenderObject() as RenderBox?;
  final origin = box == null || !box.hasSize ? null : box.localToGlobal(Offset.zero) & box.size;
  try {
    await SharePlus.instance.share(
      ShareParams(text: Loc.of(context).room_invite(room.code), sharePositionOrigin: origin),
    );
    return;
  } on Exception catch (e) {
    logger('shareRoomInvite', e);
  }
  if (context.mounted) await _copyRoomInvite(context, room);
}

/// Copies a message with the code, to paste to the friends.
Future<void> _copyRoomInvite(BuildContext context, Room room) async {
  final loc = Loc.of(context);
  await Clipboard.setData(ClipboardData(text: loc.room_invite(room.code)));
  if (context.mounted) context.showMessage(loc.room_invite_copied, tone: ToastTone.success);
}

/// Sends the code to the friends, next to it.
class ShareCodeButton extends StatelessWidget {
  const ShareCodeButton({super.key, required this.room, this.small = true});

  final Room room;
  final bool small;

  @override
  Widget build(BuildContext context) => Builder(
    builder: (button) => AppIconButton(
      icon: Icon3d.share,
      tooltip: Loc.of(context).room_send_code,
      small: small,
      onPressed: () => shareRoomInvite(button, room),
    ),
  );
}

/// The code in the lobby's header; a tap copies it. The same soft button as
/// the ones beside it (owner, 22 Dec; a flat pill in Figma).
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
      child: Pressable3D(
        onPressed: () => copyRoomCode(context, room),
        face: AppButtonVariant.soft.face,
        edge: AppButtonVariant.soft.edge,
        border: AppButtonVariant.soft.border,
        radius: AppDimens.radius16,
        child: Container(
          height: AppDimens.buttonS,
          padding: EdgeInsetsDirectional.symmetric(horizontal: AppDimens.space16),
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

/// The code between the teams on the online board (Figma `Scoreboard Center`,
/// `Room code`), on every phone: a tap anywhere on it copies it.
class RoomCodeBox extends StatelessWidget {
  const RoomCodeBox({super.key, required this.room});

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
          width: AppDimens.roomCodeBoxWidth,
          height: AppDimens.roomCodeBoxHeight,
          padding: EdgeInsets.symmetric(horizontal: AppDimens.space8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AppColors.brandSoft,
            borderRadius: BorderRadius.circular(AppDimens.radius16),
            border: Border.all(color: AppColors.borderBrandSoft),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      loc.room_code_title,
                      style: styles.caption.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(width: AppDimens.space4),
                    Icon3D(Icon3d.copy, size: AppDimens.icon16),
                  ],
                ),
                Text(
                  room.displayCode,
                  textDirection: TextDirection.ltr,
                  style: styles.h2.copyWith(color: AppColors.textBrand, fontSize: AppDimens.roomCodeBoxSize),
                ),
              ],
            ),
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
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.brandSoft,
                        borderRadius: BorderRadius.circular(AppDimens.radius16),
                        border: Border.all(color: AppColors.borderBrandSoft, width: AppDimens.cardBorder),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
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
                    ),
                  ),
                  SizedBox(width: AppDimens.space12),
                  ShareCodeButton(room: room, small: false),
                ],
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
