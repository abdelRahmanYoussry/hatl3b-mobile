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
  String get splash_loading => 'بنجهّز الملعب…';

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
  String get home_play => 'يلا نلعب!';

  @override
  String get home_continue => 'كمّل الجيم';

  @override
  String get home_sign_in => 'سجّل دخول';

  @override
  String get home_new_categories => 'فئات جديدة';

  @override
  String get home_free_game => 'جيم مجاني';

  @override
  String home_games_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جيم',
      few: '$count جيمات',
      two: 'جيمين',
      one: 'جيم واحد',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'الإعدادات';

  @override
  String get how_to_play => 'إزاي تلعب';

  @override
  String get back => 'رجوع';

  @override
  String get settings_language => 'اللغة';

  @override
  String get settings_sounds => 'الأصوات';

  @override
  String get settings_music => 'الموسيقى';

  @override
  String get settings_music_loop => 'تكرار الموسيقى';

  @override
  String settings_version(String version) {
    return 'الإصدار $version';
  }

  @override
  String get privacy_policy => 'سياسة الخصوصية';

  @override
  String get terms => 'الشروط والأحكام';

  @override
  String get guest_title => 'مش مسجل دخول';

  @override
  String get guest_body => 'سجّل عشان جيماتك ورصيدك يتحفظوا على حسابك';

  @override
  String get delete_account => 'مسح الحساب';

  @override
  String get logout_confirm_title => 'تسجيل الخروج؟';

  @override
  String get logout_confirm_body =>
      'جيماتك ورصيدك محفوظين على حسابك، وترجعلهم لما تسجّل تاني.';

  @override
  String get logout_confirm_action => 'اخرج';

  @override
  String get delete_confirm_title => 'تمسح حسابك؟';

  @override
  String delete_confirm_body(String balance) {
    return 'رصيدك ($balance) وكل ألعابك هيتمسحوا ومش هيرجعوا، والجيم المجاني مش هيتجدد لو عملت حساب تاني.';
  }

  @override
  String get delete_confirm_password => 'اكتب كلمة السر عشان تأكد';

  @override
  String get delete_confirm_action => 'امسح حسابي';

  @override
  String get account_deleted => 'حسابك اتمسح. نورتنا، ونستناك تاني!';

  @override
  String get htp_helpers_title => 'وسائل المساعدة (كل فريق بيختار 3)';

  @override
  String get htp_steps_title => 'خطوات اللعب';

  @override
  String get htp_after_question => 'بعد ما تشوف السؤال';

  @override
  String get htp_on_other_question => 'في سؤال الفريق التاني';

  @override
  String get htp_before_pick => 'قبل ما تختار السؤال';

  @override
  String get htp_call_friend => 'كلّم حد يساعدك لمدة دقيقة';

  @override
  String get htp_ambush => 'لو جاوبت صح، التاني يتخصم منه نفس النقط';

  @override
  String get htp_two_answers => 'قول إجابتين بدل واحدة';

  @override
  String get htp_bench => 'اختار لاعب من التاني يقعد برة السؤال';

  @override
  String get htp_bounce_back => 'للتاني، ولو غلط يتخصم منه';

  @override
  String get htp_step_1 => 'اختاروا 6 فئات';

  @override
  String get htp_step_2 => 'سمّوا الفريقين واختاروا المساعدات';

  @override
  String get htp_step_3 => 'الفريق اللي عليه الدور يختار سؤال ويجاوب بالكلام';

  @override
  String get htp_step_4 => 'المقدم يكشف الإجابة ويدي النقط للي جاوب صح';

  @override
  String get htp_step_5 => 'الدور بيبدّل، واللي يجمع نقط أكتر يكسب';

  @override
  String get legal_updated => 'آخر تحديث: 6 ديسمبر 2026';

  @override
  String get terms_body =>
      '1. مقدمة\nأهلًا بيك في هتلعب. استخدامك للتطبيق معناه إنك موافق على الشروط دي، فاقراها كويس قبل ما تبدأ.\n\n2. الحساب\nلازم تكون البيانات اللي بتسجل بيها صحيحة. انت مسؤول عن كلمة السر بتاعتك وعن أي حاجة بتحصل من حسابك.\n\n3. الجيم المجاني\nكل حساب جديد ليه جيم مجاني واحد بس. عمل أكتر من حساب عشان تاخد جيمات مجانية تانية ممنوع، والحسابات دي ممكن تتقفل.\n\n4. الشراء والرصيد\nالجيمات بتتشري عن طريق App Store أو Google Play، وبتتضاف لرصيدك بعد ما الدفع يتأكد. كل جيم جديد بيتخصم جيم من الرصيد، و«كمّل الجيم» مش بيتخصم.\n\n5. الاسترجاع\nالاسترجاع بيتم عن طريق Apple أو Google وحسب سياساتهم. لو فلوس باقة رجعت، الجيمات بتاعتها بتتشال من رصيدك.\n\n6. المحتوى\nالأسئلة والصور والأصوات والفيديوهات اللي في اللعبة ملك هتلعب أو أصحابها، وممنوع نسخها أو استخدامها بره التطبيق.\n\n7. الاستخدام المقبول\nممنوع استخدام التطبيق في أي حاجة مخالفة للقانون، أو محاولة الوصول لبيانات حد تاني، أو التلاعب بالرصيد.\n\n8. التعديلات\nممكن نعدّل الشروط دي من وقت للتاني، وهنبلّغك جوه التطبيق لو فيه تغيير مهم.\n\n9. التواصل\nلو عندك أي سؤال، تقدر تكلمنا على hatl3abgame@gmail.com.';

  @override
  String get privacy_body =>
      '1. البيانات اللي بنجمعها\nالاسم، والإيميل، ورقم التليفون، وتاريخ الميلاد، وأسامي الفرق واللاعبين اللي بتكتبها، وسجل الجيمات والمشتريات.\n\n2. بنستخدمها في إيه\nعشان نشغّل حسابك، ونحفظ رصيدك وجيماتك، ونمنع تكرار الأسئلة، ونبعتلك كود «نسيت كلمة السر».\n\n3. الدفع\nالدفع كله بيتم عن طريق Apple وGoogle. إحنا مش بنشوف ولا بنحفظ أي بيانات كارت.\n\n4. مشاركة البيانات\nمش بنبيع بياناتك لأي حد. بنستخدم خدمات بتساعدنا نشغّل التطبيق (زي السيرفر وإرسال الإيميلات)، وبيلتزموا بحماية البيانات.\n\n5. حفظ البيانات\nبياناتك بتفضل محفوظة طول ما حسابك موجود. لما تمسح حسابك، كل بياناتك بتتمسح، ما عدا سجل المشتريات من غير اسمك، عشان القانون والمتاجر بيطلبوه.\n\n6. الأطفال\nالتطبيق للعيلة كلها، بس إنشاء الحساب والشراء مسؤولية الشخص الكبير اللي عامل الحساب.\n\n7. حقوقك\nتقدر تعدّل بياناتك أو تمسح حسابك في أي وقت من الإعدادات، أو تطلب نسخة من بياناتك.\n\n8. التواصل\nلو عندك أي سؤال عن خصوصيتك، كلمنا على privacy@hatl3ab.com.';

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
  String get retry => 'جرّب تاني';

  @override
  String get error_title => 'حصلت مشكلة';

  @override
  String get no_internet_title => 'النت فصل!';

  @override
  String get no_internet_body =>
      'اتأكد من الواي فاي أو الداتا وجرّب تاني. لو كان فيه جيم شغال، متحفظ على موبايلك.';

  @override
  String get loading_categories => 'بنحضّر الفئات...';

  @override
  String get game_saved => 'اتحفظ الجيم، كمّلوه وقت ما تحبوا';

  @override
  String get board_offline =>
      'النت فصل. كمّلوا لعب عادي، والجيم بيتحفظ على الموبايل';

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
      'مفيش أوضة بالكود ده، اتأكد منه وجرّب تاني';

  @override
  String get error_backend_room_full =>
      'الأوضة مليانة (12 لاعب)، مش هينفع تدخل دلوقتي';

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
  String get error_backend_room_ended =>
      'الجيم ده خلص. اطلب كود جديد من صاحب الأوضة';

  @override
  String get error_backend_room_paused => 'الجيم واقف. دوس «كمّل الجيم» الأول';

  @override
  String get error_backend_bench_one_player =>
      'مينفعش: الفريق التاني فيه لاعب واحد بس';

  @override
  String get error_backend_room_team_offline =>
      'لازم لاعب واحد متصل على الأقل في كل فريق';

  @override
  String get error_backend_acting_not_online =>
      'فئات التمثيل مش بتتلعب أونلاين. اختار فئة تانية';

  @override
  String get error_backend_room_not_finished => 'الجيم لسه ما خلصش';

  @override
  String get error_backend_question_open => 'في سؤال مفتوح لسه';

  @override
  String get error_backend_no_open_question => 'مفيش سؤال مفتوح دلوقتي';

  @override
  String get error_backend_cell_closed => 'الخانة دي اتلعبت خلاص';

  @override
  String get error_backend_answers_closed => 'الإجابة اتكشفت خلاص';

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
  String get team_b_label => 'الفريق التاني';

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
  String get helper_bench_player_tile => 'على جنب';

  @override
  String get helper_bench_player_desc =>
      'لاعب من الفريق التاني يقعد برّه وهم بيجاوبوا سؤالهم';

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
  String get split_need_all_names => 'اكتب أسامي كل اللاعبين، أو قلّل العدد';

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

  @override
  String get gate_ribbon => 'أول جيم مجاني';

  @override
  String get gate_title => 'جيمك الأول عليه هدية!';

  @override
  String get gate_body => 'سجّل في دقيقة، ونحفظلك جيماتك ورصيدك على أي موبايل.';

  @override
  String get gate_sign_up => 'يلا نسجّل';

  @override
  String get gate_have_account => 'عندي حساب';

  @override
  String get close => 'اقفل';

  @override
  String signup_step(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get signup_name_title => 'اسمك إيه يا بطل؟';

  @override
  String get signup_name_body => 'عشان نناديك باسمك في اللعب';

  @override
  String get first_name => 'الاسم الأول';

  @override
  String get last_name => 'اسم العائلة';

  @override
  String get name_invalid => 'اكتب اسمك واسم العيلة، لحد 50 حرف لكل واحد';

  @override
  String get next => 'التالي';

  @override
  String get signup_contact_title => 'إزاي نوصلك؟';

  @override
  String get signup_contact_body => 'عشان نرجّعلك حسابك لو نسيته';

  @override
  String get email => 'الإيميل';

  @override
  String get phone => 'رقم التليفون';

  @override
  String get email_invalid => 'اكتب الإيميل كامل، زي name@email.com';

  @override
  String get email_taken => 'الإيميل ده عليه حساب';

  @override
  String get email_taken_sign_in => 'ادخل بالإيميل ده';

  @override
  String get phone_invalid => 'الرقم ناقص، اتأكد منه';

  @override
  String get country_title => 'اختار البلد';

  @override
  String get country_search => 'دوّر على بلد...';

  @override
  String get country_pick => 'اختار كود البلد';

  @override
  String get signup_birthday_title => 'عيد ميلادك امتى؟ عشان نحتفل معاك';

  @override
  String get signup_birthday_body => 'اكتبه بإيدك أو دوس على الكالندر';

  @override
  String get birthday => 'تاريخ الميلاد';

  @override
  String get birthday_invalid => 'التاريخ ده مش مظبوط، اكتبه يوم / شهر / سنة';

  @override
  String get birthday_picker_title => 'تاريخ ميلادك';

  @override
  String get birthday_picker_hint => 'أو اكتب التاريخ بإيدك في الخانة';

  @override
  String get birthday_open_picker => 'افتح الكالندر';

  @override
  String get months =>
      'يناير,فبراير,مارس,أبريل,مايو,يونيو,يوليو,أغسطس,سبتمبر,أكتوبر,نوفمبر,ديسمبر';

  @override
  String get signup_password_title => 'آخر خطوة! اختار كلمة سر';

  @override
  String get password_rule => '8 حروف على الأقل، وفيها حروف وأرقام';

  @override
  String get password => 'كلمة السر';

  @override
  String get password_confirm => 'تأكيد كلمة السر';

  @override
  String get password_confirm_hint => 'أكّد كلمة السر';

  @override
  String get password_mismatch => 'كلمتين السر مش زي بعض';

  @override
  String get password_show => 'اظهر كلمة السر';

  @override
  String get password_hide => 'اخفي كلمة السر';

  @override
  String get terms_agree => 'موافق على';

  @override
  String get signup_submit => 'افتح جيمي المجاني';

  @override
  String welcome_title(String name) {
    return 'أهلًا يا $name!';
  }

  @override
  String get welcome_body => 'جيمك المجاني اتفتح. جمّع الفريقين ويلا نلعب!';

  @override
  String get welcome_action => 'يلا على الملعب';

  @override
  String get signin_title => 'رجعت يا بطل!';

  @override
  String get signin_body => 'ادخل وكمّل جيماتك من مكان ما وقفت';

  @override
  String get signin_wrong_title => 'جرّب تاني يا بطل!';

  @override
  String get signin_wrong_body => 'اتأكد من الإيميل وكلمة السر';

  @override
  String get signin_wrong => 'إجابة غلط! الإيميل أو كلمة السر مش مظبوطين';

  @override
  String get forgot_password => 'نسيت كلمة السر؟';

  @override
  String get signin_action => 'ادخل الملعب';

  @override
  String get no_account => 'معندكش حساب؟';

  @override
  String get sign_up => 'سجّل';

  @override
  String get reset_email_title => 'نسيت كلمة السر؟ ولا يهمك';

  @override
  String get reset_email_body => 'هنبعتلك كود على إيميلك';

  @override
  String get reset_email_hint =>
      'اكتب إيميلك، وهنبعتلك كود من 6 أرقام تغيّر بيه كلمة السر.';

  @override
  String get reset_send => 'ابعت الكود';

  @override
  String get code_title => 'شوف إيميلك!';

  @override
  String get code_body => 'لو الإيميل متسجل، هيوصلك كود من 6 أرقام';

  @override
  String code_hint(String email) {
    return 'اكتب الكود اللي وصلك على $email';
  }

  @override
  String code_digit(int index) {
    return 'رقم $index من الكود';
  }

  @override
  String get code_wrong => 'الكود ده غلط، صلّحه وجرّب تاني';

  @override
  String get code_expired_title => 'الكود خلص وقته';

  @override
  String get code_expired_body => 'الكود بيفضل شغال ساعة بس';

  @override
  String get code_expired => 'الكود ده انتهى، اطلب كود جديد';

  @override
  String get code_not_arrived => 'الكود مش واصل؟';

  @override
  String get code_resend => 'ابعت كود جديد';

  @override
  String code_resend_in(String time) {
    return 'ابعت كود جديد بعد $time';
  }

  @override
  String code_sent(String email) {
    return 'بعتنا كود جديد على $email';
  }

  @override
  String get new_password_title => 'كلمة سر جديدة، وارجع للعب';

  @override
  String get new_password => 'كلمة السر الجديدة';

  @override
  String get new_password_save => 'احفظ وادخل الملعب';

  @override
  String cg_pick_title(int count) {
    return 'اختار $count فئات';
  }

  @override
  String cg_step(int step, int total) {
    return '$step من $total';
  }

  @override
  String get cg_search => 'دوّر على فئة...';

  @override
  String cg_section_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فئة',
      few: '$count فئات',
      two: 'فئتين',
      one: 'فئة واحدة',
    );
    return '$_temp0';
  }

  @override
  String cg_left(int count) {
    return 'باقي $count';
  }

  @override
  String get cg_try => 'جرّب';

  @override
  String get cg_slot_empty => 'مكان فاضي';

  @override
  String cg_remove(String name) {
    return 'شيل $name';
  }

  @override
  String get cg_collapse => 'اقفل القسم';

  @override
  String get cg_expand => 'افتح القسم';

  @override
  String get trial_chip => 'سؤال تجريبي';

  @override
  String get trial_note => 'السؤال ده عشان تشوف الفئة بس، ومش بيتحسب من الجيم';

  @override
  String get trial_reveal => 'اظهر الإجابة';

  @override
  String get trial_answer => 'الإجابة:';

  @override
  String get trial_pick => 'اختار الفئة دي';

  @override
  String get trial_unpick => 'شيل الفئة دي';

  @override
  String get cg_teams_title => 'الفرق والمساعدات';

  @override
  String get cg_game_name => 'اسم الجيم';

  @override
  String cg_game_default(String day) {
    return 'جيم $day';
  }

  @override
  String get weekdays => 'الاتنين,التلات,الأربع,الخميس,الجمعة,السبت,الحد';

  @override
  String cg_helpers_count(int count, int total) {
    return 'اختار $count من $total';
  }

  @override
  String get cg_start => 'ابدأ اللعب';

  @override
  String get split_body => 'اكتب أسامي اللاعبين ونقسّمهم عشوائي';

  @override
  String get split_names => 'أسامي اللاعبين';

  @override
  String split_player(int number) {
    return 'لاعب $number';
  }

  @override
  String get split_action => 'قسّم الفرق';

  @override
  String get split_agree => 'اتفقنا';

  @override
  String get split_again => 'قسّم تاني';

  @override
  String get decrease => 'قلّل';

  @override
  String get increase => 'زوّد';

  @override
  String get no_balance_title => 'رصيدك خلص';

  @override
  String get no_balance_body => 'اشحن رصيدك من الباقات وارجع كمّل الجيم';

  @override
  String get game_end => 'أنهي الجيم';

  @override
  String get game_end_title => 'تنهي الجيم؟';

  @override
  String get game_end_body => 'هنحسب النتيجة دلوقتي ونعلن الفايز.';

  @override
  String get game_exit => 'اخرج';

  @override
  String get game_exit_title => 'تخرج من الجيم؟';

  @override
  String get game_exit_body =>
      'الجيم هيتحفظ زي ما هو، وتقدر تكمّله من الرئيسية في أي وقت.';

  @override
  String get game_keep_playing => 'كمّل اللعب';

  @override
  String get game_vs => 'VS';

  @override
  String game_score_minus(String team) {
    return 'نقّص نقط $team';
  }

  @override
  String game_score_plus(String team) {
    return 'زوّد نقط $team';
  }

  @override
  String game_score(String team, int score) {
    return '$team: $score';
  }

  @override
  String game_helper_used(String name) {
    return '$name، اتستخدمت';
  }

  @override
  String get game_ambush_arm => 'فعّل الكمين';

  @override
  String game_cell(String category, int points) {
    return '$category $points';
  }

  @override
  String game_helpers_of(String team) {
    return 'مساعدات $team';
  }

  @override
  String get game_answer => 'الإجابة';

  @override
  String game_bench_named(String name, String team) {
    return '$name من $team برّه السؤال ده';
  }

  @override
  String game_bench_any(String team) {
    return 'لاعب من $team يقعد على جنب في السؤال ده';
  }

  @override
  String game_bounce_banner(String team) {
    return '«ردّها عليهم»: $team بيجاوب';
  }

  @override
  String game_ambush_banner(String team, String other, int points) {
    return 'الكمين: لو $team جاوب صح، $other يخسر $points';
  }

  @override
  String game_two_answers_banner(String team) {
    return 'إجابتين: $team يقدر يجاوب مرتين';
  }

  @override
  String get acting_chip => 'تمثيل';

  @override
  String get acting_title => 'تعالى يا ممثل!';

  @override
  String get acting_body => 'امسح الكود بموبايلك، والكلمة هتظهر لك لوحدك';

  @override
  String get acting_ready => 'الممثل شاف الكلمة';

  @override
  String get acting_go_title => 'الممثل شاف الكلمة. يلا!';

  @override
  String get acting_go_body => 'من غير كلام ولا كتابة... إشارات وبس';

  @override
  String get media_play => 'شغّل';

  @override
  String get media_pause => 'وقّف';

  @override
  String get media_fullscreen => 'ملء الشاشة';

  @override
  String get media_failed => 'الميديا مش راضية تشتغل';

  @override
  String get who_gets_points => 'مين ياخد النقط؟';

  @override
  String get nobody_answered => 'محدش جاوب صح';

  @override
  String get back_to_board => 'رجوع للوحة';

  @override
  String get back_to_question => 'ارجع للسؤال';

  @override
  String bounce_question(String team) {
    return '$team جاوب صح؟';
  }

  @override
  String bounce_yes(int points, String team) {
    return 'أيوه، +$points ل$team';
  }

  @override
  String bounce_no(int points, String team) {
    return 'لأ، −$points من $team';
  }

  @override
  String get call_friend_ready => 'اتصلوا، ولما صاحبكم يرد دوسوا «ابدأ»';

  @override
  String get call_friend_running => 'عداد السؤال واقف لحد ما المكالمة تخلص';

  @override
  String get helper_use => 'استخدمها';

  @override
  String call_friend_waiting(String name) {
    return 'مستنيين «ابدأ» من $name';
  }

  @override
  String get call_friend_start => 'ابدأ';

  @override
  String get call_friend_end => 'إنهاء';

  @override
  String bench_pick_title(String team) {
    return 'مين من $team يقعد على جنب؟';
  }

  @override
  String get bench_pick_body => 'اللاعب ده مش هيشارك في السؤال ده بس';

  @override
  String get result_winner => 'الفايز';

  @override
  String get result_draw_label => 'النتيجة';

  @override
  String get result_draw_title => 'تعادل!';

  @override
  String result_win_body(int score, int diff) {
    return 'كسبوا بـ $score نقطة، والفرق $diff نقطة';
  }

  @override
  String result_draw_body(int score) {
    return 'الفريقين جابوا $score نقطة';
  }

  @override
  String get result_both => 'الفريقين';

  @override
  String get points_unit => 'نقطة';

  @override
  String get play_again => 'العب تاني';

  @override
  String get home => 'الرئيسية';

  @override
  String get balance_title => 'رصيدي';

  @override
  String get balance_yours => 'رصيدك';

  @override
  String get balance_history => 'سجل المشتريات';

  @override
  String get balance_history_empty => 'لسه ماشتريتش جيمات';

  @override
  String get purchase_done => 'تم';

  @override
  String get purchase_refunded => 'اترجع';

  @override
  String get balance_free_available => 'الجيم المجاني: متاح';

  @override
  String get balance_free_used => 'الجيم المجاني: اتلعب';

  @override
  String balance_owed(String games) {
    return 'عليك $games. هيتخصم من الشراء الجاي';
  }

  @override
  String get buy_games => 'اشتري جيمات';

  @override
  String get packages_subtitle => 'اختار الباقة اللي تناسبك';

  @override
  String get packages_best => 'أوفر';

  @override
  String get packages_empty => 'مفيش باقات دلوقتي';

  @override
  String get packages_demo_note =>
      'وضع تجريبي: مفيش فلوس بتتدفع، والجيمات بتتضاف على رصيدك';

  @override
  String get packages_note =>
      'الدفع عن طريق App Store أو Google Play، والجيمات بتتضاف لرصيدك على طول';

  @override
  String price_egp(String amount) {
    return '$amount جنيه';
  }

  @override
  String price_per_game(String price) {
    return '$price للجيم';
  }

  @override
  String get out_of_games_title => 'رصيدك خلص!';

  @override
  String get out_of_games_subtitle => 'اختار باقة وكمّل على الجيم ده';

  @override
  String get pay_success_title => 'الدفع تمّ بنجاح!';

  @override
  String pay_success_body(String added, String total) {
    return '$added اتضافوا لرصيدك. رصيدك دلوقتي $total.';
  }

  @override
  String pay_success_in_game_body(String added) {
    return '$added اتضافوا لرصيدك. والجيم ده هيتخصم منهم.';
  }

  @override
  String get pay_failed_title => 'أوبس! الدفع ماتمّش';

  @override
  String get pay_failed_body =>
      'مفيش جيمات اتضافت لرصيدك. جرّب تاني، أو راجع طريقة الدفع في المتجر.';

  @override
  String get pay_try_again => 'حاول تاني';

  @override
  String get pay_pending_title => 'بنأكد الدفع مع المتجر';

  @override
  String get pay_pending_body =>
      'الدفع وصل وبنتأكد منه. لو النت فصل، الجيمات هتتضاف لوحدها أول ما يرجع، وفلوسك مش هتضيع.';

  @override
  String get game_status_active => 'شغالة';

  @override
  String get game_status_finished => 'خلصت';

  @override
  String get my_games_continue => 'كمّل';

  @override
  String my_games_question(int number, int total) {
    return 'سؤال $number من $total';
  }

  @override
  String my_games_winner(String name) {
    return 'الفايز: $name';
  }

  @override
  String get my_games_draw => 'تعادل';

  @override
  String get my_games_empty_title => 'لسه ملعبتش أي جيم';

  @override
  String get my_games_empty_body =>
      'أول جيم تلعبه هيتحفظ هنا، وتقدر تكمّله في أي وقت.';

  @override
  String get my_games_offline => 'مفيش نت: دي الجيمات اللي على الموبايل بس';

  @override
  String get full_name => 'الاسم بالكامل';

  @override
  String get full_name_hint => 'اسمك واسم العيلة';

  @override
  String get birthday_pick_hint => 'دوس واختار اليوم والشهر والسنة';

  @override
  String get choice_mode_title => 'هتلعبوا إزاي؟';

  @override
  String get choice_mode_subtitle => 'اختار طريقة اللعب';

  @override
  String get choice_offline => 'أوفلاين';

  @override
  String get choice_offline_body => 'كلكم قدام موبايل واحد أو تلفزيون';

  @override
  String get choice_online => 'أونلاين';

  @override
  String get choice_online_body => 'كل واحد بموبايله، وانتوا في مكالمة';

  @override
  String get choice_room_subtitle => 'تعمل أوضة جديدة ولا تدخل أوضة صاحبك؟';

  @override
  String get choice_create_room => 'اعمل أوضة';

  @override
  String get choice_create_room_body => 'وابعت الكود لصحابك';

  @override
  String get choice_join_room => 'ادخل بكود';

  @override
  String get choice_join_room_body => 'معاك كود من صاحب الأوضة';

  @override
  String get category_offline_only => 'أوفلاين بس';

  @override
  String get room_join_title => 'ادخل الأوضة!';

  @override
  String get room_join_body => 'الكود عند صاحب الأوضة';

  @override
  String get room_join_hint => 'اكتب كود الأوضة (6 أرقام)';

  @override
  String get room_join_action => 'ادخل';

  @override
  String get room_ready_title => 'الأوضة جاهزة!';

  @override
  String get room_ready_body => 'ابعت الكود لصحابك على واتساب عشان يدخلوا';

  @override
  String get room_copy_code => 'انسخ الكود';

  @override
  String get room_code_copied => 'اتنسخ الكود';

  @override
  String get room_code => 'الكود';

  @override
  String get room_code_title => 'كود الأوضة';

  @override
  String room_code_label(String code) {
    return 'كود الأوضة $code';
  }

  @override
  String get room_send_code => 'ابعت الكود';

  @override
  String room_invite(String code) {
    return 'ادخل الجيم معانا على «هتلعب». كود الأوضة: $code';
  }

  @override
  String get room_invite_copied => 'اتنسخت رسالة بالكود، الزقها لصحابك';

  @override
  String get room_lobby_title => 'غرفة الانتظار';

  @override
  String room_waiting_for(String name) {
    return 'مستنيين $name يبدأ';
  }

  @override
  String get room_shuffle => 'قسّملي';

  @override
  String get room_no_team_yet => 'لسه ما اختارش فريق';

  @override
  String get room_pick_seat => 'اختار فريقك: دوس على أي كرسي فاضي';

  @override
  String room_you(String name) {
    return '$name (انت)';
  }

  @override
  String room_switch_hint(String team, String other) {
    return 'انت في $team. عايز تغيّر؟ دوس على كرسي فاضي في $other';
  }

  @override
  String get room_need_players =>
      'لازم لاعب واحد على الأقل في كل فريق عشان تبدأ';

  @override
  String room_need_helpers(int count) {
    return 'كل فريق لازم يختار $count مساعدات';
  }

  @override
  String get room_move_hint => 'عايز تنقل حد؟ دوس عليه يروح للفريق التاني';

  @override
  String get room_full_hint =>
      'الفرق كاملة. عايز تبدّل اتنين؟ دوس على لاعب من كل فريق';

  @override
  String room_swap_with(String name) {
    return 'اختار حد من الفريق التاني يبدّل مع $name';
  }

  @override
  String room_moved(String name, String team) {
    return '$name راح عند $team';
  }

  @override
  String get room_undo_move => 'رجّعه';

  @override
  String room_swapped(String first, String second) {
    return '$first و$second اتبدّلوا';
  }

  @override
  String get room_undo_swap => 'رجّعهم';

  @override
  String get room_seat_empty => 'فاضي';

  @override
  String room_seat_connected(String name) {
    return '$name، متصل';
  }

  @override
  String room_seat_offline(String name) {
    return '$name، مش متصل';
  }

  @override
  String get room_close_title => 'تقفل الأوضة؟';

  @override
  String get room_close_body =>
      'اللاعيبة هيخرجوا من الأوضة، ومش هيتخصم منك جيم، لأن الجيم لسه ما بدأش.';

  @override
  String get room_close => 'اقفلها';

  @override
  String get room_closed_title => 'الأوضة اتقفلت';

  @override
  String room_closed_body(String name) {
    return '$name (صاحب الأوضة) قفل الأوضة قبل ما الجيم يبدأ.';
  }

  @override
  String get room_gone_title => 'انت برة الأوضة';

  @override
  String get room_gone_body =>
      'مبقتش في الأوضة دي. لو معاك الكود تقدر تدخل تاني.';

  @override
  String get room_leave_title => 'تخرج من الأوضة؟';

  @override
  String get room_leave_body => 'تقدر ترجع بنفس الكود في أي وقت.';

  @override
  String get room_start_title => 'يلا بينا!';

  @override
  String get room_start_body =>
      'اتأكدوا إنكم كلكم في مكالمة برّه التطبيق (واتساب أو جوجل ميت)، عشان تجاوبوا بالكلام.';

  @override
  String get room_start_action => 'تمام، إحنا في مكالمة';

  @override
  String room_owner_reveals(String name) {
    return '$name هيكشف الإجابة';
  }

  @override
  String room_benched_title(String name) {
    return '$name، اقعد على جنب السؤال ده';
  }

  @override
  String room_benched_body(String team) {
    return '$team استخدم «اقعد على جنب». السؤال هيرجع يظهر عندك لما يخلص.';
  }

  @override
  String get room_bench_title => 'مين يقعد على جنب؟';

  @override
  String room_bench_body(String team) {
    return 'اختار لاعب من $team. السؤال هيتخفى من موبايله لحد ما يخلص.';
  }

  @override
  String room_player_away(String name) {
    return 'النت فصل عند $name، والجيم مكمّل';
  }

  @override
  String get room_back_in_game => 'رجعت للجيم';

  @override
  String get room_exit_title => 'عايز تخرج؟';

  @override
  String get room_exit_body =>
      'لو خرجت، الجيم هيقف عند الكل لحد ما ترجع. ولو كمّلتها أوفلاين، الأوضة هتتقفل والجيم يكمل على موبايلك بس.';

  @override
  String get room_exit_player_body =>
      'هتسيب الأوضة، والجيم هيكمل مع الباقيين من غيرك.';

  @override
  String get room_offline_action => 'كمّلها أوفلاين';

  @override
  String get room_offline_title => 'تكمّلها أوفلاين؟';

  @override
  String get room_offline_body =>
      'الجيم هيكمل على موبايلك بس، واللاعيبة هيخرجوا من الأوضة. ومش هينفع ترجّعها أونلاين تاني.';

  @override
  String get room_moved_offline_title => 'الجيم كمّل أوفلاين';

  @override
  String room_moved_offline_body(String name) {
    return '$name كمّل الجيم على موبايله، فالأوضة اتقفلت.';
  }

  @override
  String get room_paused_title => 'الجيم واقف';

  @override
  String room_paused_body(String name) {
    return 'النت فصل عند $name (صاحب الأوضة). أول ما النت يرجع، الجيم هيكمل من نفس المكان.';
  }

  @override
  String room_paused_left_body(String name) {
    return 'صاحب الأوضة ($name) خرج من الأوضة. الجيم واقف لحد ما يرجع، وهيكمل من نفس المكان.';
  }

  @override
  String room_paused_back_body(String name) {
    return '$name رجع الأوضة. الجيم هيكمل أول ما يدوس «كمّل الجيم».';
  }

  @override
  String get room_connection_lost => 'النت فصل عندك… بنحاول نرجّعك';

  @override
  String get room_connection_slow => 'النت ضعيف عندك… بنجيب آخر تحديث';

  @override
  String room_bench_one_player(String team) {
    return 'مينفعش: $team فيه لاعب واحد بس';
  }

  @override
  String room_bench_needs_two(String team) {
    return '«اقعد على جنب» محتاجة لاعبين اتنين في $team. غيّرها أو استنى لاعب كمان';
  }

  @override
  String get room_paused_leave => 'اخرج من الجيم';

  @override
  String get room_back_title => 'رجعت!';

  @override
  String room_back_summary(int number, int total, String team) {
    return 'الجيم واقف عند سؤال $number من $total · الدور على $team';
  }

  @override
  String get room_back_resume => 'كمّل الجيم';

  @override
  String room_team_offline(String team) {
    return 'محدش متصل في $team. ابعتلهم الكود أو كمّلها أوفلاين';
  }

  @override
  String get room_helpers_left => 'المساعدات اللي فاضلة';

  @override
  String room_connected(int count, int total) {
    return '$count/$total متصلين';
  }

  @override
  String room_closed_players(String names) {
    return 'قافل: $names';
  }

  @override
  String get room_late_title => 'ادخل الجيم';

  @override
  String get room_late_running => 'الجيم شغّال';

  @override
  String room_late_hint(int number, int total) {
    return 'الجيم شغّال (سؤال $number من $total). دوس على كرسي فاضي وادخل على طول';
  }

  @override
  String get game_status_online_paused => 'أونلاين · واقف';

  @override
  String my_games_room(String code) {
    return 'أوضة $code';
  }

  @override
  String get my_games_continue_online => 'كمّل أونلاين';
}

