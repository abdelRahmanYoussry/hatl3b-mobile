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
  String get error_backend_insufficient_balance =>
      'رصيدك من الجيمات خلص. اشتري باقة عشان تلعب';

  @override
  String get error_backend_category_exhausted =>
      'لعبت كل أسئلة فئة من دول. اختار فئة تانية';

  @override
  String get error_backend_not_enough_questions =>
      'مفيش أسئلة كفاية في فئة من دول دلوقتي. اختار فئة تانية';

  @override
  String get error_backend_invalid_categories => 'اختار 6 فئات مختلفة';

  @override
  String get error_backend_invalid_game_name => 'اكتب اسم للجيم';

  @override
  String get error_backend_invalid_team_name => 'اكتب اسم لكل فريق';

  @override
  String get error_backend_invalid_helpers =>
      'كل فريق يختار 3 وسائل مساعدة مختلفة';

  @override
  String get error_backend_invalid_helper_usage =>
      'وسيلة المساعدة دي مينفعش تتستخدم دلوقتي';

  @override
  String get error_backend_invalid_replay => 'الجيم ده مينفعش يتلعب تاني';

  @override
  String get error_backend_game_not_found => 'الجيم ده مش موجود';

  @override
  String get error_backend_game_finished => 'الجيم ده خلص خلاص';

  @override
  String get error_backend_preview_not_found => 'مفيش سؤال تجريبي للفئة دي لسه';

  @override
  String get error_backend_forbidden => 'مش مسموحلك تعمل كده';

  @override
  String get error_backend_terms_not_accepted =>
      'لازم توافق على الشروط عشان تكمل';

  @override
  String get error_backend_invalid_birth_date => 'اكتب تاريخ ميلاد صحيح';

  @override
  String get error_backend_phone_taken => 'رقم التليفون ده متسجل قبل كده';

  @override
  String get error_backend_invalid_phone => 'اكتب رقم تليفون صحيح';

  @override
  String get error_backend_invalid_name =>
      'اكتب اسمك الأول واسم العيلة (لحد 50 حرف لكل واحد)';

  @override
  String get error_backend_purchase_pending =>
      'الدفع لسه بيتأكد. الجيمات هتتضاف أول ما يكمل';

  @override
  String get error_backend_purchase_canceled =>
      'الدفع اتلغى، ومفيش جيمات اتضافت';

  @override
  String get error_backend_purchase_refunded => 'الشراء ده اترجعت فلوسه';

  @override
  String get error_backend_purchase_not_found =>
      'معرفناش نتأكد من الشراء من المتجر لسه. جرّب تاني بعد دقيقة';

  @override
  String get error_backend_purchase_wrong_user => 'الشراء ده بتاع حساب تاني';

  @override
  String get error_backend_wrong_app => 'الشراء ده مش للعبة دي';

  @override
  String get error_backend_unknown_product => 'الباقة دي مش متاحة دلوقتي';

  @override
  String get error_backend_store_unavailable =>
      'معرفناش نوصل للمتجر. فلوسك في أمان، جرّب تاني كمان شوية';

  @override
  String get error_backend_store_not_available =>
      'المتجر مش متاح على الجهاز ده';

  @override
  String get error_backend_invalid_credentials => 'الإيميل أو كلمة السر غلط';

  @override
  String get error_backend_email_taken => 'الإيميل ده متسجل قبل كده. سجّل دخول';

  @override
  String get error_backend_weak_password =>
      'كلمة السر لازم تكون 8 حروف على الأقل، وفيها حروف وأرقام';

  @override
  String get error_backend_invalid_email => 'اكتب إيميل صحيح';

  @override
  String get error_backend_rate_limited =>
      'محاولات كتير. استنى دقيقة وحاول تاني';

  @override
  String get error_backend_invalid_reset_code =>
      'الكود غلط أو انتهى. اطلب كود جديد';

  @override
  String get error_backend_same_password => 'اختار كلمة سر غير القديمة';

  @override
  String get error_backend_sign_up_failed =>
      'معرفناش نعمل الحساب. راجع بياناتك وحاول تاني';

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
