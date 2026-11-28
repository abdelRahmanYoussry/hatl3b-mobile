// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'loc.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class LocAr extends Loc {
  LocAr([String locale = 'ar']) : super(locale);

  @override
  String get app_name => 'هتلعب';

  @override
  String get home_tagline => 'تحدّي المعلومات مع صحابك';

  @override
  String get language => 'English';

  @override
  String get start_playing => 'يلا نلعب';

  @override
  String get new_game => 'لعبة جديدة';

  @override
  String get my_games => 'ألعابي';

  @override
  String get account => 'الحساب';

  @override
  String get sign_in => 'تسجيل الدخول';

  @override
  String get log_out => 'تسجيل الخروج';

  @override
  String get guest_label => 'ضيف';

  @override
  String get coming_soon => 'قريباً';

  @override
  String get categories => 'الفئات';

  @override
  String get no_categories => 'مفيش فئات لسه';

  @override
  String get retry => 'حاول تاني';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get error_network => 'اتأكد من الإنترنت وحاول تاني';

  @override
  String get error_server => 'حصلت مشكلة عندنا، حاول تاني';

  @override
  String get error_unauthorized => 'انتهت الجلسة، سجل دخول تاني';

  @override
  String get error_unknown => 'حصل خطأ غير متوقع، حاول تاني';
}
