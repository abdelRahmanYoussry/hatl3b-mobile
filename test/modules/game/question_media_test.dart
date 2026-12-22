import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/widgets/icons/icon_3d.dart';
import 'package:hatl3ab/modules/game/widgets/question_media.dart';

import '../home/home_test_kit.dart';

void main() {
  setUp(setUpScreenDi);

  testWidgets('audio plays in the box: the design box until the first tap, no full-screen page', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Center(
          child: SizedBox(
            width: 320,
            height: 160,
            child: QuestionMedia(
              item: MediaItem(url: 'https://example.com/a.mp3', kind: MediaKind.audio),
            ),
          ),
        ),
      ),
    );
    expect(find.byWidgetPredicate((w) => w is Icon3D && w.icon == Icon3d.fullscreen), findsNothing);
    expect(find.byWidgetPredicate((w) => w is Icon3D && w.icon == Icon3d.mediaAudio), findsOneWidget);

    await tester.tap(find.byType(QuestionMedia));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    // Tests have no audio player: the box says so, and stays on the question.
    expect(find.text('الميديا مش راضية تشتغل'), findsOneWidget);
    expect(find.byType(QuestionMedia), findsOneWidget);
  });

  testWidgets('a picture has a frame of its own shape, with no bars beside it', (tester) async {
    // A square picture in a wide box.
    const item = MediaItem(url: 'assets/icons3d/share.webp', kind: MediaKind.image);
    await tester.runAsync(() async {
      await pumpScreen(
        tester,
        const Scaffold(
          body: Center(
            child: SizedBox(width: 320, height: 160, child: QuestionMedia(item: item)),
          ),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pump();
    final picture = find.byWidgetPredicate((w) => w is Image && w.image is FileImage);
    expect(tester.getSize(picture), const Size(160, 160));
    final mark = find.byWidgetPredicate((w) => w is Icon3D && w.icon == Icon3d.fullscreen);
    expect(tester.getRect(picture).contains(tester.getCenter(mark)), isTrue);
    expect(tester.takeException(), isNull);
  });
}
