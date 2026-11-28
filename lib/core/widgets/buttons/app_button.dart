import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../loading/loading_widget.dart';

/// Primary button with a built-in loading state (bind it to `state.x.loading`).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.style,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Widget? icon;
  final ButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: style,
      child: loading
          ? LoadingWidget(size: 22.s, color: onPrimary)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, SizedBox(width: 8.w)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
  }
}
