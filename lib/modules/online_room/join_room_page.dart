import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/di.dart';
import '../../core/localization/failure_message.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../auth/widgets/account_stage.dart';
import '../auth/widgets/code_input.dart';
import '../home/widgets/home_banner.dart';
import 'bloc/room_cubit.dart';
import 'models/room.dart';
import 'room_page.dart';

/// «ادخل الأوضة!» (Figma `ON06`–`ON08`): the 6 digits of the room's code. A
/// wrong code says why under the boxes, until it is changed.
class JoinRoomPage extends StatefulWidget {
  const JoinRoomPage({super.key});

  @override
  State<JoinRoomPage> createState() => _JoinRoomPageState();
}

class _JoinRoomPageState extends State<JoinRoomPage> {
  final _cubit = di<RoomCubit>();
  bool _entered = false;
  String _code = '';

  /// The code the server refused.
  String? _refused;

  @override
  void dispose() {
    // Once in, the room's page owns it.
    if (!_entered) _cubit.close();
    super.dispose();
  }

  bool get _full => _code.length == Room.codeLength;

  Future<void> _join() async {
    if (!_full || _cubit.state.action.loading) return;
    final code = _code;
    final ok = await _cubit.join(code);
    if (!mounted) return;
    if (!ok) return setState(() => _refused = code);
    _entered = true;
    await Nav.room.replace<void>(context, args: RoomPageParams(cubit: _cubit, joined: true));
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    return AccountStage(
      title: loc.room_join_title,
      body: loc.room_join_body,
      mascot: Icon3d.roomCode,
      decor: BannerDecor.sparks,
      onBack: () => Navigator.of(context).pop(),
      card: BlocBuilder<RoomCubit, RoomState>(
        bloc: _cubit,
        builder: (context, state) {
          final refused = _refused != null && _refused == _code;
          final failure = refused ? state.action.failure : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(loc.room_join_hint, style: styles.label.copyWith(color: AppColors.textSecondary)),
              SizedBox(height: AppDimens.space12),
              CodeInput(length: Room.codeLength, error: refused, onChanged: (code) => setState(() => _code = code)),
              if (failure != null) ...[
                SizedBox(height: AppDimens.space8),
                Text(
                  failure.localized(context),
                  textAlign: TextAlign.center,
                  style: styles.caption.copyWith(color: AppColors.error),
                ),
              ],
              SizedBox(height: AppDimens.space12),
              AppButton(
                label: loc.room_join_action,
                icon: Icon3d.check,
                expand: true,
                loading: state.action.loading,
                onPressed: _full && !refused ? _join : null,
              ),
            ],
          );
        },
      ),
    );
  }
}
