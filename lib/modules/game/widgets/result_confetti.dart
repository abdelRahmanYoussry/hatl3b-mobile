import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/tokens/app_colors.dart';

/// One burst of confetti falling over the winner / draw screen (Figma S06).
/// Skipped when the device asks for less motion.
class ResultConfetti extends StatefulWidget {
  const ResultConfetti({super.key, required this.child});

  final Widget child;

  /// How long the confetti keeps coming.
  static const Duration burst = Duration(seconds: 3);

  @override
  State<ResultConfetti> createState() => _ResultConfettiState();
}

class _ResultConfettiState extends State<ResultConfetti> {
  final _controller = ConfettiController(duration: ResultConfetti.burst);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!MediaQuery.disableAnimationsOf(context) && _controller.state == ConfettiControllerState.stopped) {
      _controller.play();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: widget.child),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _controller,
            blastDirectionality: BlastDirectionality.explosive,
            blastDirection: pi / 2,
            emissionFrequency: 0.06,
            numberOfParticles: 14,
            maxBlastForce: 18,
            minBlastForce: 6,
            gravity: 0.25,
            colors: AppColors.confetti,
          ),
        ),
      ],
    );
  }
}
