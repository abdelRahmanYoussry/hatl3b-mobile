import 'package:flutter/material.dart';

import '../../localization/gen/loc.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../buttons/pressable_3d.dart';
import '../icons/icon_3d.dart';

/// One card of a [ChoiceDialog].
class ChoiceOption {
  const ChoiceOption({required this.icon, required this.title, required this.body});

  final Icon3d icon;
  final String title;
  final String body;
}

/// Route arguments for `Nav.choice`.
class ChoiceDialogParams {
  const ChoiceDialogParams({required this.title, required this.subtitle, required this.options});

  final String title;
  final String subtitle;
  final List<ChoiceOption> options;
}

/// A question with big cards to tap (Figma `Mode dialog` / `Choice Card`:
/// offline or online, create or join). Pops the index of the tapped card.
class ChoiceDialog extends StatelessWidget {
  const ChoiceDialog({super.key, required this.params});

  final ChoiceDialogParams params;

  @override
  Widget build(BuildContext context) {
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
        constraints: BoxConstraints(maxWidth: AppDimens.choiceDialogWidth),
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: AppDimens.space20, vertical: AppDimens.space16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(params.title, style: styles.h2),
                        Text(params.subtitle, style: styles.caption.copyWith(color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: Loc.of(context).close,
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon3D(Icon3d.close, size: AppDimens.balanceIcon),
                  ),
                ],
              ),
              SizedBox(height: AppDimens.space12),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, option) in params.options.indexed) ...[
                      if (i > 0) SizedBox(width: AppDimens.space16),
                      Expanded(
                        child: _ChoiceCard(option: option, onTap: () => Navigator.of(context).pop(i)),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.option, required this.onTap});

  final ChoiceOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Semantics(
      button: true,
      child: Pressable3D(
        onPressed: onTap,
        face: AppColors.surface,
        edge: AppColors.cardEdge,
        border: AppColors.border,
        radius: AppDimens.radius20,
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppDimens.space16, AppDimens.space24, AppDimens.space16, AppDimens.space20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon3D(option.icon, size: AppDimens.choiceIcon),
              SizedBox(height: AppDimens.space12),
              Text(option.title, textAlign: TextAlign.center, style: styles.h2),
              SizedBox(height: AppDimens.space4),
              Text(
                option.body,
                textAlign: TextAlign.center,
                style: styles.caption.copyWith(color: AppColors.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
