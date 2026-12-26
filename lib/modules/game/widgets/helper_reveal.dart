import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/sound/sound_player.dart';
import '../../../core/config/game_config.dart';
import '../../../core/di/di.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../bloc/game_cubit.dart';
import '../models/pending_move.dart';
import 'helper_presentation.dart';
import 'lifeline_reveal_motion.dart';
import 'player_seat.dart';

class HelperRevealParams {
  const HelperRevealParams({required this.side, required this.teamName, required this.helper, this.confirm = false});

  final TeamSide side;
  final String teamName;
  final HelperId helper;

  /// Asks first: «استخدمها» pops true, X or a tap outside pops false. The
  /// card stays until the players choose.
  final bool confirm;
}

class BenchPickerParams {
  const BenchPickerParams({required this.team, required this.teamName, required this.players});

  /// The other team, whose player sits out.
  final TeamSide team;
  final String teamName;
  final List<BenchOption> players;

  /// An online room: the question hides on that player's phone.
  bool get online => players.any((p) => p.connected != null);
}

/// The card a used helper drops on the screen (Figma `Lifeline reveal`).
/// Goes away by itself after [HelperRevealCard.stay] or on a tap.
Future<void> showHelperReveal(BuildContext context, {required TeamSide side, required HelperId helper}) {
  final name = context.read<GameCubit>().state.round!.team(side).name;
  return Nav.helperReveal.dialog<void>(
    context,
    args: HelperRevealParams(side: side, teamName: name, helper: helper),
    ownMotion: true,
  );
}

/// The helper's card with «استخدمها» and X, before it is used. True when
/// the players chose to use it; the helper counts as used only then.
Future<bool> confirmHelper(BuildContext context, {required TeamSide side, required HelperId helper}) async {
  final name = context.read<GameCubit>().state.round!.team(side).name;
  final used = await Nav.helperReveal.dialog<bool>(
    context,
    args: HelperRevealParams(side: side, teamName: name, helper: helper, confirm: true),
    ownMotion: true,
  );
  return used ?? false;
}

/// «كلّم صاحبك»: the card with the countdown, «ابدأ» then «إنهاء». Closes by
/// itself when the countdown is over, or with its X or a tap outside it. The
/// helper counts as used only once «ابدأ» is pressed.
Future<void> showCallFriend(BuildContext context) async {
  final cubit = context.read<GameCubit>()..callFriendCardOpened(open: true);
  await Nav.callFriend.dialog<void>(context, args: cubit, barrierDismissible: false, ownMotion: true);
  cubit
    ..endCallFriend()
    ..callFriendCardOpened(open: false);
}

/// The white card shared by the helper reveals.
class _RevealCard extends StatelessWidget {
  const _RevealCard({
    required this.side,
    required this.teamName,
    required this.child,
    this.icon,
    this.absorbTaps = false,
  });

  final TeamSide side;
  final String teamName;
  final Icon3d? icon;
  final Widget child;

  /// True when a tap on the card must not reach the close-on-tap behind it.
  final bool absorbTaps;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final isA = side == TeamSide.a;
    final color = isA ? AppColors.teamA : AppColors.teamB;
    // Shrinks on short screens instead of overflowing.
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space16),
          child: Material(
            type: MaterialType.transparency,
            child: GestureDetector(
              behavior: absorbTaps ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
              onTap: absorbTaps ? () {} : null,
              // No X: a tap outside the card closes it.
              child: _card(styles, isA, color),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(AppTextStyles styles, bool isA, Color color) {
    return Container(
      width: AppDimens.revealCardWidth,
      padding: EdgeInsets.all(AppDimens.space12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        border: Border.all(color: color, width: AppDimens.teamAvatarBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Container(
              height: AppDimens.revealIcon + AppDimens.space8,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isA ? AppColors.teamASoft : AppColors.teamBSoft,
                borderRadius: BorderRadius.circular(AppDimens.radius16),
              ),
              child: Icon3D(icon!, size: AppDimens.revealIcon),
            ),
            SizedBox(height: AppDimens.space12),
          ],
          Container(
            padding: EdgeInsets.symmetric(horizontal: AppDimens.space12, vertical: AppDimens.space4 / 2),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppDimens.radiusFull)),
            child: Text(teamName, style: styles.label.copyWith(color: AppColors.onTeamA)),
          ),
          SizedBox(height: AppDimens.space8),
          child,
        ],
      ),
    );
  }
}

