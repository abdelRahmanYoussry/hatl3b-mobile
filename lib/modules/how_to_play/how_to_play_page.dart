import 'package:flutter/material.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../../core/widgets/layout/app_page.dart';

/// S09 · How to play: the five steps on the start side, the five helpers
/// (with when each one is used) on the end side.
class HowToPlayPage extends StatelessWidget {
  const HowToPlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    return AppPage(
      title: loc.how_to_play,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: AppDimens.howToPlayStepsWidth, child: const _Steps()),
          SizedBox(width: AppDimens.space16),
          const Expanded(child: _Helpers()),
        ],
      ),
    );
  }
}

/// Fits [child] at the card's full width and shrinks it all together when
/// a short phone has no room: the page never scrolls.
class _FitCard extends StatelessWidget {
  const _FitCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      child: Padding(
        padding: EdgeInsets.all(AppDimens.space16),
        child: LayoutBuilder(
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(width: constraints.maxWidth, child: child),
          ),
        ),
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final steps = [loc.htp_step_1, loc.htp_step_2, loc.htp_step_3, loc.htp_step_4, loc.htp_step_5];
    return _FitCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.htp_steps_title, style: styles.h3),
          // The same 16 between every step, each on one line.
          for (var i = 0; i < steps.length; i++) ...[
            SizedBox(height: AppDimens.space16),
            Row(
              children: [
                Container(
                  width: AppDimens.howToPlayBadge,
                  height: AppDimens.howToPlayBadge,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  // Numbers are Western digits in both languages.
                  child: Text('${i + 1}', style: styles.caption.copyWith(color: AppColors.textOnBrand)),
                ),
                SizedBox(width: AppDimens.space8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(steps[i], maxLines: 1, style: styles.body.copyWith(color: AppColors.textSecondary)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

typedef _Helper = ({Icon3d icon, String name, String what, String when});

class _Helpers extends StatelessWidget {
  const _Helpers();

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final List<_Helper> helpers = [
      (
        icon: Icon3d.callFriend,
        name: loc.helper_call_friend_name,
        what: loc.htp_call_friend,
        when: loc.htp_after_question,
      ),
      (icon: Icon3d.ambush, name: loc.helper_ambush_name, what: loc.htp_ambush, when: loc.htp_before_pick),
      (
        icon: Icon3d.twoAnswers,
        name: loc.helper_two_answers_name,
        what: loc.htp_two_answers,
        when: loc.htp_after_question,
      ),
      (icon: Icon3d.bench, name: loc.helper_bench_player_name, what: loc.htp_bench, when: loc.htp_on_other_question),
      (
        icon: Icon3d.bounceBack,
        name: loc.helper_bounce_back_name,
        what: loc.htp_bounce_back,
        when: loc.htp_after_question,
      ),
    ];
    return _FitCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(loc.htp_helpers_title, style: styles.h3),
          SizedBox(height: AppDimens.space8),
          // Four columns, each starting on one line: the icons, the names,
          // the descriptions, and the «when» tags.
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: IntrinsicColumnWidth(),
              1: IntrinsicColumnWidth(),
              2: FlexColumnWidth(),
              3: IntrinsicColumnWidth(),
            },
            children: [
              for (final h in helpers)
                TableRow(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: AppDimens.space8),
                      child: Icon3D(h.icon, size: AppDimens.balanceIcon),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: AppDimens.space8, end: AppDimens.space12),
                      child: Text(h.name, style: styles.label.copyWith(color: AppColors.textPrimary)),
                    ),
                    Text(h.what, style: styles.caption.copyWith(color: AppColors.textMuted)),
                    Padding(
                      padding: EdgeInsetsDirectional.only(start: AppDimens.space12),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: AppDimens.space8, vertical: AppDimens.space4 / 2),
                          decoration: const BoxDecoration(
                            color: AppColors.brandSoft,
                            borderRadius: BorderRadius.all(Radius.circular(AppDimens.radiusFull)),
                          ),
                          child: Text(h.when, style: styles.caption.copyWith(color: AppColors.textBrand)),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
