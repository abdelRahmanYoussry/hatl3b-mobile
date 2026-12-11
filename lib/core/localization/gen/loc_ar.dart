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
  String get language => 'Franco';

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
  String get ok => 'تمام';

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
  String get error_backend_negative_score_not_allowed =>
      'النقط مينفعش تنزل تحت الصفر';

  @override
  String get error_backend_room_not_found =>
      'الأوضة دي مش موجودة. اتأكد من الكود';

  @override
  String get error_backend_room_full => 'الأوضة اتملت (12 لاعب)';

  @override
  String get error_backend_team_full =>
      'الفريق ده اتملى (6 لاعبين). اختار الفريق التاني';

  @override
  String get error_backend_room_not_in_lobby =>
      'الجيم بدأ خلاص، ومينفعش تعمل كده دلوقتي';

  @override
  String get error_backend_room_teams_incomplete =>
      'لازم يبقى في كل فريق لاعب على الأقل';

  @override
  String get error_backend_room_code_unavailable =>
      'معرفناش نعمل أوضة دلوقتي، حاول تاني';

  @override
  String get error_backend_room_game => 'الجيم ده أونلاين، افتحه من الأوضة';

  @override
  String get error_backend_room_not_playing => 'الجيم مش شغال دلوقتي';

  @override
  String get error_backend_room_waiting => 'مستنيين اللاعبين اللي فصلوا يرجعوا';

  @override
  String get error_backend_question_open => 'في سؤال مفتوح لسه';

  @override
  String get error_backend_no_open_question => 'مفيش سؤال مفتوح دلوقتي';

  @override
  String get error_backend_cell_closed => 'الخانة دي اتلعبت خلاص';

  @override
  String get error_backend_answers_closed => 'مينفعش تبعت إجابة دلوقتي';

  @override
  String get error_backend_answer_already_sent => 'فريقك بعت الإجابة خلاص';

  @override
  String get error_backend_invalid_answers => 'اكتب الإجابة (لحد 200 حرف)';

  @override
  String get error_backend_not_revealed => 'استنى الإجابة تتكشف الأول';

  @override
  String get error_backend_invalid_verdict =>
      'مينفعش تدّي النقط للفريق ده في السؤال ده';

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
  String get helper_ambush_name => 'الكمين';

  @override
  String get helper_ambush_desc =>
      'فعّله من اللوحة قبل ما تختار: لو فريقك أخد النقط، الفريق التاني يتخصم منه نفس النقط';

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

/// The translations for Arabic, using the Latin script (`ar_Latn`).
class LocArLatn extends LocAr {
  LocArLatn() : super('ar_Latn');

  @override
  String get app_name => 'Hatl3ab';

  @override
  String get home_tagline => 'Ta7adda el ma3lomat ma3 s7abak';

  @override
  String get language => 'عربي';

  @override
  String get start_playing => 'Yalla nel3ab';

  @override
  String get new_game => 'Le3ba gdeda';

  @override
  String get my_games => 'Al3aby';

  @override
  String get account => 'El 7esab';

  @override
  String get sign_in => 'Tasgel el do5ol';

  @override
  String get log_out => 'Tasgel el 5orog';

  @override
  String get guest_label => 'Deif';

  @override
  String get coming_soon => '2orayeban';

  @override
  String get categories => 'El fe2at';

  @override
  String get no_categories => 'Mafeesh fe2at lessa';

  @override
  String get retry => '7awel tany';

  @override
  String get cancel => 'Elgha2';

  @override
  String get ok => 'Tamam';

  @override
  String get confirm => 'Ta2keed';

  @override
  String get error_network => 'Et2akked men el internet w 7awel tany';

  @override
  String get error_server => '7aslet moshkela 3andena, 7awel tany';

  @override
  String get error_unauthorized => 'El galsa 5elset, sagel do5ol tany';

  @override
  String get error_unknown => '7asal 5ata2 msh motawa22a3, 7awel tany';

  @override
  String get error_backend_insufficient_balance =>
      'Raseedak men el games 5eles. Eshtery ba2a 3ashan tel3ab';

  @override
  String get error_backend_category_exhausted =>
      'Le3bt kol as2elet fe2a men dol. E5tar fe2a tanya';

  @override
  String get error_backend_not_enough_questions =>
      'Mafeesh as2ela kfaya f fe2a men dol delwa2ty. E5tar fe2a tanya';

  @override
  String get error_backend_invalid_categories => 'E5tar 6 fe2at mo5tlefa';

  @override
  String get error_backend_invalid_game_name => 'Ekteb esm lel game';

