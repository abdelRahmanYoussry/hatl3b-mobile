import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
import 'helper_presentation.dart';

class HelperRevealParams {
  const HelperRevealParams({required this.side, required this.teamName, required this.helper});

  final TeamSide side;
  final String teamName;
  final HelperId helper;
}

class BenchPickerParams {
  const BenchPickerParams({required this.teamName, required this.players});

  /// The other team, whose player sits out.
  final String teamName;
  final List<String> players;
}

/// The card a used helper drops on the screen (Figma `Lifeline reveal`).
/// Goes away by itself after [HelperRevealCard.stay] or on a tap.
Future<void> showHelperReveal(BuildContext context, {required TeamSide side, required HelperId helper}) {
  final name = context.read<GameCubit>().state.round!.team(side).name;
  return Nav.helperReveal.dialog<void>(
    context,
    args: HelperRevealParams(side: side, teamName: name, helper: helper),
  );
}

/// «كلّم صاحبك»: the card with the countdown, «ابدأ» then «إنهاء». Closes by
/// itself when the countdown is over.
Future<void> showCallFriend(BuildContext context) async {
  final cubit = context.read<GameCubit>();
  await Nav.callFriend.dialog<void>(context, args: cubit, barrierDismissible: false);
  cubit.endCallFriend();
}

/// The white card shared by the helper reveals.
class _RevealCard extends StatelessWidget {
  const _RevealCard({required this.side, required this.teamName, required this.child, this.icon});

  final TeamSide side;
  final String teamName;
  final Icon3d? icon;
  final Widget child;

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
            child: Container(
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
            ),
          ),
        ),
      ),
    );
  }
}

class HelperRevealCard extends StatefulWidget {
  const HelperRevealCard({super.key, required this.params});

  static const stay = Duration(seconds: 2);

  final HelperRevealParams params;

  @override
  State<HelperRevealCard> createState() => _HelperRevealCardState();
}

class _HelperRevealCardState extends State<HelperRevealCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(HelperRevealCard.stay, _close);
  }

  void _close() {
    _timer?.cancel();
    if (mounted) Navigator.of(context).maybePop();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final p = widget.params;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _close,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.6, end: 1),
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
        child: _RevealCard(
          side: p.side,
          teamName: p.teamName,
          icon: p.helper.icon3d,
          child: Column(
            children: [
              Text(p.helper.localizedName(loc), style: styles.h2),
              SizedBox(height: AppDimens.space4),
              Text(
                p.helper.localizedDescription(loc, di<GameConfig>()),
                textAlign: TextAlign.center,
                style: styles.caption.copyWith(color: AppColors.textSecondary),
              ),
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
        final left = state.active?.callFriendRemainingSeconds ?? 0;
        final running = state.callFriendRunning;
        final cubit = context.read<GameCubit>();
        return _RevealCard(
          side: state.turn ?? TeamSide.a,
          teamName: state.round!.team(state.turn ?? TeamSide.a).name,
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
                label: running ? loc.call_friend_end : loc.call_friend_start,
                icon: running ? null : Icon3d.callFriend,
                variant: running ? AppButtonVariant.soft : AppButtonVariant.primary,
                size: AppButtonSize.medium,
                expand: true,
                onPressed: running ? () => Navigator.of(context).maybePop() : cubit.startCallFriend,
              ),
            ],
          ),
        );
      },
    );
  }
}

/// «مين من الفريق ... يقعد على جنب؟» (Figma P08): one of the other team's
/// players; pops the name.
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
              Row(
                children: [
                  Expanded(child: Text(loc.bench_pick_title(widget.params.teamName), style: styles.h3)),
                  IconButton(
                    tooltip: loc.close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon3D(Icon3d.close, size: AppDimens.icon32),
                  ),
                ],
              ),
              Text(loc.bench_pick_body, style: styles.caption.copyWith(color: AppColors.textSecondary)),
              SizedBox(height: AppDimens.space16),
              Wrap(
                spacing: AppDimens.space8,
                runSpacing: AppDimens.space8,
                children: [
                  for (final name in widget.params.players)
                    ChoiceChip(
                      label: Text(name),
                      selected: _picked == name,
                      showCheckmark: false,
                      labelStyle: styles.button.copyWith(
                        color: _picked == name ? AppColors.textOnBrand : AppColors.textBrand,
                      ),
                      selectedColor: AppColors.chipSelected,
                      backgroundColor: AppColors.chipDefault,
                      side: BorderSide.none,
                      shape: const StadiumBorder(),
                      onSelected: (_) => setState(() => _picked = name),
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
}
