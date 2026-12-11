import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/forms/app_text_field.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../home/widgets/home_banner.dart';

/// The page every account screen shares (Figma `UI · Account`): the purple
/// stage, a back arrow at the top start, the guide (speech bubble over a 3D
/// mascot) on the start side and the white form card on the end side.
///
/// The card scrolls when the keyboard leaves it too little room.
class AccountStage extends StatelessWidget {
  const AccountStage({
    super.key,
    required this.title,
    required this.body,
    required this.mascot,
    required this.card,
    required this.onBack,
    this.guideFooter,
    this.decor = BannerDecor.plain,
  });

  final String title;
  final String body;
  final Icon3d mascot;
  final Widget card;
  final VoidCallback onBack;

  /// Under the mascot (e.g. «معندكش حساب؟ سجّل»).
  final Widget? guideFooter;
  final BannerDecor decor;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space16),
          child: HomeBanner(
            decor: decor,
            child: Stack(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(AppDimens.space16),
                        child: Column(
                          children: [
                            Expanded(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SpeechBubble(title: title, body: body),
                                    SizedBox(height: AppDimens.space8),
                                    Icon3D(mascot, size: AppDimens.accountMascot),
                                  ],
                                ),
                              ),
                            ),
                            ?guideFooter,
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: AppDimens.space24),
                      child: _FormCard(child: card),
                    ),
                  ],
                ),
                PositionedDirectional(
                  top: AppDimens.space16,
                  start: AppDimens.space16,
                  child: AppIconButton(
                    icon: Icon3d.arrowOrange,
                    tooltip: loc.back,
                    variant: AppIconButtonVariant.onBrand,
                    onPressed: onBack,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The white card (Figma `Form card`): 372 wide, padding 20, gap 12, a soft
/// shadow, centered on the stage's height and scrolling when short.
class _FormCard extends StatelessWidget {
  const _FormCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppDimens.accountCardWidth,
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: AppDimens.space16),
          child: Container(
            padding: EdgeInsets.all(AppDimens.space20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radius24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.softCardShadow,
                  offset: Offset(0, AppDimens.space8),
                  blurRadius: AppDimens.space12,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// The guide's white speech bubble (Figma `Speech bubble`): an H2 title over
/// a muted caption, a 3D card edge, and a tail pointing at the mascot.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    final tail = AppDimens.bubbleTail;
    return Padding(
      padding: EdgeInsets.only(bottom: tail / 2),
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: -tail / 2,
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: tail,
                height: tail,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(color: AppColors.cardEdge, offset: Offset(AppDimens.edge3d * .7, AppDimens.edge3d * .7)),
                  ],
                ),
              ),
            ),
          ),
          Container(
            constraints: BoxConstraints(maxWidth: AppDimens.accountBubbleMaxWidth),
            padding: EdgeInsets.symmetric(horizontal: AppDimens.space20, vertical: AppDimens.space12 + 2),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radius20),
              boxShadow: [BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: styles.h2.copyWith(color: AppColors.textBrand),
                ),
                SizedBox(height: AppDimens.space4),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: styles.caption.copyWith(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The sign-up progress (Figma `Progress`): four 8-high bars, filled yellow
/// from the start up to [step].
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step, this.total = 4});

  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Loc.of(context).signup_step(step, total),
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            if (i > 1) SizedBox(width: AppDimens.stepBarGap),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                height: AppDimens.stepBarHeight,
                decoration: BoxDecoration(
                  color: i <= step ? AppColors.actionPrimary : AppColors.border,
                  borderRadius: BorderRadius.circular(AppDimens.stepBarHeight / 2),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A password [AppTextField] suffix: the eye that shows / hides it.
class PasswordEye extends StatelessWidget {
  const PasswordEye({super.key, required this.hidden, required this.onPressed});

  /// As the field's [AppTextField.leading] (Figma: the eye sits where the
  /// other fields have their icon).

  final bool hidden;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return Semantics(
      button: true,
      label: hidden ? loc.password_show : loc.password_hide,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsetsDirectional.only(start: AppDimens.space16, end: AppDimens.space12),
          child: Icon3D(hidden ? Icon3d.eyeOff : Icon3d.eye, size: AppDimens.icon24),
        ),
      ),
    );
  }
}
