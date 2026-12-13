import 'package:flutter/animation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/motion/keyframes.dart';

void main() {
  test('a track holds before and after its keys and eases each segment by its start key', () {
    const track = Track([Kf(100, 0, Curves.easeIn), Kf(200, 10), Kf(300, 4)]);
    expect(track.at(0), 0);
    expect(track.at(150), closeTo(10 * Curves.easeIn.transform(.5), 1e-9));
    expect(track.at(250), closeTo(7, 1e-9));
    expect(track.at(999), 4);
  });

  test('the Figma spring overshoots and ends at rest', () {
    expect(figmaSpring.transform(0), 0);
    expect(figmaSpring.transform(1), 1);
    expect(figmaSpring.transform(.28), greaterThan(1.1));
  });
}
