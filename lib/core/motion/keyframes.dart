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
