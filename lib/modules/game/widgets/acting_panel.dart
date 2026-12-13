import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/theme/tokens/app_images.dart';
import '../../../core/widgets/icons/icon_3d.dart';

/// The acting question (Figma `Board Q · Acting`): a dark stage with the QR
/// code that holds the word. Only the actor scans it; once they have seen
/// it, «الممثل شاف الكلمة» on the side starts the timer (Figma `Scanned`).
class ActingPanel extends StatelessWidget {
  const ActingPanel({super.key, required this.word, required this.categoryName, required this.ready});

  final String word;
  final String categoryName;
  final bool ready;

  /// The doodles of `Decor / Acting · Wide`, as (image, x, y, size, turns)
  /// over the stage, kept off the middle band.
  static const _doodles = [
    (AppImages.actingClapper, 0.30, 0.06, 22.0, 0.033),
    (AppImages.actingPopcorn, 0.38, 0.80, 22.0, -0.028),
    (AppImages.actingReel, 0.31, 0.78, 20.0, 0.0),
    (AppImages.actingStar, 0.42, 0.07, 16.0, -0.039),
    (AppImages.actingTicket, 0.53, 0.03, 22.0, 0.022),
    (AppImages.actingCamera, 0.66, 0.86, 22.0, -0.017),
    (AppImages.actingFilm, 0.90, 0.81, 20.0, -0.033),
    (AppImages.actingStar, 0.74, 0.89, 14.0, 0.028),
    (AppImages.actingTicket, 0.01, 0.84, 20.0, -0.05),
  ];

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final onDark = AppColors.textOnBrand;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppDimens.radius16),
      child: ColoredBox(
        color: AppColors.dark,
        child: LayoutBuilder(
          builder: (context, box) => Stack(
            children: [
              for (final (image, x, y, size, turns) in _doodles)
                PositionedDirectional(
                  start: box.maxWidth * x,
                  top: box.maxHeight * y,
                  child: Transform.rotate(
                    angle: turns * 2 * 3.1415926535,
                    child: SvgPicture.asset(image, width: size, height: size),
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppDimens.space24, vertical: AppDimens.space16),
                child: Row(
                  children: [
                    if (ready)
                      Icon3D(Icon3d.theater, size: AppDimens.revealIcon)
                    else
                      Container(
                        padding: EdgeInsets.all(AppDimens.space8),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppDimens.radius12),
                        ),
                        child: Semantics(
                          label: loc.acting_body,
                          image: true,
                          child: QrImageView(
                            data: word,
                            size: AppDimens.actingQr - AppDimens.space16,
                            padding: EdgeInsets.zero,
                            eyeStyle: const QrEyeStyle(eyeShape: QrEyeShape.square, color: AppColors.dark),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.dark,
                            ),
                          ),
                        ),
                      ),
                    SizedBox(width: AppDimens.space24),
                    // The text shrinks on short screens instead of overflowing.
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, text) => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: SizedBox(
                            width: text.maxWidth,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppDimens.space8,
                                    vertical: AppDimens.space4 / 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.actionPrimary,
                                    borderRadius: BorderRadius.circular(AppDimens.radiusFull),
                                  ),
                                  child: Text(
                                    '${loc.acting_chip} · $categoryName',
                                    style: styles.caption.copyWith(color: AppColors.textOnYellow),
                                  ),
                                ),
                                SizedBox(height: AppDimens.space12),
                                Text(
                                  ready ? loc.acting_go_title : loc.acting_title,
                                  style: styles.h2.copyWith(color: onDark),
                                ),
                                SizedBox(height: AppDimens.space4),
                                Text(
                                  ready ? loc.acting_go_body : loc.acting_body,
                                  style: styles.body.copyWith(color: onDark.withValues(alpha: 0.85)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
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