  @override
  String get error_backend_invalid_team_name => 'Ekteb esm l kol fare2';

  @override
  String get error_backend_invalid_helpers =>
      'Kol fare2 ye5tar 3 wasa2el mosa3da mo5tlefa';

  @override
  String get error_backend_invalid_helper_usage =>
      'Waselet el mosa3da di mayenfa3sh testa5dem delwa2ty';

  @override
  String get error_backend_invalid_replay =>
      'El game da mayenfa3sh yetle3eb tany';

  @override
  String get error_backend_game_not_found => 'El game da msh mawgood';

  @override
  String get error_backend_game_finished => 'El game da 5eles 5alas';

  @override
  String get error_backend_preview_not_found =>
      'Mafeesh so2al tagreeby lel fe2a di lessa';

  @override
  String get error_backend_forbidden => 'Msh masmo7lak te3mel keda';

  @override
  String get error_backend_terms_not_accepted =>
      'Lazem tewafe2 3ala el shorot 3ashan tkammel';

  @override
  String get error_backend_invalid_birth_date => 'Ekteb tare5 milad sa7';

  @override
  String get error_backend_phone_taken =>
      'Ra2am el telefon da metsagel 2abl keda';

  @override
  String get error_backend_invalid_phone => 'Ekteb ra2am telefon sa7';

  @override
  String get error_backend_invalid_name =>
      'Ekteb esmak el awel w esm el 3ela (le7ad 50 7arf l kol wa7ed)';

  @override
  String get error_backend_purchase_pending =>
      'El daf3 lessa byet2akked. El games hatetdaf awel ma ykammel';

  @override
  String get error_backend_purchase_canceled =>
      'El daf3 etlagha, w mafeesh games etdafet';

  @override
  String get error_backend_purchase_refunded => 'El shera2 da feloso rege3t';

  @override
  String get error_backend_purchase_not_found =>
      'Ma3rafnash net2akked men el shera2 men el store lessa. Garrab tany ba3d de2i2a';

  @override
  String get error_backend_purchase_wrong_user =>
      'El shera2 da beta3 7esab tany';

  @override
  String get error_backend_wrong_app => 'El shera2 da msh lel le3ba di';

  @override
  String get error_backend_unknown_product => 'El ba2a di msh mota7a delwa2ty';

  @override
  String get error_backend_store_unavailable =>
      'Ma3rafnash newsal lel store. Felosak f amaan, garrab tany kaman shwaya';

  @override
  String get error_backend_store_not_available =>
      'El store msh mota7 3ala el gehaz da';

  @override
  String get error_backend_invalid_credentials =>
      'El email aw kelmet el ser 8alat';

  @override
  String get error_backend_email_taken =>
      'El email da metsagel 2abl keda. Sagel do5ol';

  @override
  String get error_backend_weak_password =>
      'Kelmet el ser lazem tkoon 8 7orof 3ala el a2al, w feha 7orof w ar2am';

  @override
  String get error_backend_invalid_email => 'Ekteb email sa7';

  @override
  String get error_backend_rate_limited =>
      'Mo7awlat kteer. Estanna de2i2a w 7awel tany';

  @override
  String get error_backend_invalid_reset_code =>
      'El code 8alat aw 5eles. Otlob code gdeed';

  @override
  String get error_backend_same_password => 'E5tar kelmet ser 8eer el 2adeema';

  @override
  String get error_backend_sign_up_failed =>
      'Ma3rafnash ne3mel el 7esab. Ragga3 bayanatak w 7awel tany';

  @override
  String get error_backend_negative_score_not_allowed =>
      'El no2at mayenfa3sh tenzel ta7t el sefr';

  @override
  String get error_backend_room_not_found =>
      'El oda di msh mawgooda. Et2akked men el code';

  @override
  String get error_backend_room_full => 'El oda etmalet (12 la3eb)';

  @override
  String get error_backend_team_full =>
      'El fare2 da etmala (6 la3eeba). E5tar el fare2 el tany';

  @override
  String get error_backend_room_not_in_lobby =>
      'El game bada2 5alas, w mayenfa3sh te3mel keda delwa2ty';

  @override
  String get error_backend_room_teams_incomplete =>
      'Lazem ykoon f kol fare2 la3eb 3ala el a2al';

  @override
  String get error_backend_room_code_unavailable =>
      'Ma3rafnash ne3mel oda delwa2ty, 7awel tany';

  @override
  String get error_backend_room_game => 'El game da online, efta7o men el oda';

  @override
  String get error_backend_room_not_playing => 'El game msh sha8al delwa2ty';

  @override
  String get error_backend_room_waiting =>
      'Mestanyeen el la3eeba elly fasalo yerga3o';

