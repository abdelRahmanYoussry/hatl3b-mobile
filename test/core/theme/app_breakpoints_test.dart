import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/theme/tokens/app_breakpoints.dart';

void main() {
  group('AppBreakpoints', () {
    test('detects phone vs tablet by shortestSide >= 600', () {
      expect(AppBreakpoints.isTabletSize(const Size(360, 640)), isFalse);
      expect(AppBreakpoints.isTabletSize(const Size(390, 844)), isFalse);
      expect(AppBreakpoints.isTabletSize(const Size(599, 900)), isFalse);
      expect(AppBreakpoints.isTabletSize(const Size(600, 900)), isTrue);
      expect(AppBreakpoints.isTabletSize(const Size(768, 1024)), isTrue);
      expect(AppBreakpoints.isTabletSize(const Size(1024, 768)), isTrue);
    });

    test('locks phones to portrait and allows all orientations on tablets', () {
      expect(
        AppBreakpoints.preferredOrientationsFor(const Size(390, 844)),
        [DeviceOrientation.portraitUp],
      );
      expect(
        AppBreakpoints.preferredOrientationsFor(const Size(768, 1024)),
        containsAll([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]),
      );
    });

    testWidgets('context.isTablet reflects MediaQuery size', (tester) async {
      late bool phoneResult;
      late bool tabletResult;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(390, 844)),
          child: Builder(
            builder: (context) {
              phoneResult = context.isTablet;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(768, 1024)),
          child: Builder(
            builder: (context) {
              tabletResult = context.isTablet;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(phoneResult, isFalse);
      expect(tabletResult, isTrue);
    });
  });
}
