import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../localization/failure_message.dart';
import '../../localization/gen/loc.dart';
import '../../remote/failure.dart';

/// Full-area error with a retry button. Use it for any `state.x.failure`.
class FailureView extends StatelessWidget {
  const FailureView({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.s),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 48.s, color: theme.colorScheme.error),
            SizedBox(height: 12.h),
            Text(failure.localized(context), textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
            if (onRetry != null) ...[
              SizedBox(height: 16.h),
              OutlinedButton(onPressed: onRetry, child: Text(Loc.of(context).retry)),
            ],
          ],
        ),
      ),
    );
  }
}
