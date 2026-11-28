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

  @override
  String get create_game_title => 'إنشاء لعبة جديدة';

  @override
  String get pick_categories_title => 'اختار الفئات';

  @override
  String pick_categories_subtitle(int perTeam, int total) {
    return '$perTeam لفريقك و$perTeam للفريق التاني ($total فئات)';
  }

  @override
  String get search_categories_hint => 'ابحث باسم الفئة...';

  @override
  String get random_fill => 'عشوائي';

  @override
  String selected_count(int selected, int total) {
    return 'المختار $selected/$total';
  }

  @override
  String games_left_badge(int count) {
    return 'فاضل $count';
  }

  @override
  String get no_games_left => 'خلصت';

  @override
  String get no_matching_categories => 'مفيش فئات مطابقة للبحث';

  @override
  String get category_info_title => 'عن الفئة';

  @override
  String get game_and_teams_title => 'اسم اللعبة والفرق';

  @override
  String get game_name_label => 'اسم اللعبة';

  @override
  String get game_name_hint => 'مثلاً: سهرة الخميس';

  @override
  String get team_a_label => 'الفريق الأول';

  @override
  String get team_b_label => 'الفريق الثاني';

  @override
  String get required_field => 'مطلوب';

  @override
  String get helpers_section_title => 'وسائل المساعدة';

  @override
  String helpers_pick_hint(int count, int total) {
    return 'اختار $count من $total لكل فريق';
  }

  @override
  String get helper_call_friend_name => 'كلّم صاحبك';

  @override
  String helper_call_friend_desc(int seconds) {
    return 'عدّاد $seconds ثانية للتواصل مع صديق';
  }

  @override
  String get helper_two_answers_name => 'إجابتين';

  @override
  String get helper_two_answers_desc => 'الفريق يحاول إجابتين على نفس السؤال';

  @override
  String get helper_bench_player_name => 'اقعد على جنب';

  @override
  String get helper_bench_player_desc =>
      'استبعاد لاعب من الفريق التاني في السؤال ده';

  @override
  String get helper_bounce_back_name => 'ردّها عليهم';

  @override
  String get helper_bounce_back_desc =>
      'حوّل السؤال للفريق التاني (يكسب أو يخسر النقط)';

  @override
  String get timer_section_title => 'وقت السؤال';

  @override
  String timer_seconds_label(int seconds) {
    return '$seconds ث';
  }

  @override
  String get timer_no_limit => 'بدون وقت';

  @override
  String get split_teams_title => 'قسّملي الفرق';

  @override
  String get split_teams_subtitle =>
      'اختياري — وزّع اللاعبين عشوائياً على الفريقين';

  @override
  String get players_count_label => 'عدد اللاعبين';

  @override
  String player_n_hint(int number) {
    return 'اسم اللاعب $number';
  }

  @override
  String get split_now_button => 'قسّم';

  @override
  String get split_result_title => 'توزيعة الفرق';

  @override
  String get split_need_more_players => 'اكتب اسمين على الأقل عشان نقسّم الفرق';

  @override
  String get start_game_button => 'ابدأ اللعبة';

  @override
  String get login_sheet_title => 'سجّل دخول عشان تبدأ';

  @override
  String get login_sheet_subtitle => 'تسجيل سريع أوفلاين لحفظ ألعابك على جهازك';

  @override
  String get login_google => 'المتابعة باستخدام Google';

  @override
  String get login_apple => 'المتابعة باستخدام Apple';

  @override
  String get login_continue_guest => 'متابعة';

  @override
  String get board_placeholder_title => 'لوحة اللعبة';
}