/// The translations for Arabic, using the Latin script (`ar_Latn`).
class LocArLatn extends LocAr {
  LocArLatn() : super('ar_Latn');

  @override
  String get app_name => 'Hatl3ab';

  @override
  String get splash_loading => 'Bengahhez el mal3ab…';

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
  String get home_play => 'Yalla nel3ab!';

  @override
  String get home_continue => 'Kammel el game';

  @override
  String get home_sign_in => 'Sagel dokhool';

  @override
  String get home_new_categories => 'Fe2at gedida';

  @override
  String get home_free_game => 'Game magani';

  @override
  String home_games_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count games',
      two: 'gameen',
      one: 'game wa7ed',
    );
    return '$_temp0';
  }

  @override
  String get settings => 'El e3dadat';

  @override
  String get how_to_play => 'Ezay tel3ab';

  @override
  String get back => 'Rogoo3';

  @override
  String get settings_language => 'El logha';

  @override
  String get settings_sounds => 'El aswat';

  @override
  String get settings_music => 'El mazzika';

  @override
  String get settings_music_loop => 'Karrar el mazzika';

  @override
  String settings_version(String version) {
    return 'El esdar $version';
  }

  @override
  String get privacy_policy => 'Seyaset el khososeya';

  @override
  String get terms => 'El shorot wel a7kam';

  @override
  String get guest_title => 'Mesh mesagel dokhool';

  @override
  String get guest_body =>
      'Sagel 3ashan gamatak we rasidak yet7fazo 3ala 7sabak';

  @override
  String get delete_account => 'Mas7 el 7esab';

  @override
  String get logout_confirm_title => 'Tesgeel el khorog?';

  @override
  String get logout_confirm_body =>
      'Gamatak we rasidak ma7fouzeen 3ala 7sabak, we terga3laha lama tesagel tany.';

  @override
  String get logout_confirm_action => 'Okhrog';

  @override
  String get delete_confirm_title => 'Temsa7 7sabak?';

  @override
  String delete_confirm_body(String balance) {
    return 'Rasidak ($balance) we kol al3abak hayetmes7o we mesh hayerga3o, wel game el magani mesh hayetgadded law 3amalt 7esab tany.';
  }

  @override
  String get delete_confirm_password => 'Ekteb kelmet el ser 3ashan t2akked';

  @override
  String get delete_confirm_action => 'Emsa7 7sabi';

  @override
  String get account_deleted => '7sabak etmasa7. Nawartena, we nestannak tany!';

  @override
  String get htp_helpers_title => 'Wasa2el el mosa3da (kol fari2 beyekhtar 3)';

  @override
  String get htp_steps_title => 'Khatawat el le3b';

  @override
  String get htp_after_question => 'Ba3d ma teshoof el so2al';

  @override
  String get htp_on_other_question => 'F so2al el fare2 el tany';

  @override
  String get htp_before_pick => '2abl ma tekhtar el so2al';

  @override
  String get htp_call_friend => 'Kallem 7ad yesa3dak lemoddet de2i2a';

  @override
  String get htp_ambush =>
      'Law gawebt sa7, el tany yetkhesem meno nafs el no2at';

  @override
  String get htp_two_answers => '2ool egabteen badal wa7da';

  @override
  String get htp_bench => 'Ekhtar la3eb men el tany yo23od barra el so2al';

  @override
  String get htp_bounce_back => 'Lel tany, we law ghelet yetkhesem meno';

  @override
  String get htp_step_1 => 'Ekhtaro 6 fe2at';

  @override
  String get htp_step_2 => 'Sammo el fari2een we ekhtaro el mosa3dat';

  @override
  String get htp_step_3 =>
      'El fari2 elly 3aleeh el door yekhtar so2al we yegaweb bel kalam';

  @override
  String get htp_step_4 =>
      'El mo2addem yekshef el egaba we yeddy el no2at lelly gaweb sa7';

  @override
  String get htp_step_5 =>
      'El door beyebaddel, welly yegma3 no2at aktar yeksab';

  @override
  String get legal_updated => 'A5er ta7dees: 6 December 2026';

  @override
  String get terms_body =>
      '1. Mo2addema\nAhlan bik fe Hatl3ab. Estekhdamak lel app ma3nah enak mewafe2 3ala el shorot di, fe 2raha kwayes 2abl ma tebda2.\n\n2. El 7esab\nLazem el bayanat elly betsagel beha tkoon sa7ee7a. Enta mas2ool 3an kelmet el ser beta3tak we 3an ay 7aga bet7sal men 7sabak.\n\n3. El game el magani\nKol 7esab gedid leeh game magani wa7ed bas. 3amal aktar men 7esab 3ashan takhod games magania tanya mamnoo3, wel 7esabat di momken tet2efel.\n\n4. El shera2 wel rasid\nEl games betteshery 3an taree2 App Store aw Google Play, we betetdaf le rasidak ba3d ma el daf3 yet2akked. Kol game gedid beyetkhesem game men el rasid, we «Kammel el game» mesh beyetkhesem.\n\n5. El estergaa3\nEl estergaa3 beyetem 3an taree2 Apple aw Google we 7asab seyasathom. Law felous ba2a ragaa3et, el games beta3etha betetshal men rasidak.\n\n6. El mo7tawa\nEl as2ela wel sowar wel aswat wel videos elly fel le3ba melk Hatl3ab aw as7abha, we mamnoo3 naskhaha aw estekhdamha barra el app.\n\n7. El estekhdam el ma2bool\nMamnoo3 estekhdam el app fe ay 7aga mokhalfa lel 2anoon, aw mo7awlet el wosool le bayanat 7ad tany, aw el tala3ob bel rasid.\n\n8. El ta3deelat\nMomken n3adel el shorot di men wa2t lel tany, we hanballaghak gowwa el app law feeh taghyeer mohem.\n\n9. El tawasol\nLaw 3andak ay so2al, te2dar tkallemna 3ala hatl3abgame@gmail.com.';

  @override
  String get privacy_body =>
      '1. El bayanat elly bengma3ha\nEl esm, wel email, we ra2am el telephone, we tarikh el milad, we asamy el fera2 wel la3eba elly betektebha, we segel el games wel moshtarayat.\n\n2. Bnestakhdemha fe eh\n3ashan nshaghal 7sabak, we ne7faz rasidak we gamatak, we nemna3 tekrar el as2ela, we nab3atlak code «Neseet kelmet el ser».\n\n3. El daf3\nEl daf3 kollo beyetem 3an taree2 Apple we Google. E7na mesh bensoof wala bene7faz ay bayanat card.\n\n4. Mosharket el bayanat\nMesh bnbee3 bayanatak le ay 7ad. Bnestakhdem khadamat betsa3edna nshaghal el app (zay el server we ersal el emails), we beyeltezmo be 7emayet el bayanat.\n\n5. 7efz el bayanat\nBayanatak betfdal ma7foza tool ma 7sabak mawgood. Lama temsa7 7sabak, kol bayanatak betetmese7, ma 3ada segel el moshtarayat men gheer esmak, 3ashan el 2anoon wel matager beyetlobo.\n\n6. El atfal\nEl app lel 3eela kollaha, bas ensha2 el 7esab wel shera2 mas2oleyet el shakhs el kebeer elly 3amel el 7esab.\n\n7. 7o2ookak\nTe2dar t3adel bayanatak aw temsa7 7sabak fe ay wa2t men el e3dadat, aw totlob noskha men bayanatak.\n\n8. El tawasol\nLaw 3andak ay so2al 3an khososeytak, kallemna 3ala privacy@hatl3ab.com.';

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
  String get retry => 'Garrab tany';

  @override
  String get error_title => '7asalet moshkela';

  @override
  String get no_internet_title => 'El net fasal!';

  @override
  String get no_internet_body =>
      'Et2akked men el wifi aw el data we garrab tany. Law kan feeh game shaghal, mat7fooz 3ala mobilak.';

  @override
  String get loading_categories => 'Bne7adar el fe2at...';

  @override
  String get game_saved => 'Et7afaz el game, kammelo wa2t ma t7ebbo';

  @override
  String get board_offline =>
      'El net fasal. Kammelo le3b 3ady, wel game bayet7efez 3al mobile';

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
      'Mafeesh oda bel code da, et2aked menno w garrab tany';

  @override
  String get error_backend_room_full =>
      'El oda malyana (12 la3eb), msh hynfa3 tod5ol delwa2ty';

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
  String get error_backend_room_ended =>
      'El game da 5eles. Otlob code gedid men sa7eb el oda';

  @override
  String get error_backend_room_paused =>
      'El game wa2ef. Dos «Kammel el game» el awel';

  @override
  String get error_backend_bench_one_player =>
      'Mayenfa3sh: el faree2 el tany feeh la3eb wa7ed bas';

  @override
  String get error_backend_room_team_offline =>
      'Lazem la3eb wa7ed metasel 3ala el a2al fe kol faree2';

  @override
  String get error_backend_acting_not_online =>
      'Fe2at el tamseel msh btetle3eb online. E5tar fe2a tanya';

  @override
  String get error_backend_room_not_finished => 'El game lessa ma5alassh';

  @override
  String get error_backend_question_open => 'Fe so2al maftoo7 lessa';

  @override
  String get error_backend_no_open_question => 'Mafeesh so2al maftoo7 delwa2ty';

  @override
  String get error_backend_cell_closed => 'El 5ana di etle3bet 5alas';

  @override
  String get error_backend_answers_closed => 'El egaba etkashafet 5alas';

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
  String get helper_bench_player_tile => '3ala ganb';

  @override
  String get helper_bench_player_desc =>
      'La3eb men el fare2 el tany yo23od barra w homma beygawbo so2alhom';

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
  String get split_need_all_names =>
      'Ekteb asamy kol el la3eeba, aw a2allel el 3adad';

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

  @override
  String get gate_ribbon => 'Awel game magany';

  @override
  String get gate_title => 'Gamak el awel 3aleh hedeya!';

  @override
  String get gate_body =>
      'Saggel fe de2i2a, w ne7fazlak gamatak w rasidak 3ala ay mobile.';

  @override
  String get gate_sign_up => 'Yalla nsaggel';

  @override
  String get gate_have_account => '3andi 7sab';

  @override
  String get close => 'E2fel';

  @override
  String signup_step(int step, int total) {
    return 'El khatwa $step men $total';
  }

  @override
  String get signup_name_title => 'Esmak eh ya batal?';

  @override
  String get signup_name_body => '3ashan nnadik be esmak fel le3b';

  @override
  String get first_name => 'El esm el awel';

  @override
  String get last_name => 'Esm el 3eila';

  @override
  String get name_invalid =>
      'Ekteb esmak w esm el 3eila, le7ad 50 7arf le kol wa7ed';

  @override
  String get next => 'Elly ba3do';

  @override
  String get signup_contact_title => 'Ezay nwsalak?';

  @override
  String get signup_contact_body => '3ashan nraga3lak 7sabak law nseito';

  @override
  String get email => 'El email';

  @override
  String get phone => 'Raqam el telephone';

  @override
  String get email_invalid => 'Ekteb el email kamel, zay name@email.com';

  @override
  String get email_taken => 'El email da 3aleh 7sab';

  @override
  String get email_taken_sign_in => 'Odkhol bel email da';

  @override
  String get phone_invalid => 'El raqam na2es, et2aked meno';

  @override
  String get country_title => 'Ekhtar el balad';

  @override
  String get country_search => 'Dawar 3ala balad...';

  @override
  String get country_pick => 'Ekhtar code el balad';

  @override
  String get signup_birthday_title => '3id miladak emta? 3ashan ne7tefel ma3ak';

  @override
  String get signup_birthday_body => 'Ektebo be 2idak aw dous 3al calendar';

  @override
  String get birthday => 'Tarikh el milad';

  @override
  String get birthday_invalid =>
      'El tarikh da mesh mazbout, ektebo yom / shahr / sana';

  @override
  String get birthday_picker_title => 'Tarikh miladak';

  @override
  String get birthday_picker_hint => 'Aw ekteb el tarikh be 2idak fel khana';

  @override
  String get birthday_open_picker => 'Efta7 el calendar';

  @override
  String get months =>
      'Yanayer,Febrayer,Mares,Abril,Mayo,Yonyo,Yolyo,Aghostos,September,October,November,December';

  @override
  String get signup_password_title => 'Akher khatwa! Ekhtar kelmet ser';

  @override
  String get password_rule => '8 7roof 3al a2al, w fiha 7roof w arqam';

  @override
  String get password => 'Kelmet el ser';

  @override
  String get password_confirm => 'Ta2kid kelmet el ser';

  @override
  String get password_confirm_hint => 'Akked kelmet el ser';

  @override
  String get password_mismatch => 'Kelmetein el ser mesh zay ba3d';

  @override
  String get password_show => 'Ezhar kelmet el ser';

  @override
  String get password_hide => 'Ekhfi kelmet el ser';

  @override
  String get terms_agree => 'Mowafe2 3ala';

  @override
  String get signup_submit => 'Efta7 gamy el magany';

  @override
  String welcome_title(String name) {
    return 'Ahlan ya $name!';
  }

  @override
  String get welcome_body =>
      'Gamak el magany etfata7. Gamma3 el fari2ein w yalla nel3ab!';

  @override
  String get welcome_action => 'Yalla 3al mal3ab';

  @override
  String get signin_title => 'Rge3t ya batal!';

  @override
  String get signin_body => 'Odkhol w kammel gamatak men makan ma we2eft';

  @override
  String get signin_wrong_title => 'Garrab tany ya batal!';

  @override
  String get signin_wrong_body => 'Et2aked men el email w kelmet el ser';

  @override
  String get signin_wrong =>
      'Egaba ghalat! El email aw kelmet el ser mesh mazboutin';

  @override
  String get forgot_password => 'Nseit kelmet el ser?';

  @override
  String get signin_action => 'Odkhol el mal3ab';

  @override
  String get no_account => 'Ma3andaksh 7sab?';

  @override
  String get sign_up => 'Saggel';

  @override
  String get reset_email_title => 'Nseit kelmet el ser? Wala yhemmak';

  @override
  String get reset_email_body => 'Hanba3tlak code 3ala emailak';

  @override
  String get reset_email_hint =>
      'Ekteb emailak, w hanba3tlak code men 6 arqam teghayar beh kelmet el ser.';

  @override
  String get reset_send => 'Eb3at el code';

  @override
  String get code_title => 'Shouf emailak!';

  @override
  String get code_body => 'Law el email mtsaggel, hywsalak code men 6 arqam';

  @override
  String code_hint(String email) {
    return 'Ekteb el code elly wsalak 3ala $email';
  }

  @override
  String code_digit(int index) {
    return 'Raqam $index men el code';
  }

  @override
  String get code_wrong => 'El code da ghalat, salla7o w garrab tany';

  @override
  String get code_expired_title => 'El code khelés wa2to';

  @override
  String get code_expired_body => 'El code byfdal shaghal sa3a bas';

  @override
  String get code_expired => 'El code da entaha, otlob code gedid';

  @override
  String get code_not_arrived => 'El code mesh wasel?';

  @override
  String get code_resend => 'Eb3at code gedid';

  @override
  String code_resend_in(String time) {
    return 'Eb3at code gedid ba3d $time';
  }

  @override
  String code_sent(String email) {
    return 'Ba3atna code gedid 3ala $email';
  }

  @override
  String get new_password_title => 'Kelmet ser gedida, w erga3 lel le3b';

  @override
  String get new_password => 'Kelmet el ser el gedida';

  @override
  String get new_password_save => 'E7faz w odkhol el mal3ab';

  @override
  String cg_pick_title(int count) {
    return 'Ekhtar $count fe2at';
  }

  @override
  String cg_step(int step, int total) {
    return '$step men $total';
  }

  @override
  String get cg_search => 'Dawar 3ala fe2a...';

  @override
  String cg_section_count(int count) {
    return '$count fe2at';
  }

  @override
  String cg_left(int count) {
    return 'Ba2y $count';
  }

  @override
  String get cg_try => 'Garrab';

  @override
  String get cg_slot_empty => 'Makan fady';

  @override
  String cg_remove(String name) {
    return 'Shil $name';
  }

  @override
  String get cg_collapse => 'E2fel el 2esm';

  @override
  String get cg_expand => 'Efta7 el 2esm';

  @override
  String get trial_chip => 'So2al tagribi';

  @override
  String get trial_note =>
      'El so2al da 3ashan tshouf el fe2a bas, w mesh byet7seb men el game';

  @override
  String get trial_reveal => 'Ezhar el egaba';

  @override
  String get trial_answer => 'El egaba:';

  @override
  String get trial_pick => 'Ekhtar el fe2a di';

  @override
  String get trial_unpick => 'Shil el fe2a di';

  @override
  String get cg_teams_title => 'El fera2 wel mosa3dat';

  @override
  String get cg_game_name => 'Esm el game';

  @override
  String cg_game_default(String day) {
    return 'Game $day';
  }

  @override
  String get weekdays =>
      'El etnein,El talat,El arba3,El khamis,El gom3a,El sabt,El 7ad';

  @override
  String cg_helpers_count(int count, int total) {
    return 'Ekhtar $count men $total';
  }

  @override
  String get cg_start => 'Ebda2 el le3b';

  @override
  String get split_body => 'Ekteb asami el la3ebin w n2assemhom 3ashwa2y';

  @override
  String get split_names => 'Asami el la3ebin';

  @override
  String split_player(int number) {
    return 'La3eb $number';
  }

  @override
  String get split_action => '2assem el fera2';

  @override
  String get split_agree => 'Ettafa2na';

  @override
  String get split_again => '2assem tany';

  @override
  String get decrease => '2allel';

  @override
  String get increase => 'Zawwed';

  @override
  String get no_balance_title => 'Rasidak khelés';

  @override
  String get no_balance_body =>
      'Eshhan rasidak men el ba2at w erga3 kammel el game';

  @override
  String get game_end => 'Anhy el game';

  @override
  String get game_end_title => 'Tenhy el game?';

  @override
  String get game_end_body => 'Hane7seb el natiga delwa2ty w ne3len el fayez.';

  @override
  String get game_exit => 'Okhrog';

  @override
  String get game_exit_title => 'Tokhrog men el game?';

  @override
  String get game_exit_body =>
      'El game hayet7efez zay ma howa, w te2dar tekammelo men el ra2eseya f ay wa2t.';

  @override
  String get game_keep_playing => 'Kammel le3b';

  @override
  String get game_vs => 'VS';

  @override
  String game_score_minus(String team) {
    return 'Na2a2s no2at $team';
  }

  @override
  String game_score_plus(String team) {
    return 'Zawwed no2at $team';
  }

  @override
  String game_score(String team, int score) {
    return '$team: $score';
  }

  @override
  String game_helper_used(String name) {
    return '$name, etstakhdemet';
  }

  @override
  String get game_ambush_arm => 'Fa33al el kameen';

  @override
  String game_cell(String category, int points) {
    return '$category $points';
  }

  @override
  String game_helpers_of(String team) {
    return 'Mosa3dat $team';
  }

  @override
  String get game_answer => 'El egaba';

  @override
  String game_bench_named(String name, String team) {
    return '$name men $team barra el so2al da';
  }

  @override
  String game_bench_any(String team) {
    return 'La3eb men $team yo23od 3ala ganb fel so2al da';
  }

  @override
  String game_bounce_banner(String team) {
    return '«Roddaha 3aleihom»: $team biygaweb';
  }

  @override
  String game_ambush_banner(String team, String other, int points) {
    return 'El kameen: law $team gaweb sa7, $other yekhsar $points';
  }

  @override
  String game_two_answers_banner(String team) {
    return 'Egabteen: $team ye2dar ygaweb marrteen';
  }

  @override
  String get acting_chip => 'Tamseel';

  @override
  String get acting_title => 'Ta3ala ya momassel!';

  @override
  String get acting_body =>
      'Emsa7 el code b mobilak, wel kelma hatezharlak lewa7dak';

  @override
  String get acting_ready => 'El momassel shaf el kelma';

  @override
  String get acting_go_title => 'El momassel shaf el kelma. Yalla!';

  @override
  String get acting_go_body => 'Men gheir kalam wala ketaba... esharat w bas';

  @override
  String get media_play => 'Shaghal';

  @override
  String get media_pause => 'Wa22af';

  @override
  String get media_fullscreen => 'Mel2 el shasha';

  @override
  String get media_failed => 'El media mesh radya teshtaghal';

  @override
  String get who_gets_points => 'Meen yakhod el no2at?';

  @override
  String get nobody_answered => 'Ma7adesh gaweb sa7';

  @override
  String get back_to_board => 'Rogoo3 lel lo7a';

  @override
  String get back_to_question => 'Erga3 lel so2al';

  @override
  String bounce_question(String team) {
    return '$team gaweb sa7?';
  }

  @override
  String bounce_yes(int points, String team) {
    return 'Aywa, +$points le $team';
  }

  @override
  String bounce_no(int points, String team) {
    return 'La2, −$points men $team';
  }

  @override
  String get call_friend_ready =>
      'Ettesalo, w lama sa7bokom yerod doso «Ebda2»';

  @override
  String get call_friend_running =>
      '3addad el so2al wa2ef le7ad ma el mokalma tekhlas';

  @override
  String get helper_use => 'Estakhdemha';

  @override
  String call_friend_waiting(String name) {
    return 'Mestanneyeen «Ebda2» men $name';
  }

  @override
  String get call_friend_start => 'Ebda2';

  @override
  String get call_friend_end => 'Enha2';

  @override
  String bench_pick_title(String team) {
    return 'Meen men $team yo23od 3ala ganb?';
  }

  @override
  String get bench_pick_body => 'El la3eb da mesh hayshar2 fel so2al da bas';

  @override
  String get result_winner => 'El fayez';

  @override
  String get result_draw_label => 'El natiga';

  @override
  String get result_draw_title => 'Ta3adol!';

  @override
  String result_win_body(int score, int diff) {
    return 'Kesbo b $score no2ta, wel far2 $diff no2ta';
  }

  @override
  String result_draw_body(int score) {
    return 'El fari2een gabo $score no2ta';
  }

  @override
  String get result_both => 'El fari2een';

  @override
  String get points_unit => 'No2ta';

  @override
  String get play_again => 'Ele3b tany';

  @override
  String get home => 'El ra2eseya';

  @override
  String get balance_title => 'Raseedy';

  @override
  String get balance_yours => 'Raseedak';

  @override
  String get balance_history => 'Segel el moshtarayat';

  @override
  String get balance_history_empty => 'Lessa mashtareetsh gemat';

  @override
  String get purchase_done => 'Tam';

  @override
  String get purchase_refunded => 'Etraga3';

  @override
  String get balance_free_available => 'El game el magany: mota7';

  @override
  String get balance_free_used => 'El game el magany: etle3eb';

  @override
  String balance_owed(String games) {
    return '3aleek $games. Hayetkhesem men el shera el gay';
  }

  @override
  String get buy_games => 'Eshtery gemat';

  @override
  String get packages_subtitle => 'Ekhtar el ba2a elly tenasbak';

  @override
  String get packages_best => 'Awfar';

  @override
  String get packages_empty => 'Mafeesh ba2at delwa2ty';

  @override
  String get packages_demo_note =>
      'Wad3 tagreeby: mafeesh flous betetdefe3, wel games betetdaf 3ala raseedak';

  @override
  String get packages_note =>
      'El daf3 3an taree2 App Store aw Google Play, wel gemat betetdaf le raseedak 3ala tool';

  @override
  String price_egp(String amount) {
    return '$amount geneh';
  }

  @override
  String price_per_game(String price) {
    return '$price lel game';
  }

  @override
  String get out_of_games_title => 'Raseedak 5eles!';

  @override
  String get out_of_games_subtitle => 'Ekhtar ba2a w kammel 3al game da';

  @override
  String get pay_success_title => 'El daf3 tam benag7!';

  @override
  String pay_success_body(String added, String total) {
    return '$added etdafo le raseedak. Raseedak delwa2ty $total.';
  }

  @override
  String pay_success_in_game_body(String added) {
    return '$added etdafo le raseedak. Wel game da hayetkhesem menhom.';
  }

  @override
  String get pay_failed_title => 'Oops! El daf3 matammsh';

  @override
  String get pay_failed_body =>
      'Mafeesh gemat etdafet le raseedak. Garrab tany, aw rage3 taree2et el daf3 fel matgar.';

  @override
  String get pay_try_again => '7awel tany';

  @override
  String get pay_pending_title => 'Bene2akked el daf3 ma3 el matgar';

  @override
  String get pay_pending_body =>
      'El daf3 wesel w bene2akked meno. Law el net fesel, el gemat hatetdaf lewa7daha awel ma yerga3, w felosak mesh hatdee3.';

  @override
  String get game_status_active => 'Shaghala';

  @override
  String get game_status_finished => 'Kheleset';

  @override
  String get my_games_continue => 'Kammel';

  @override
  String my_games_question(int number, int total) {
    return 'So2al $number men $total';
  }

  @override
  String my_games_winner(String name) {
    return 'El fayez: $name';
  }

  @override
  String get my_games_draw => 'Ta3adol';

  @override
  String get my_games_empty_title => 'Lessa matl3abtesh ay game';

  @override
  String get my_games_empty_body =>
      'Awel game tel3abo hayet7efez hena, w te2dar tekammelo fe ay wa2t.';

  @override
  String get my_games_offline => 'Mafeesh net: dy el gemat elly 3al mobile bas';

  @override
  String get full_name => 'El esm kamel';

  @override
  String get full_name_hint => 'Esmak w esm el 3eila';

  @override
  String get birthday_pick_hint => 'Dous w e5tar el yom wel shahr wel sana';

  @override
  String get choice_mode_title => 'Hatel3abo ezay?';

  @override
  String get choice_mode_subtitle => 'E5tar taree2et el le3b';

  @override
  String get choice_offline => 'Offline';

  @override
  String get choice_offline_body => 'Kolloko 2oddam mobile wa7ed aw TV';

  @override
  String get choice_online => 'Online';

  @override
  String get choice_online_body => 'Kol wa7ed be mobilo, w ento f mokalma';

  @override
  String get choice_room_subtitle =>
      'Te3mel oda gedida wala tod5ol odet sa7bak?';

  @override
  String get choice_create_room => 'E3mel oda';

  @override
  String get choice_create_room_body => 'W eb3at el code le s7abak';

  @override
  String get choice_join_room => 'Od5ol be code';

  @override
  String get choice_join_room_body => 'Ma3ak code men sa7eb el oda';

  @override
  String get category_offline_only => 'Offline bas';

  @override
  String get room_join_title => 'Od5ol el oda!';

  @override
  String get room_join_body => 'El code 3and sa7eb el oda';

  @override
  String get room_join_hint => 'Ekteb code el oda (6 ar2am)';

  @override
  String get room_join_action => 'Od5ol';

  @override
  String get room_ready_title => 'El oda gahza!';

  @override
  String get room_ready_body =>
      'Eb3at el code le s7abak 3ala WhatsApp 3ashan yod5olo';

  @override
  String get room_copy_code => 'Ensa5 el code';

  @override
  String get room_code_copied => 'El code etnasa5';

  @override
  String get room_code => 'El code';

  @override
  String get room_code_title => 'Code el oda';

  @override
  String room_code_label(String code) {
    return 'Code el oda $code';
  }

  @override
  String get room_send_code => 'Eb3at el code';

  @override
  String room_invite(String code) {
    return 'Od5ol el game ma3ana 3ala Hatl3ab. Code el oda: $code';
  }

  @override
  String get room_invite_copied =>
      'Etnasa5et resala bel code, elza2ha le s7abak';

  @override
  String get room_lobby_title => 'Ghorfet el entezar';

  @override
  String room_waiting_for(String name) {
    return 'Mestaneyeen $name yebda2';
  }

  @override
  String get room_shuffle => '2assemli';

  @override
  String get room_no_team_yet => 'Lessa ma5tarsh faree2';

  @override
  String get room_pick_seat => 'E5tar faree2ak: dous 3ala ay korsy fady';

  @override
  String room_you(String name) {
    return '$name (enta)';
  }

  @override
  String room_switch_hint(String team, String other) {
    return 'Enta f $team. 3ayez tghayar? Dous 3ala korsy fady f $other';
  }

  @override
  String get room_need_players =>
      'Lazem la3eb wa7ed 3ala el a2al f kol faree2 3ashan tebda2';

  @override
  String room_need_helpers(int count) {
    return 'Kol faree2 lazem ye5tar $count mosa3dat';
  }

  @override
  String get room_move_hint =>
      '3ayez ten2el 7ad? Dous 3aleih yero7 lel faree2 el tany';

  @override
  String get room_full_hint =>
      'El fera2 kamla. 3ayez tebaddel etneen? Dous 3ala la3eb men kol faree2';

  @override
  String room_swap_with(String name) {
    return 'E5tar 7ad men el faree2 el tany yebaddel ma3 $name';
  }

  @override
  String room_moved(String name, String team) {
    return '$name ra7 3and $team';
  }

  @override
  String get room_undo_move => 'Ragga3o';

  @override
  String room_swapped(String first, String second) {
    return '$first w $second etbaddelo';
  }

  @override
  String get room_undo_swap => 'Ragga3hom';

  @override
  String get room_seat_empty => 'Fady';

  @override
  String room_seat_connected(String name) {
    return '$name, metasel';
  }

  @override
  String room_seat_offline(String name) {
    return '$name, msh metasel';
  }

  @override
  String get room_close_title => 'Te2fel el oda?';

  @override
  String get room_close_body =>
      'El la3eeba hayo5rogo men el oda, w msh hayet5esem mennak game, le2an el game lessa mabada2sh.';

  @override
  String get room_close => 'E2felha';

  @override
  String get room_closed_title => 'El oda et2afalet';

  @override
  String room_closed_body(String name) {
    return '$name (sa7eb el oda) 2afal el oda 2abl ma el game yebda2.';
  }

  @override
  String get room_gone_title => 'Enta barra el oda';

  @override
  String get room_gone_body =>
      'Mab2etsh f el oda di. Law ma3ak el code te2dar tod5ol tany.';

  @override
  String get room_leave_title => 'To5rog men el oda?';

  @override
  String get room_leave_body => 'Te2dar terga3 be nafs el code f ay wa2t.';

  @override
  String get room_start_title => 'Yalla beena!';

  @override
  String get room_start_body =>
      'Et2akkedo enoko kolloko f mokalma barra el tatbee2 (WhatsApp aw Google Meet), 3ashan tegawbo bel kalam.';

  @override
  String get room_start_action => 'Tamam, e7na f mokalma';

  @override
  String room_owner_reveals(String name) {
    return '$name hayekshef el egaba';
  }

  @override
  String room_benched_title(String name) {
    return '$name, o23od 3ala ganb el so2al da';
  }

  @override
  String room_benched_body(String team) {
    return '$team esta5dem «O23od 3ala ganb». El so2al hayerga3 yezhar 3andak lamma ye5las.';
  }

  @override
  String get room_bench_title => 'Meen yo23od 3ala ganb?';

  @override
  String room_bench_body(String team) {
    return 'E5tar la3eb men $team. El so2al hayet5efy men mobilo le7ad ma ye5las.';
  }

  @override
  String room_player_away(String name) {
    return 'El net fasal 3and $name, wel game mekammel';
  }

  @override
  String get room_back_in_game => 'Rege3t lel game';

  @override
  String get room_exit_title => '3ayez to5rog?';

  @override
  String get room_exit_body =>
      'Law 5aragt, el game haye2af 3and el kol le7ad ma terga3. W law kammeltaha offline, el oda hatet2efel wel game yekammel 3ala mobilak bas.';

  @override
  String get room_exit_player_body =>
      'Hatseeb el oda, wel game haykammel ma3 el ba2yeen men gheirak.';

  @override
  String get room_offline_action => 'Kammelha offline';

  @override
  String get room_offline_title => 'Tekammelha offline?';

  @override
  String get room_offline_body =>
      'El game haykammel 3ala mobilak bas, wel la3eeba hayo5rogo men el oda. W msh hayenfa3 teragga3ha online tany.';

  @override
  String get room_moved_offline_title => 'El game kammel offline';

  @override
  String room_moved_offline_body(String name) {
    return '$name kammel el game 3ala mobilo, fal oda et2afalet.';
  }

  @override
  String get room_paused_title => 'El game wa2ef';

  @override
  String room_paused_body(String name) {
    return 'El net fasal 3and $name (sa7eb el oda). Awel ma el net yerga3, el game haykammel men nafs el makan.';
  }

  @override
  String room_paused_left_body(String name) {
    return 'Sa7eb el oda ($name) 5arag men el oda. El game wa2ef le7ad ma yerga3, w haykammel men nafs el makan.';
  }

  @override
  String room_paused_back_body(String name) {
    return '$name rege3 el oda. El game haykammel awel ma ydos «Kammel el game».';
  }

  @override
  String get room_connection_lost => 'El net fasal 3andak… ben7awel nerga3ak';

  @override
  String get room_connection_slow =>
      'El net da3eef 3andak… bengeeb a5er ta7dees';

  @override
  String room_bench_one_player(String team) {
    return 'Mayenfa3sh: $team feeh la3eb wa7ed bas';
  }

  @override
  String room_bench_needs_two(String team) {
    return '«O23od 3ala ganb» me7taga la3eebeen etneen f $team. Ghayyarha aw estanna la3eb kaman';
  }

  @override
  String get room_paused_leave => 'O5rog men el game';

  @override
  String get room_back_title => 'Rege3t!';

  @override
  String room_back_summary(int number, int total, String team) {
    return 'El game wa2ef 3and so2al $number men $total · El dor 3ala $team';
  }

  @override
  String get room_back_resume => 'Kammel el game';

  @override
  String room_team_offline(String team) {
    return 'Ma7addesh metasel f $team. Eb3atlohom el code aw kammelha offline';
  }

  @override
  String get room_helpers_left => 'El mosa3dat el fadla';

  @override
  String room_connected(int count, int total) {
    return '$count/$total metasleen';
  }

  @override
  String room_closed_players(String names) {
    return '2afel: $names';
  }

  @override
  String get room_late_title => 'Od5ol el game';

  @override
  String get room_late_running => 'El game sha8al';

  @override
  String room_late_hint(int number, int total) {
    return 'El game sha8al (so2al $number men $total). Dous 3ala korsy fady w od5ol 3ala tool';
  }

  @override
  String get game_status_online_paused => 'Online · wa2ef';

  @override
  String my_games_room(String code) {
    return 'Oda $code';
  }

  @override
  String get my_games_continue_online => 'Kammel online';
}
