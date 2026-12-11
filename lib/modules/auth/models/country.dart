import '../../content/models/localized_text.dart';

/// A phone country for the sign-up form (Figma A2 country picker).
class Country {
  const Country({required this.dialCode, required this.flag, required this.name});

  /// `+20`.
  final String dialCode;

  /// Emoji flag.
  final String flag;
  final LocalizedText name;

  /// Arab countries first (Egypt on top), then where Arabs abroad live most.
  static const List<Country> all = [
    Country(
      dialCode: '+20',
      flag: '🇪🇬',
      name: LocalizedText(ar: 'مصر', franco: 'Masr'),
    ),
    Country(
      dialCode: '+966',
      flag: '🇸🇦',
      name: LocalizedText(ar: 'السعودية', franco: 'El So3odeya'),
    ),
    Country(
      dialCode: '+971',
      flag: '🇦🇪',
      name: LocalizedText(ar: 'الإمارات', franco: 'El Emarat'),
    ),
    Country(
      dialCode: '+965',
      flag: '🇰🇼',
      name: LocalizedText(ar: 'الكويت', franco: 'El Kuwait'),
    ),
    Country(
      dialCode: '+974',
      flag: '🇶🇦',
      name: LocalizedText(ar: 'قطر', franco: '2atar'),
    ),
    Country(
      dialCode: '+973',
      flag: '🇧🇭',
      name: LocalizedText(ar: 'البحرين', franco: 'El Ba7rein'),
    ),
    Country(
      dialCode: '+968',
      flag: '🇴🇲',
      name: LocalizedText(ar: 'عُمان', franco: '3oman'),
    ),
    Country(
      dialCode: '+962',
      flag: '🇯🇴',
      name: LocalizedText(ar: 'الأردن', franco: 'El Ordon'),
    ),
    Country(
      dialCode: '+961',
      flag: '🇱🇧',
      name: LocalizedText(ar: 'لبنان', franco: 'Lebnan'),
    ),
    Country(
      dialCode: '+970',
      flag: '🇵🇸',
      name: LocalizedText(ar: 'فلسطين', franco: 'Falastin'),
    ),
    Country(
      dialCode: '+964',
      flag: '🇮🇶',
      name: LocalizedText(ar: 'العراق', franco: 'El 3era2'),
    ),
    Country(
      dialCode: '+963',
      flag: '🇸🇾',
      name: LocalizedText(ar: 'سوريا', franco: 'Sorya'),
    ),
    Country(
      dialCode: '+967',
      flag: '🇾🇪',
      name: LocalizedText(ar: 'اليمن', franco: 'El Yaman'),
    ),
    Country(
      dialCode: '+249',
      flag: '🇸🇩',
      name: LocalizedText(ar: 'السودان', franco: 'El Sudan'),
    ),
    Country(
      dialCode: '+218',
      flag: '🇱🇾',
      name: LocalizedText(ar: 'ليبيا', franco: 'Libya'),
    ),
    Country(
      dialCode: '+216',
      flag: '🇹🇳',
      name: LocalizedText(ar: 'تونس', franco: 'Tunis'),
    ),
    Country(
      dialCode: '+213',
      flag: '🇩🇿',
      name: LocalizedText(ar: 'الجزائر', franco: 'El Gaza2er'),
    ),
    Country(
      dialCode: '+212',
      flag: '🇲🇦',
      name: LocalizedText(ar: 'المغرب', franco: 'El Maghreb'),
    ),
    Country(
      dialCode: '+1',
      flag: '🇺🇸',
      name: LocalizedText(ar: 'أمريكا', franco: 'Amrika'),
    ),
    Country(
      dialCode: '+1',
      flag: '🇨🇦',
      name: LocalizedText(ar: 'كندا', franco: 'Kanada'),
    ),
    Country(
      dialCode: '+44',
      flag: '🇬🇧',
      name: LocalizedText(ar: 'بريطانيا', franco: 'Britanya'),
    ),
    Country(
      dialCode: '+49',
      flag: '🇩🇪',
      name: LocalizedText(ar: 'ألمانيا', franco: 'Almanya'),
    ),
    Country(
      dialCode: '+33',
      flag: '🇫🇷',
      name: LocalizedText(ar: 'فرنسا', franco: 'Faransa'),
    ),
    Country(
      dialCode: '+39',
      flag: '🇮🇹',
      name: LocalizedText(ar: 'إيطاليا', franco: 'Italya'),
    ),
    Country(
      dialCode: '+61',
      flag: '🇦🇺',
      name: LocalizedText(ar: 'أستراليا', franco: 'Ostralya'),
    ),
  ];

  /// The first country with [dialCode] (Egypt when unknown).
  static Country byDialCode(String dialCode) => all.firstWhere((c) => c.dialCode == dialCode, orElse: () => all.first);

  /// Countries whose name (Arabic or Franco) or code contains [query].
  static List<Country> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all
        .where((c) => c.name.ar.contains(q) || c.name.franco.toLowerCase().contains(q) || c.dialCode.contains(q))
        .toList();
  }
}
