import 'package:flutter/material.dart';

import '../../core/app/app_bloc.dart';
import '../../core/di/di.dart';
import '../../core/localization/gen/loc.dart';
import '../../core/repos/auth_repo.dart';
import '../../core/theme/tokens/app_colors.dart';
import '../../core/theme/tokens/app_dimens.dart';
import '../../core/widgets/feedback/app_snack_bar.dart';

/// Offline mock login sheet (Google-style, Apple-style, and Continue fallback).
///
/// Accepts any choice, makes zero network calls, persists a fake session via
/// `AppBloc`, and pops `true` on success.
class MockLoginSheet extends StatefulWidget {
  const MockLoginSheet({super.key});

  @override
  State<MockLoginSheet> createState() => _MockLoginSheetState();
}

class _MockLoginSheetState extends State<MockLoginSheet> {
  bool _busy = false;

  Future<void> _signIn(AuthProvider provider) async {
    if (_busy) return;
    setState(() => _busy = true);
    final res = await di<AppBloc>().signIn(provider: provider);
    if (!mounted) return;
    setState(() => _busy = false);
    res.fold(
      (failure) => context.showFailure(failure),
      (_) => Navigator.of(context).pop(true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          AppDimens.spaceL,
          AppDimens.spaceXS,
          AppDimens.spaceL,
          AppDimens.spaceL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              loc.login_sheet_title,
              style: theme.textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppDimens.spaceXS),
            Text(
              loc.login_sheet_subtitle,
              style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: AppDimens.spaceL),

            // Google-style button
            SizedBox(
              height: AppDimens.buttonHeight,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _signIn(AuthProvider.google),
                icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                label: Text(loc.login_google),
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border, width: AppDimens.borderMedium),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  ),
                ),
              ),
            ),
            SizedBox(height: AppDimens.spaceS),

            // Apple-style button
            SizedBox(
              height: AppDimens.buttonHeight,
              child: ElevatedButton.icon(
                onPressed: _busy ? null : () => _signIn(AuthProvider.apple),
                icon: const Icon(Icons.apple_rounded),
                label: Text(loc.login_apple),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.dark,
                  foregroundColor: AppColors.onDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  ),
                ),
              ),
            ),
            SizedBox(height: AppDimens.spaceS),

            // Continue fallback
            SizedBox(
              height: AppDimens.minTapTarget,
              child: TextButton(
                onPressed: _busy ? null : () => _signIn(AuthProvider.guest),
                child: Text(loc.login_continue_guest),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
