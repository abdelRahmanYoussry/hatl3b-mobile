import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// Text stored in Arabic (required) and English (optional) on the backend,
/// e.g. `name_ar` / `name_en`.
class LocalizedText extends Equatable {
  const LocalizedText({required this.ar, this.en = ''});

  /// Reads `<field>_ar` and `<field>_en` from a backend row.
  factory LocalizedText.fromJson(Map<String, dynamic> json, String field) {
    return LocalizedText(
      ar: validateString(json['${field}_ar']).trim(),
      en: validateString(json['${field}_en']).trim(),
    );
  }

  final String ar;
  final String en;

  /// The text for [languageCode] (`'ar'` / `'en'`); falls back to Arabic when
  /// there is no English text.
  String of(String languageCode) => languageCode == 'en' && en.isNotEmpty ? en : ar;

  bool get isEmpty => ar.isEmpty && en.isEmpty;

  @override
  List<Object?> get props => [ar, en];
}
