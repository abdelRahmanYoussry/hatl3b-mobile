import 'package:flutter/material.dart';

import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../icons/icon_3d.dart';

/// Banner tones (Figma `Banner`).
enum BannerTone {
  brand(AppColors.primary, AppColors.actionSecondaryEdge, AppColors.textOnBrand),
  soft(AppColors.brandSoft, AppColors.cardEdge, AppColors.textBrand),
  alert(AppColors.actionAlert, AppColors.actionAlertEdge, AppColors.textOnBrand);

  const BannerTone(this.face, this.edge, this.foreground);

  final Color face;
  final Color edge;
  final Color foreground;
}

/// Floating 56-high pill for helper notices on the question screen (two
/// answers, bench, bounce back, ambush armed): the text and a 32 3D icon in a
/// white badge.
class AppBanner extends StatelessWidget {
  const AppBanner({super.key, required this.text, required this.icon, this.tone = BannerTone.brand});

  final String text;
  final Icon3d icon;
  final BannerTone tone;

  @override
  Widget build(BuildContext context) {
    final badge = AppDimens.pill40 + AppDimens.space4;
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsets.only(bottom: AppDimens.edge3d),
        child: Container(
          height: AppDimens.buttonL,
          padding: EdgeInsetsDirectional.only(start: AppDimens.space16, end: AppDimens.space8),
          decoration: BoxDecoration(
            color: tone.face,
            borderRadius: BorderRadius.circular(AppDimens.radiusFull),
            boxShadow: [BoxShadow(color: tone.edge, offset: Offset(0, AppDimens.edge3d))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.of(context).label.copyWith(color: tone.foreground),
                ),
              ),
              SizedBox(width: AppDimens.space8),
              Container(
                width: badge,
                height: badge,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
                child: Icon3D(icon, size: AppDimens.icon32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
