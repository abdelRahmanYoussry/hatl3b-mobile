import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show Bidi;

/// A player's or team's name on one line. It reads in the direction of its own
/// letters, so a long one is cut at its end: «Abdelra…» in the Arabic app too,
/// not «…Abdelra». It still sits where the page's text does.
class NameText extends StatelessWidget {
  const NameText(this.name, {super.key, this.style, this.textAlign, this.textHeightBehavior});

  final String name;
  final TextStyle? style;

  /// The start of the page's direction when not given.
  final TextAlign? textAlign;
  final TextHeightBehavior? textHeightBehavior;

  /// The direction of the first letter of [name]; [page] when it has none.
  static TextDirection directionOf(String name, TextDirection page) {
    if (Bidi.startsWithRtl(name)) return TextDirection.rtl;
    if (Bidi.startsWithLtr(name)) return TextDirection.ltr;
    return page;
  }

  @override
  Widget build(BuildContext context) {
    final page = Directionality.of(context);
    return Text(
      name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textDirection: directionOf(name, page),
      textAlign: textAlign ?? (page == TextDirection.rtl ? TextAlign.right : TextAlign.left),
      textHeightBehavior: textHeightBehavior,
      style: style,
    );
  }
}
