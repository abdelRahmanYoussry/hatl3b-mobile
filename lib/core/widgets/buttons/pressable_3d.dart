import 'package:flutter/material.dart';

import '../../sound/sound_player.dart';
import '../../theme/tokens/app_dimens.dart';

/// The design's "soft 3D" surface: a [face] with a hard [edge] of
/// `AppDimens.edge3d` under it (Figma effects `3D/*`). While pressed, the face
/// moves down by the edge and the edge disappears (90 ms).
///
/// The widget always reserves the edge height under the face, so pressing
/// never moves what is around it. A null [onPressed] disables it; the edge
/// stays only when [showDisabledEdge] is true.
class Pressable3D extends StatefulWidget {
  const Pressable3D({
    super.key,
    required this.onPressed,
    required this.face,
    required this.edge,
    required this.radius,
    required this.child,
    this.border,
    this.showDisabledEdge = false,
  });

  final VoidCallback? onPressed;
  final Color face;
  final Color edge;
  final Color? border;
  final double radius;
  final bool showDisabledEdge;
  final Widget child;

  static const Duration pressDuration = Duration(milliseconds: 90);

  @override
  State<Pressable3D> createState() => _Pressable3DState();
}

class _Pressable3DState extends State<Pressable3D> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  void _tap() {
    SoundPlayer.playEffect(SoundEffect.tap);
    widget.onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final edge = AppDimens.edge3d;
    final down = enabled && _pressed;
    final showEdge = !down && (enabled || widget.showDisabledEdge);
    final shape = BorderRadius.circular(widget.radius);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTap: enabled ? _tap : null,
      child: Padding(
        padding: EdgeInsets.only(bottom: edge),
        child: AnimatedContainer(
          duration: Pressable3D.pressDuration,
          curve: Curves.easeOut,
          transform: Matrix4.translationValues(0, down ? edge : 0, 0),
          decoration: BoxDecoration(
            color: widget.face,
            borderRadius: shape,
            border: widget.border == null ? null : Border.all(color: widget.border!),
            boxShadow: [
              if (showEdge) BoxShadow(color: widget.edge, offset: Offset(0, edge)),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
