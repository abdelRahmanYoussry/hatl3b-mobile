import 'package:flutter/animation.dart';

/// One keyframe of a Figma motion track: [value] at [ms]. [curve] eases the
/// segment that starts here (CSS `animation-timing-function`).
class Kf {
  const Kf(this.ms, this.value, [this.curve = Curves.linear]);

  final double ms;
  final double value;
  final Curve curve;
}

/// A Figma keyframe track, read at a time in milliseconds. Before the first
/// key it holds the first value, after the last key the last one.
class Track {
  const Track(this.keys);

  final List<Kf> keys;

  double at(double ms) {
    if (ms <= keys.first.ms) return keys.first.value;
    for (var i = 1; i < keys.length; i++) {
      final from = keys[i - 1];
      final to = keys[i];
      if (ms <= to.ms) {
        final t = to.ms == from.ms ? 1.0 : (ms - from.ms) / (to.ms - from.ms);
        return from.value + (to.value - from.value) * from.curve.transform(t);
      }
    }
    return keys.last.value;
  }
}

/// A curve given as evenly spaced samples (CSS `linear(...)`), for the
/// Figma springs.
class SampledCurve extends Curve {
  const SampledCurve(this.samples);

  final List<double> samples;

  @override
  double transformInternal(double t) {
    final pos = t * (samples.length - 1);
    final i = pos.floor().clamp(0, samples.length - 2);
    return samples[i] + (samples[i + 1] - samples[i]) * (pos - i);
  }
}

/// The settle spring Figma uses after a pop (overshoots to 1.126, then rests).
const SampledCurve figmaSpring = SampledCurve([
  0, 0.0328, 0.1177, 0.2359, 0.3715, 0.5117, 0.6464, 0.7686, 0.8739, 0.9601, 1.0267, 1.0745, 1.1054, //
  1.1218, 1.1263, 1.1218, 1.1108, 1.0958, 1.0786, 1.0609, 1.0439, 1.0286, 1.0154, 1.0046, 0.9963, 0.9904, //
  0.9866, 0.9846, 0.984, 0.9847, 0.9861, 0.988, 0.9902, 0.9924, 0.9945, 0.9965, 0.9981, 0.9995, 1.0005, //
  1.0012, 1.0017, 1.002, 1.002, 1.0019, 1.0017, 1.0015, 1.0012, 1.0009, 1.0007, 1.0004, 1.0002,
]);

/// CSS `ease-in` / `ease-out` / `ease-in-out` (Figma exports these names).
const Curve cssEaseIn = Cubic(0.42, 0, 1, 1);
const Curve cssEaseOut = Cubic(0, 0, 0.58, 1);
const Curve cssEaseInOut = Cubic(0.42, 0, 0.58, 1);

/// The dialog pop spring (Figma `Popup icon motion`, the card's scale).
const SampledCurve figmaPopSpring = SampledCurve([
  0, 0.0242, 0.0871, 0.1757, 0.2793, 0.3892, 0.4987, 0.6028, 0.6982, 0.7827, 0.8552, 0.9156, 0.9641, //
  1.0017, 1.0295, 1.0486, 1.0606, 1.0666, 1.068, 1.0659, 1.0613, 1.0551, 1.048, 1.0405, 1.0331, 1.026, //
  1.0197, 1.014, 1.0092, 1.0052, 1.002, 0.9996, 0.9978, 0.9965, 0.9958, 0.9954, 0.9954, 0.9955, 0.9959, //
  0.9963, 0.9968, 0.9973, 0.9978, 0.9983, 0.9987, 0.9991, 0.9994, 0.9997, 0.9999, 1.0001, 1.0002,
]);

/// The softer spring of the same motion (the card's rise, the icon landing).
const SampledCurve figmaPopSpringSoft = SampledCurve([
  0, 0.0212, 0.0764, 0.1545, 0.2463, 0.3445, 0.4435, 0.5391, 0.6282, 0.7091, 0.7805, 0.8421, 0.8939, //
  0.9365, 0.9704, 0.9967, 1.0162, 1.03, 1.0389, 1.044, 1.0459, 1.0455, 1.0433, 1.04, 1.0359, 1.0314, //
  1.0269, 1.0224, 1.0182, 1.0144, 1.011, 1.008, 1.0055, 1.0034, 1.0018, 1.0005, 0.9995, 0.9988, 0.9983, //
  0.998, 0.9979, 0.9979, 0.998, 0.9981, 0.9983, 0.9985, 0.9987, 0.9989, 0.9991, 0.9993, 0.9995,
]);

/// CSS `cubic-bezier(0.45, 1.45, 0.8, 1)`: a small overshoot (the dice shake).
const Curve figmaOvershoot = Cubic(0.45, 1.45, 0.8, 1);
