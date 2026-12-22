import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/widgets/name_text.dart';

void main() {
  Future<Text> show(WidgetTester tester, String name, TextDirection page) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: page,
        child: Center(child: SizedBox(width: 60, child: NameText(name))),
      ),
    );
    return tester.widget<Text>(find.byType(Text));
  }

  testWidgets('a name reads in its own direction and stays on the side of the page', (tester) async {
    const rtl = TextDirection.rtl;
    const ltr = TextDirection.ltr;
    for (final (name, page, direction, align) in [
      ('Abdelrahman', rtl, ltr, TextAlign.right),
      ('عبدالرحمن', rtl, rtl, TextAlign.right),
      ('عبدالرحمن', ltr, rtl, TextAlign.left),
      ('Abdelrahman', ltr, ltr, TextAlign.left),
      ('7', rtl, rtl, TextAlign.right),
      ('', rtl, rtl, TextAlign.right),
    ]) {
      final text = await show(tester, name, page);
      expect((text.textDirection, text.textAlign), (direction, align), reason: '$name on $page');
    }
  });
}
