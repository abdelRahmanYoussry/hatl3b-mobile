import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// Text stored in Arabic (required) and Franco (optional) on the backend,
/// e.g. `name_ar` / `name_franco`.
class LocalizedText extends Equatable {
  const LocalizedText({required this.ar, this.franco = ''});

  /// Reads `<field>_ar` and `<field>_franco` from a backend row.
  factory LocalizedText.fromJson(Map<String, dynamic> json, String field) {
    return LocalizedText(
      ar: validateString(json['${field}_ar']).trim(),
      franco: validateString(json['${field}_franco']).trim(),
    );
  }

  final String ar;
  final String franco;

  /// The Franco text when [franco] is asked and there is one; Arabic otherwise.
  /// Screens pass `Localizations.localeOf(context).isFranco`.
  String pick({required bool franco}) => franco && this.franco.isNotEmpty ? this.franco : ar;

  bool get isEmpty => ar.isEmpty && franco.isEmpty;

  @override
  List<Object?> get props => [ar, franco];
}
