import 'package:flutter/material.dart';

import '../../core/localization/gen/loc.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';

/// Route arguments for [BoardPage].
class BoardPageParams {
  const BoardPageParams({required this.gameId});

  final String gameId;
}

/// Placeholder board screen opened at the end of Create Game (T29).
/// Replaced with the full gameplay board in Milestone M5.
class BoardPage extends StatelessWidget {
  const BoardPage({super.key, required this.gameId});

  final String gameId;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(loc.board_placeholder_title)),
      body: Center(
        child: Padding(
          padding: EdgeInsetsDirectional.all(AppDimens.spaceL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.grid_view_rounded, size: AppDimens.iconL, color: AppColors.primary),
              SizedBox(height: AppDimens.spaceM),
              Text(loc.board_placeholder_title, style: theme.textTheme.headlineMedium),
            ],
          ),
        ),
      ),
    );
  }
}
