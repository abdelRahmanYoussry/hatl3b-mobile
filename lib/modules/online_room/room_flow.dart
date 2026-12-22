import 'package:flutter/widgets.dart';

import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/widgets/dialogs/choice_dialog.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../auth/account_flow.dart';
import '../create_game/new_game_page.dart';
import 'bloc/room_cubit.dart';
import 'room_page.dart';

/// The ways into a new game and into an online room, shared by the home and
/// «ألعابي».
abstract final class RoomFlow {
  /// Online rooms need the server (no env file = one phone only).
  static bool get available => di.isRegistered<RoomCubit>();

  /// «يلا نلعب»: one phone or online, then a room of one's own or a friend's.
  /// [categoryId] (a home card) starts picked. [replace] takes the place of
  /// the current page.
  static Future<void> newGame(BuildContext context, {String? categoryId, bool replace = false}) async {
    Future<void> form({required bool online}) {
      final args = NewGamePageParams(categoryId: categoryId, online: online);
      return replace
          ? Nav.createGame.replace<void>(context, args: args)
          : Nav.createGame.push<void>(context, args: args);
    }

    if (!available) return form(online: false);
    final loc = Loc.of(context);
    final mode = await Nav.choice.dialog<int>(
      context,
      args: ChoiceDialogParams(
        title: loc.choice_mode_title,
        subtitle: loc.choice_mode_subtitle,
        options: [
          ChoiceOption(icon: Icon3d.phone, title: loc.choice_offline, body: loc.choice_offline_body),
          ChoiceOption(icon: Icon3d.waitingPlayers, title: loc.choice_online, body: loc.choice_online_body),
        ],
      ),
    );
    if (mode == null || !context.mounted) return;
    if (mode == 0) return form(online: false);

    final room = await Nav.choice.dialog<int>(
      context,
      args: ChoiceDialogParams(
        title: loc.choice_online,
        subtitle: loc.choice_room_subtitle,
        options: [
          ChoiceOption(icon: Icon3d.newGame, title: loc.choice_create_room, body: loc.choice_create_room_body),
          ChoiceOption(icon: Icon3d.roomCode, title: loc.choice_join_room, body: loc.choice_join_room_body),
        ],
      ),
    );
    if (room == null || !context.mounted) return;
    if (room == 0) return form(online: true);
    if (!await AccountFlow.requireAccount(context) || !context.mounted) return;
    await (replace ? Nav.joinRoom.replace<void>(context) : Nav.joinRoom.push<void>(context));
  }

  /// The room [comeBack] is opening: its button shows it.
  static final ValueNotifier<String?> opening = ValueNotifier(null);

  /// Back to a room this player is in («كمّل أونلاين»). One at a time: on a
  /// slow connection more taps would open the room again over itself.
  static Future<void> comeBack(BuildContext context, String roomId) async {
    if (opening.value != null) return;
    opening.value = roomId;
    final cubit = di<RoomCubit>();
    final bool ok;
    try {
      ok = await cubit.comeBack(roomId);
    } finally {
      opening.value = null;
    }
    if (!context.mounted) return cubit.close();
    // The player went somewhere else meanwhile: nothing opens over it.
    final here = ModalRoute.of(context)?.isCurrent ?? true;
    if (!here || !ok) {
      final failure = cubit.state.action.failure;
      if (here && failure != null) context.showFailure(failure);
      await cubit.close();
      return;
    }
    await Nav.room.push<void>(context, args: RoomPageParams(cubit: cubit));
  }

  /// «تكمّلها أوفلاين؟»: there is no way back online.
  static Future<bool> confirmOffline(BuildContext context) {
    final loc = Loc.of(context);
    return Nav.alert(
      context,
      title: loc.room_offline_title,
      message: loc.room_offline_body,
      icon: Icon3d.phone,
      confirmLabel: loc.room_offline_action,
      primary: true,
    );
  }
}
