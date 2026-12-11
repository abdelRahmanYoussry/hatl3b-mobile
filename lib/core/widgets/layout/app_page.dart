import 'package:flutter/material.dart';

import '../../localization/gen/loc.dart';
import '../../theme/extensions/app_text_styles.dart';
import '../../theme/tokens/app_colors.dart';
import '../../theme/tokens/app_dimens.dart';
import '../buttons/app_icon_button.dart';
import '../icons/icon_3d.dart';

/// A plain inner page (Settings, How to play, Terms): a back button and the
/// title on top (Figma `Header`), then [body] filling the rest.
class AppPage extends StatelessWidget {
  const AppPage({super.key, required this.title, required this.body});

  final String title;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final styles = AppTextStyles.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppDimens.space16,
            AppDimens.space12,
            AppDimens.space16,
            AppDimens.space16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: AppDimens.buttonM,
                child: Row(
                  children: [
                    AppIconButton(
                      icon: Icon3d.arrow,
                      tooltip: Loc.of(context).back,
                      variant: AppIconButtonVariant.soft,
                      small: true,
                      onPressed: () => Navigator.of(context).maybePop(),
                    ),
                    SizedBox(width: AppDimens.space12),
                    Expanded(child: Text(title, style: styles.h2, maxLines: 1, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
              SizedBox(height: AppDimens.space16),
              Expanded(child: body),
            ],
          ),
        ),
      ),
    );
  }
}

/// The white card of inner pages: 2px border, radius 20, and the soft 3D
/// edge when [raised] (Figma `Account card`).
class AppSurfaceCard extends StatelessWidget {
  const AppSurfaceCard({super.key, required this.child, this.padding, this.raised = false});

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.radius20);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [if (raised) BoxShadow(color: AppColors.cardEdge, offset: Offset(0, AppDimens.edge3d))],
      ),
      child: Container(
        padding: padding,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: radius,
          border: Border.all(color: AppColors.border, width: AppDimens.cardBorder),
        ),
        child: child,
      ),
    );
  }
}
