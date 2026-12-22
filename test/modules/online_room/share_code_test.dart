import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/modules/online_room/widgets/room_code.dart';

import '../home/home_test_kit.dart';
import 'room_test_kit.dart';

/// «ابعت الكود» opens the phone's share sheet with the code in the message.
void main() {
  const channel = MethodChannel('dev.fluttercommunity.plus/share');
  late List<MethodCall> shared;
  late Object? Function() answer;

  setUp(() async {
    await setUpScreenDi();
    shared = [];
    answer = () => 'com.whatsapp';
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      shared.add(call);
      return answer();
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    addTearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  test('the code keeps its order inside an Arabic sentence', () {
    final text = 'أوضة ${makeRoom().displayCode} · سؤال 1';
    final painter = TextPainter(
      text: TextSpan(text: text),
      textDirection: TextDirection.rtl,
    )..layout();
    double left(String half) {
      final at = text.indexOf(half);
      return painter.getBoxesForSelection(TextSelection(baseOffset: at, extentOffset: at + 3)).first.left;
    }

    expect(left('482'), lessThan(left('917')));
    painter.dispose();
  });

  testWidgets('from the lobby', (tester) async {
    await RoomScreen(room: makeRoom()).pump(tester);
    await tester.tap(find.byType(ShareCodeButton));
    await settleRoom(tester);
    expect((shared.single.arguments as Map)['text'], contains('482917'));
    expect(find.text('اتنسخت رسالة بالكود، الزقها لصحابك'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no share sheet: the message is copied instead', (tester) async {
    answer = () => throw PlatformException(code: 'error');
    await RoomScreen(room: makeRoom()).pump(tester);
    await tester.tap(find.byType(ShareCodeButton));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('اتنسخت رسالة بالكود، الزقها لصحابك'), findsOneWidget);
    await settleRoom(tester);
  });
}
