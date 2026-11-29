import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app/app_bloc.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/repos/lang_repo.dart';
import '../../core/theme/tokens/app_breakpoints.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';

/// Home screen: brand hero, language toggle, mock account menu, and primary
/// bottom actions ("New game" and "My games").
class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    this.onNewGame,
    this.onMyGames,
  });

  final VoidCallback? onNewGame;
  final VoidCallback? onMyGames;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);
    final isTablet = context.isTablet;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: isTablet ? AppDimens.tabletPagePaddingH : AppDimens.phonePagePaddingH,
            vertical: AppDimens.spaceM,
          ),
          child: Column(
            children: [
              _TopBar(loc: loc),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isTablet ? AppDimens.tabletFormMaxWidth : double.infinity,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _BrandLogo(appName: loc.app_name, isTablet: isTablet),
                        SizedBox(height: AppDimens.spaceL),
                        Text(
                          loc.home_tagline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isTablet ? AppDimens.tabletActionMaxWidth : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      label: loc.new_game,
                      icon: Icon(Icons.play_arrow_rounded, size: AppDimens.iconM),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.action,
                        foregroundColor: AppColors.onAction,
                        minimumSize: Size(double.infinity, AppDimens.buttonHeightLarge),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppDimens.radiusM),
                        ),
                        textStyle: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.onAction,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: onNewGame ??
                          () => context.showMessage(loc.coming_soon),
                    ),
                    SizedBox(height: AppDimens.spaceS),
                    SizedBox(
                      height: AppDimens.buttonHeight,
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.history_rounded),
                        label: Text(
                          loc.my_games,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: AppColors.primary,
                            width: AppDimens.borderMedium,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppDimens.radiusM),
                          ),
                        ),
                        onPressed: onMyGames ??
                            () => context.showMessage(loc.coming_soon),
                      ),
                    ),
                    SizedBox(height: AppDimens.spaceS),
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

class _TopBar extends StatelessWidget {
  const _TopBar({required this.loc});

  final Loc loc;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BlocBuilder<AppBloc, AppState>(
          bloc: di<AppBloc>(),
          builder: (context, state) {
            final user = state.user;
            if (user == null) {
              return Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.person_outline_rounded, size: 20, color: AppColors.primary),
                    const SizedBox(width: 6),
                    Text(
                      loc.guest_label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              );
            }

            return PopupMenuButton<String>(
              tooltip: loc.account,
              onSelected: (value) {
                if (value == 'logout') {
                  di<AppBloc>().loggedOut();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  enabled: false,
                  child: Text(
                    user.name,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem<String>(
                  value: 'logout',
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, size: 20, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text(
                        loc.log_out,
                        style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ],
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsetsDirectional.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_circle_rounded, size: 20, color: AppColors.accent),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 160),
                      child: Text(
                        user.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.onPrimary),
                  ],
                ),
              ),
            );
          },
        ),
        SizedBox(
          height: 44,
          child: TextButton.icon(
            onPressed: di<LangRepo>().toggle,
            icon: const Icon(Icons.language_rounded, size: 20),
            label: Text(loc.language),
          ),
        ),
      ],
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.appName, required this.isTablet});

  final String appName;
  final bool isTablet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: isTablet ? 48 : 36,
        vertical: isTablet ? 36 : 28,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.dark, AppColors.primary, AppColors.highlight],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: BorderRadius.circular(AppDimens.radiusL),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isTablet ? 76 : 64,
            height: isTablet ? 76 : 64,
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(AppDimens.radiusM),
            ),
            child: Icon(
              Icons.quiz_rounded,
              size: isTablet ? 44 : 38,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            appName,
            style: theme.textTheme.displayMedium?.copyWith(
              color: AppColors.accent,
              fontSize: isTablet ? 52 : 42,
            ),
          ),
        ],
      ),
    );
  }
}
