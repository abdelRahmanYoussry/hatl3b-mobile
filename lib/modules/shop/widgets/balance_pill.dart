import 'package:flutter/material.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/pressable_3d.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../games_store/models/game_balance.dart';

/// The games left, next to the settings button when signed in (Figma
/// `Balance Pill`).
class BalancePill extends StatelessWidget {
  const BalancePill({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  /// «جيم مجاني» while only the free game is left, else «3 جيمات».
  static String labelFor(Loc loc, GameBalance balance) => balance.paidGames <= 0 && balance.freeGames > 0
      ? loc.home_free_game
      : loc.home_games_count(balance.total);

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.of(context).label.copyWith(color: AppColors.textOnYellow);
    return Pressable3D(
      onPressed: onPressed,
      face: AppColors.actionPrimary,
      edge: AppColors.actionPrimaryEdge,
      radius: AppDimens.radius12,
      showDisabledEdge: true,
      child: Container(
        height: AppDimens.pill40,
        padding: EdgeInsetsDirectional.only(start: AppDimens.space8, end: AppDimens.space12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon3D(Icon3d.pack3, size: AppDimens.balanceIcon),
            SizedBox(width: AppDimens.balanceGap),
            Text(label, style: style),
          ],
        ),
      ),
    );
  }
}
