/// Defensive JSON parsing helpers (same idea as drivethrough's data_utils).
/// Models must never crash on a missing or wrong-typed field.
library;

bool validString(dynamic src) {
  final s = src?.toString().trim();
  return s != null && s.isNotEmpty && s != 'null' && s != 'false';
}

String validateString(dynamic src, [String def = '']) => validString(src) ? src.toString() : def;

int validateInt(dynamic src, [int def = 0]) => int.tryParse(validateString(src)) ?? def;

double validateDouble(dynamic src, [double def = 0]) => double.tryParse(validateString(src)) ?? def;

bool validateBool(dynamic src, [bool def = false]) {
  if (src is bool) return src;
  final s = src?.toString();
  if (s == 'true' || s == '1') return true;
  if (s == 'false' || s == '0') return false;
  return def;
}

Map<String, dynamic> validateMap(dynamic src) => src is Map ? Map<String, dynamic>.from(src) : const {};

List<T> validateJsonList<T>(dynamic src, T Function(Map<String, dynamic> json) fromJson) {
  if (src is! List) return [];
  return src.whereType<Map>().map((e) => fromJson(Map<String, dynamic>.from(e))).toList();
}

T? validateJson<T>(dynamic src, T Function(Map<String, dynamic> json) fromJson) =>
    src is Map ? fromJson(Map<String, dynamic>.from(src)) : null;

/// [text] with Arabic (٠-٩) and Persian (۰-۹) digits as Western ones, for what
/// is typed on an Arabic keyboard.
String normalizeDigits(String text) => String.fromCharCodes([
  for (final c in text.runes)
    if (c >= 0x660 && c <= 0x669) c - 0x660 + 0x30 else if (c >= 0x6F0 && c <= 0x6F9) c - 0x6F0 + 0x30 else c,
]);
