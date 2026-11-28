import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

/// Debug-only logging. Use this instead of print / debugPrint.
void logger(String title, Object? val) {
  if (!kDebugMode) return;
  String message;
  try {
    message = val is String ? val : const JsonEncoder.withIndent('  ').convert(val);
  } catch (_) {
    message = val.toString();
  }
  log(message, name: title);
}