  @override
  String get error_backend_question_open => 'Fe so2al maftoo7 lessa';

  @override
  String get error_backend_no_open_question => 'Mafeesh so2al maftoo7 delwa2ty';

  @override
  String get error_backend_cell_closed => 'El 5ana di etle3bet 5alas';

  @override
  String get error_backend_answers_closed => 'Mayenfa3sh teb3at egaba delwa2ty';

  @override
  String get error_backend_answer_already_sent =>
      'Fare2ak ba3at el egaba 5alas';

  @override
  String get error_backend_invalid_answers => 'Ekteb el egaba (le7ad 200 7arf)';

  @override
  String get error_backend_not_revealed => 'Estanna el egaba tetkeshef el awel';

  @override
  String get error_backend_invalid_verdict =>
      'Mayenfa3sh tedy el no2at lel fare2 da fel so2al da';

  @override
  String get create_game_title => 'Le3ba gdeda';

  @override
  String get pick_categories_title => 'E5tar el fe2at';

  @override
  String pick_categories_subtitle(int perTeam, int total) {
    return '$perTeam l fare2ak w $perTeam lel fare2 el tany ($total fe2at)';
  }

  @override
  String get search_categories_hint => 'Dawwar b esm el fe2a...';

  @override
  String get random_fill => '3ashwa2y';

  @override
  String selected_count(int selected, int total) {
    return 'El mo5tar $selected/$total';
  }

  @override
  String games_left_badge(int count) {
    return 'Fadel $count';
  }

  @override
  String get no_games_left => '5elset';

  @override
  String get no_matching_categories => 'Mafeesh fe2at b el esm da';

  @override
  String get category_info_title => '3an el fe2a';

  @override
  String get game_and_teams_title => 'Esm el le3ba wel fera2';

  @override
  String get game_name_label => 'Esm el le3ba';

  @override
  String get game_name_hint => 'Masalan: Sahret el 5amees';

  @override
  String get team_a_label => 'El fare2 el awel';

  @override
  String get team_b_label => 'El fare2 el tany';

  @override
  String get required_field => 'Matloob';

  @override
  String get helpers_section_title => 'Wasa2el el mosa3da';

  @override
  String helpers_pick_hint(int count, int total) {
    return 'E5tar $count men $total l kol fare2';
  }

  @override
  String get helper_call_friend_name => 'Kallem sa7bak';

  @override
  String helper_call_friend_desc(int seconds) {
    return '3addad $seconds sanya tekallem feha sa7bak';
  }

  @override
  String get helper_ambush_name => 'El kameen';

  @override
  String get helper_ambush_desc =>
      'Fa33alo men el lo7a 2abl ma te5tar: law fare2ak 5ad el no2at, el fare2 el tany yet5esem meno nafs el no2at';

  @override
  String get helper_two_answers_name => 'Egabteen';

  @override
  String get helper_two_answers_desc =>
      'El fare2 y2ool egabteen 3ala nafs el so2al';

  @override
  String get helper_bench_player_name => 'O23od 3ala ganb';

  @override
  String get helper_bench_player_desc =>
      'Ebe3ed la3eb men el fare2 el tany 3an el so2al da';

  @override
  String get helper_bounce_back_name => 'Roddaha 3aleihom';

  @override
  String get helper_bounce_back_desc =>
      '7awwel el so2al lel fare2 el tany (yeksab aw ye5sar el no2at)';

  @override
  String get split_teams_title => '2assemly el fera2';

  @override
  String get split_teams_subtitle =>
      'Msh daroory: wazza3 el la3eeba 3ashwa2y 3ala el fare2een';

  @override
  String get players_count_label => '3add el la3eeba';

  @override
  String player_n_hint(int number) {
    return 'Esm el la3eb $number';
  }

  @override
  String get split_now_button => '2assem';

  @override
  String get split_result_title => 'Tawzee3et el fera2';

  @override
  String get split_need_more_players =>
      'Ekteb esmeen 3ala el a2al 3ashan n2assem el fera2';

  @override
  String get start_game_button => 'Ebda2 el le3ba';

  @override
  String get login_sheet_title => 'Sagel do5ol 3ashan tebda2';

  @override
  String get login_sheet_subtitle =>
      'Tasgeel saree3 offline 3ashan te7faz al3abak 3ala gehazak';

  @override
  String get login_google => 'Kammel b Google';

  @override
  String get login_apple => 'Kammel b Apple';

  @override
  String get login_continue_guest => 'Kammel';

  @override
  String get board_placeholder_title => 'Lo7et el le3ba';
}
