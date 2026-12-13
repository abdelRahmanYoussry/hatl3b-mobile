import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:size_config/size_config.dart';

import '../../../../core/motion/keyframes.dart';
import '../../../../core/widgets/dialogs/app_alert_dialog/popup_icon_motion.dart';

/// Figma `Category fly`: a picked category's picture leaps, turns and
/// shrinks into its place in the [PickedRail], fading as it lands.
///
/// The new-game page owns one and provides it (`RepositoryProvider`); the
/// cards and the rail slots take their keys from it.
class CategoryFly {
  final Map<String, GlobalKey> _arts = {};
  final Map<String, GlobalKey> _slots = {};

  static const Duration duration = Duration(milliseconds: 582);

  /// The picture on the category's card.
  GlobalKey artKey(String categoryId) => _arts.putIfAbsent(categoryId, GlobalKey.new);

  /// The picture in the category's rail slot.
  GlobalKey slotKey(String categoryId) => _slots.putIfAbsent(categoryId, GlobalKey.new);

  /// Where the card's picture is now (before the pick changes the screen).
  Rect? from(String categoryId) {
    final art = _arts[categoryId]?.currentContext;
    return art == null ? null : PopupIconMotion.rectOf(art);
  }

  /// After a pick: flies the card's picture (in [art], at [from]'s size)
  /// to the category's rail slot, once the rail shows it (the next frame).
  void pick(BuildContext context, {required String categoryId, required Rect? from, required Widget art}) {
    if (from != null) launch(context, categoryId: categoryId, from: from, art: art);
  }

  /// Flies [art] from [from] to the category's rail slot, once the rail
  /// shows it (the next frame).
  void launch(BuildContext context, {required String categoryId, required Rect from, required Widget art}) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final slot = _slots[categoryId]?.currentContext;
      final to = slot == null ? null : PopupIconMotion.rectOf(slot);
      if (to == null || !overlay.mounted) return;
      late final OverlayEntry entry;
      entry = OverlayEntry(
        builder: (_) => _Flight(from: from, to: to, art: art, onDone: () => entry.remove()),
      );
      overlay.insert(entry);
    });
  }
}

class _Flight extends StatefulWidget {
  const _Flight({required this.from, required this.to, required this.art, required this.onDone});

  final Rect from;
  final Rect to;
  final Widget art;
  final VoidCallback onDone;

  @override
  State<_Flight> createState() => _FlightState();
}

class _FlightState extends State<_Flight> with SingleTickerProviderStateMixin {
  // Figma keyframes (ms).
  static const _opacity = Track([Kf(480, 1, cssEaseIn), Kf(582, 0)]);
  static const _tilt = Track([Kf(0, 0, cssEaseOut), Kf(78, -6, cssEaseInOut), Kf(282, 18, cssEaseIn), Kf(558, 0)]);
  static const _across = Track([Kf(78, 0, cssEaseInOut), Kf(558, 1)]);

  late final AnimationController _controller = AnimationController(vsync: this, duration: CategoryFly.duration)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) widget.onDone();
    })
    ..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.from;
    final delta = widget.to.center - from.center;
    final end = widget.to.width / from.width;
    // It shrinks to 1.83 times its landing size at the top of the leap, and
    // rises 26 above the slot before dropping in.
    final scale = Track([
      const Kf(0, 1, cssEaseOut),
      const Kf(78, 1.15, cssEaseInOut),
      Kf(282, end * 1.833, cssEaseIn),
      Kf(558, end),
    ]);
    final rise = Track([
      const Kf(0, 0, cssEaseOut),
      Kf(78, (-4).s, cssEaseOut),
      Kf(282, delta.dy - 26.s, cssEaseIn),
      Kf(558, delta.dy),
    ]);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final ms = _controller.value * CategoryFly.duration.inMilliseconds;
          return Stack(
            children: [
              Positioned.fromRect(
                rect: from.shift(Offset(delta.dx * _across.at(ms), rise.at(ms))),
                child: Opacity(
                  opacity: _opacity.at(ms),
                  child: Transform.rotate(
                    // Figma flies to the left (Arabic); mirrored when it flies right.
                    angle: _tilt.at(ms) * (delta.dx <= 0 ? 1 : -1) * math.pi / 180,
                    child: Transform.scale(scale: scale.at(ms), child: child),
                  ),
                ),
              ),
            ],
          );
        },
        child: widget.art,
      ),
    );
  }
}
