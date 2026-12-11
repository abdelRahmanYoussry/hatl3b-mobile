import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/navigation/nav.dart';
import '../../core/theme/extensions/app_text_styles.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/buttons/app_icon_button.dart';
import '../../core/widgets/icons/icon_3d.dart';
import '../home/bloc/home_cubit.dart';
import '../home/widgets/category_wheel.dart';
import '../home/widgets/home_banner.dart';

/// «جيمك الأول عليه هدية!» (Figma A0): shown to a guest who starts a game.
/// Pops `true` once they sign up or log in, `false` on the X.
class FreeGameGatePage extends StatelessWidget {
  const FreeGameGatePage({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final categories = context.select((HomeCubit c) => c.state.categories.data);

    Future<void> open(Nav page) async {
      final done = await page.push<bool>(context);
      if (done == true && context.mounted) Navigator.of(context).pop(true);
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(AppDimens.space16),
          child: HomeBanner(
            child: Stack(
              children: [
                PositionedDirectional(
                  top: -AppDimens.space8,
                  start: -AppDimens.space8,
                  child: Transform.flip(
                    flipX: rtl,
                    child: Icon3D(Icon3d.celebration, size: AppDimens.icon72),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsDirectional.only(start: AppDimens.space24, end: AppDimens.space12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: AppDimens.homeActionsWidth,
                        child: Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.symmetric(vertical: AppDimens.space16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                HomeLogo(width: AppDimens.gateLogoWidth),
                                SizedBox(height: AppDimens.space8),
                                Text(
                                  loc.gate_title,
                                  textAlign: TextAlign.center,
                                  style: styles.h1.copyWith(color: AppColors.textOnBrand),
                                ),
                                SizedBox(height: AppDimens.space8),
                                Text(
                                  loc.gate_body,
                                  textAlign: TextAlign.center,
                                  style: styles.caption.copyWith(color: AppColors.textOnBrandSoft),
                                ),
                                SizedBox(height: AppDimens.space16),
                                AppButton(
                                  label: loc.gate_sign_up,
                                  icon: Icon3d.newGame,
                                  expand: true,
                                  onPressed: () => open(Nav.signUp),
                                ),
                                SizedBox(height: AppDimens.space12),
                                AppButton(
                                  label: loc.gate_have_account,
                                  variant: AppButtonVariant.soft,
                                  size: AppButtonSize.medium,
                                  expand: true,
                                  onPressed: () => open(Nav.signIn),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: SizedBox(
                            height: AppDimens.homeStageHeight,
                            child: FittedBox(
                              child: CategoryWheel(categories: categories, ribbon: loc.gate_ribbon),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                PositionedDirectional(
                  top: AppDimens.space16,
                  end: AppDimens.space16,
                  child: AppIconButton(
                    icon: Icon3d.closeOrange,
                    tooltip: loc.close,
                    variant: AppIconButtonVariant.onBrand,
                    onPressed: () => Navigator.of(context).pop(false),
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
