import 'dart:async';

import 'package:flutter/material.dart';

import '../../config/wait_rules.dart';
import '../../theme/tokens/app_dimens.dart';
import 'loading_widget.dart';

/// Builds with `slow: true` once [active] has lasted
/// [WaitRules.showLoadingAfter].
class SlowBuilder extends StatefulWidget {
  const SlowBuilder({super.key, required this.active, required this.builder});

  final bool active;
  final Widget Function(BuildContext context, bool slow) builder;

  @override
  State<SlowBuilder> createState() => _SlowBuilderState();
}

class _SlowBuilderState extends State<SlowBuilder> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _start();
  }

  @override
  void didUpdateWidget(SlowBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active == oldWidget.active) return;
    _timer?.cancel();
    _slow = false;
    if (widget.active) _start();
  }

  void _start() => _timer = Timer(WaitRules.showLoadingAfter, () => setState(() => _slow = true));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _slow);
}

/// [child], with a spinner in its place (same size) while [active] is slow.
class Waiting extends StatelessWidget {
  const Waiting({super.key, required this.active, required this.child, this.size, this.color});

  final bool active;
  final Widget child;

  /// The spinner's; `icon24` when not given.
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SlowBuilder(
      active: active,
      builder: (context, slow) => Stack(
        alignment: Alignment.center,
        children: [
          Opacity(opacity: slow ? 0 : 1, child: child),
          if (slow)
            Positioned.fill(
              child: LoadingWidget(size: size ?? AppDimens.icon24, color: color),
            ),
        ],
      ),
    );
  }
}
