import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/localization/failure_message.dart';
import 'package:hatl3ab/core/localization/gen/loc.dart';
import 'package:hatl3ab/core/remote/backend_error.dart';

void main() {
  for (final locale in Loc.supportedLocales) {
    test('every BackendError has a non-empty ${locale.languageCode} message', () async {
      final loc = await Loc.delegate.load(locale);
      final texts = {for (final e in BackendError.values) e: e.localized(loc)};
      for (final entry in texts.entries) {
        expect(entry.value.trim(), isNotEmpty, reason: entry.key.name);
      }
      // Only `other` may fall back to the generic server message.
      final generic = texts.entries.where((e) => e.value == loc.error_server).map((e) => e.key);
      expect(generic, [BackendError.other]);
    });
  }
}