class HelperRevealCard extends StatefulWidget {
  const HelperRevealCard({super.key, required this.params});

  /// The whole Figma motion, exit included.
  static const stay = LifelineRevealMotion.duration;

  final HelperRevealParams params;

  @override
  State<HelperRevealCard> createState() => _HelperRevealCardState();
}

class _HelperRevealCardState extends State<HelperRevealCard> {
  bool _closed = false;

  void _close([bool used = false]) {
    if (_closed || !mounted) return;
    _closed = true;
    // A used helper has its own sound (GameSounds); closing it unused does not.
    if (!used) SoundPlayer.playEffect(SoundEffect.helperExit);
    // Only this card: something may have opened over it since (a friend call).
    final route = ModalRoute.of(context);
    if (route == null || route.isCurrent) {
      Navigator.of(context).maybePop(used);
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final p = widget.params;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: LifelineRevealMotion(
        exits: !p.confirm,
        onDone: p.confirm ? null : _close,
        child: _RevealCard(
          side: p.side,
          teamName: p.teamName,
          icon: p.helper.icon3d,
          absorbTaps: p.confirm,
          child: Column(
            children: [
              Text(p.helper.localizedName(loc), style: styles.h2),
              SizedBox(height: AppDimens.space4),
              Text(
                p.helper.localizedDescription(loc, di<GameConfig>()),
                textAlign: TextAlign.center,
                style: styles.caption.copyWith(color: AppColors.textSecondary),
              ),
              if (p.confirm) ...[
                SizedBox(height: AppDimens.space16),
                AppButton(
                  label: loc.helper_use,
                  icon: p.helper.icon3d,
                  size: AppButtonSize.medium,
                  expand: true,
                  onPressed: () => _close(true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// «كلّم صاحبك» (Figma `كلّم صاحبك reveal` / `running`).
class CallFriendCard extends StatelessWidget {
  const CallFriendCard({super.key});

  static String clock(int seconds) =>
      '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final total = di<GameConfig>().callFriendSeconds;
    return BlocConsumer<GameCubit, GameState>(
      listenWhen: (a, b) => (a.active?.isCallFriendActive ?? false) && !(b.active?.isCallFriendActive ?? false),
      listener: (context, _) => Navigator.of(context).maybePop(),
      builder: (context, state) {
        // Before «ابدأ» the helper is not used yet: the full countdown shows.
        final left = state.active?.callFriendRemainingSeconds ?? total;
        final running = state.callFriendRunning;
        final canAct = state.canAct;
        final cubit = context.read<GameCubit>();
        void close() => Navigator.of(context).maybePop();
        // A tap outside the card closes it too.
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: close,
          child: LifelineRevealMotion(
            exits: false,
            child: _RevealCard(
              side: state.turn ?? TeamSide.a,
              teamName: state.round!.team(state.turn ?? TeamSide.a).name,
              absorbTaps: true,
              child: Column(
                children: [
                  Text(HelperId.callFriend.localizedName(loc), style: styles.h2),
                  SizedBox(height: AppDimens.space4),
                  Text(
                    running ? loc.call_friend_running : loc.call_friend_ready,
                    textAlign: TextAlign.center,
                    style: styles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                  SizedBox(height: AppDimens.space16),
                  SizedBox.square(
                    dimension: AppDimens.callFriendRing,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CircularProgressIndicator(
                          value: total == 0 ? 0 : left / total,
                          strokeWidth: AppDimens.callFriendStroke,
                          color: AppColors.accent,
                          backgroundColor: AppColors.brandSoft,
                        ),
                        Center(child: Text(clock(left), style: styles.h2)),
                      ],
                    ),
                  ),
                  SizedBox(height: AppDimens.space16),
                  AppButton(
                    // Online, the players wait for the owner's «ابدأ».
                    label: running
                        ? (canAct ? loc.call_friend_end : loc.back_to_question)
                        : canAct
                        ? loc.call_friend_start
                        : loc.call_friend_waiting(state.room?.ownerName ?? ''),
                    icon: running || !canAct ? null : Icon3d.callFriend,
                    variant: running || !canAct ? AppButtonVariant.soft : AppButtonVariant.primary,
                    size: AppButtonSize.medium,
                    expand: true,
                    keepFaceWhenDisabled: true,
                    waiting:
                        !running &&
                        (state.waitsFor(MoveKind.callCard) || state.waitsFor(MoveKind.helper, HelperId.callFriend)),
                    onPressed: !canAct
                        ? null
                        : running
                        ? close
                        : () {
                            if (cubit.useHelper(HelperId.callFriend)) cubit.startCallFriend();
                          },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// «مين من الفريق ... يقعد على جنب؟» (Figma P08): one of the other team's
/// players; pops their [BenchOption.id]. Online, a tap on the player is enough
/// (Figma `ON35`).
class BenchPickerDialog extends StatefulWidget {
  const BenchPickerDialog({super.key, required this.params});

  final BenchPickerParams params;

  @override
  State<BenchPickerDialog> createState() => _BenchPickerDialogState();
}

class _BenchPickerDialogState extends State<BenchPickerDialog> {
  String? _picked;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    if (widget.params.online) return _online(context, loc, styles);
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: BorderSide(color: AppColors.focus, width: AppDimens.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.splitDialogWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // No X: «إلغاء» below closes it.
              Text(loc.bench_pick_title(widget.params.teamName), style: styles.h3),
              Text(loc.bench_pick_body, style: styles.caption.copyWith(color: AppColors.textSecondary)),
              SizedBox(height: AppDimens.space16),
              Wrap(
                spacing: AppDimens.space8,
                runSpacing: AppDimens.space8,
                children: [
                  for (final (:id, :name) in widget.params.players.map((p) => (id: p.id, name: p.name)))
                    ChoiceChip(
                      label: Text(name),
                      selected: _picked == id,
                      showCheckmark: false,
                      labelStyle: styles.button.copyWith(
                        color: _picked == id ? AppColors.textOnBrand : AppColors.textBrand,
                      ),
                      selectedColor: AppColors.chipSelected,
                      backgroundColor: AppColors.chipDefault,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _picked = id),
                    ),
                ],
              ),
              SizedBox(height: AppDimens.space16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: loc.confirm,
                      icon: Icon3d.check,
                      size: AppButtonSize.medium,
                      expand: true,
                      onPressed: _picked == null ? null : () => Navigator.of(context).pop(_picked),
                    ),
                  ),
                  SizedBox(width: AppDimens.space12),
                  Expanded(
                    child: AppButton(
                      label: loc.cancel,
                      variant: AppButtonVariant.soft,
                      size: AppButtonSize.medium,
                      expand: true,
                      onPressed: () => Navigator.of(context).pop(),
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

  Widget _online(BuildContext context, Loc loc, AppTextStyles styles) {
    final p = widget.params;
    return Dialog(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: AppDimens.space16, vertical: AppDimens.space8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radius24),
        side: BorderSide(color: AppColors.focus, width: AppDimens.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: AppDimens.splitDialogWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(AppDimens.space24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(child: Icon3D(Icon3d.bench, size: AppDimens.icon40)),
              SizedBox(height: AppDimens.space8),
              Text(loc.room_bench_title, textAlign: TextAlign.center, style: styles.h2),
              SizedBox(height: AppDimens.space4),
              Text(
                loc.room_bench_body(p.teamName),
                textAlign: TextAlign.center,
                style: styles.body.copyWith(color: AppColors.textSecondary),
              ),
              SizedBox(height: AppDimens.space12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppDimens.space16,
                runSpacing: AppDimens.space8,
                children: [
                  for (final player in p.players)
                    PlayerSeat(
                      team: p.team,
                      name: player.name,
                      connected: player.connected ?? true,
                      onTap: () => Navigator.of(context).pop(player.id),
                    ),
                ],
              ),
              SizedBox(height: AppDimens.space12),
              AppButton(
                label: loc.cancel,
                variant: AppButtonVariant.soft,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
