// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'loc.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class LocEn extends Loc {
  LocEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'Hatl3ab';

  @override
  String get splash_loading => 'بنجهّز الملعب…';

  @override
  String get home_tagline => 'Party trivia with your friends';

  @override
  String get language => 'العربية';

  @override
  String get start_playing => 'Start playing';

  @override
  String get new_game => 'New game';

  @override
  String get my_games => 'My games';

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
  String get account => 'Account';

  @override
  String get sign_in => 'Sign in';

  @override
  String get log_out => 'Log out';

  @override
  String get guest_label => 'Guest';

  @override
  String get coming_soon => 'Coming soon';

  @override
  String get categories => 'Categories';

  @override
  String get no_categories => 'No categories yet';

  @override
  String get retry => 'Retry';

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
  String get cancel => 'Cancel';

  @override
  String get ok => 'تمام';

  @override
  String get confirm => 'Confirm';

  @override
  String get error_network => 'Check your internet connection and try again';

  @override
  String get error_server => 'Something went wrong on our side, try again';

  @override
  String get error_unauthorized => 'Your session expired, please sign in again';

  @override
  String get error_unknown => 'Unexpected error, try again';

  @override
  String get error_backend_insufficient_balance =>
      'Your games balance is empty. Buy a package to play';

  @override
  String get error_backend_category_exhausted =>
      'You\'ve played every question in one of these categories. Pick another one';

  @override
  String get error_backend_not_enough_questions =>
      'There aren\'t enough questions in one of these categories right now. Pick another one';

  @override
  String get error_backend_invalid_categories => 'Pick 6 different categories';

  @override
  String get error_backend_invalid_game_name => 'Enter a name for the game';

  @override
  String get error_backend_invalid_team_name => 'Enter a name for each team';

  @override
  String get error_backend_invalid_helpers =>
      'Each team picks 3 different helpers';

  @override
  String get error_backend_invalid_helper_usage =>
      'This helper can\'t be used now';

  @override
  String get error_backend_invalid_replay => 'This game can\'t be played again';

  @override
  String get error_backend_game_not_found => 'This game no longer exists';

  @override
  String get error_backend_game_finished => 'This game is already over';

  @override
  String get error_backend_preview_not_found =>
      'No try-it question for this category yet';

  @override
  String get error_backend_forbidden => 'You don\'t have access to this';

  @override
  String get error_backend_terms_not_accepted => 'Accept the terms to continue';

  @override
  String get error_backend_invalid_birth_date => 'Enter a valid birth date';

  @override
  String get error_backend_phone_taken =>
      'This phone number is already registered';

  @override
  String get error_backend_invalid_phone => 'Enter a valid phone number';

  @override
  String get error_backend_invalid_name =>
      'Enter your first and last name (up to 50 letters each)';

  @override
  String get error_backend_purchase_pending =>
      'Your payment is still pending. Your games will be added once it goes through';

  @override
  String get error_backend_purchase_canceled =>
      'The payment was canceled, no games were added';

  @override
  String get error_backend_purchase_refunded => 'This purchase was refunded';

  @override
  String get error_backend_purchase_not_found =>
      'We couldn\'t confirm this purchase with the store yet. Try again in a minute';

  @override
  String get error_backend_purchase_wrong_user =>
      'This purchase belongs to another account';

  @override
  String get error_backend_wrong_app => 'This purchase is not for this app';

  @override
  String get error_backend_unknown_product =>
      'This package is not available right now';

  @override
  String get error_backend_store_unavailable =>
      'We couldn\'t reach the store. Your payment is safe, try again shortly';

  @override
  String get error_backend_store_not_available =>
      'The store isn\'t available on this device';

  @override
  String get error_backend_invalid_credentials => 'Wrong email or password';

  @override
  String get error_backend_email_taken =>
      'This email is already registered. Sign in instead';

  @override
  String get error_backend_weak_password =>
      'Password must be at least 8 characters with letters and numbers';

  @override
  String get error_backend_invalid_email => 'Enter a valid email';

  @override
  String get error_backend_rate_limited =>
      'Too many tries. Wait a minute and try again';

  @override
  String get error_backend_invalid_reset_code =>
      'The code is wrong or expired. Request a new one';

  @override
  String get error_backend_same_password =>
      'Choose a password different from your old one';

  @override
  String get error_backend_sign_up_failed =>
      'We couldn\'t create your account. Check your details and try again';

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
  String get create_game_title => 'Create game';

  @override
  String get pick_categories_title => 'Pick categories';

  @override
  String pick_categories_subtitle(int perTeam, int total) {
    return '$perTeam for your team, $perTeam for the other team ($total total)';
  }

  @override
  String get search_categories_hint => 'Search categories...';

  @override
  String get random_fill => 'Random';

  @override
  String selected_count(int selected, int total) {
    return 'Selected $selected/$total';
  }

  @override
  String games_left_badge(int count) {
    return '$count left';
  }

  @override
  String get no_games_left => '0 left';

  @override
  String get no_matching_categories => 'No matching categories';

  @override
  String get category_info_title => 'About category';

  @override
  String get game_and_teams_title => 'Game & teams';

  @override
  String get game_name_label => 'Game name';

  @override
  String get game_name_hint => 'e.g. Friday Night';

  @override
  String get team_a_label => 'Team 1';

  @override
  String get team_b_label => 'Team 2';

  @override
  String get required_field => 'Required';

  @override
  String get helpers_section_title => 'Helpers';

  @override
  String helpers_pick_hint(int count, int total) {
    return 'Pick $count of $total per team';
  }

  @override
  String get helper_call_friend_name => 'Call a friend';

  @override
  String helper_call_friend_desc(int seconds) {
    return '${seconds}s countdown to call a friend';
  }

  @override
  String get helper_ambush_name => 'Ambush';

  @override
  String get helper_ambush_desc =>
      'Arm it on the board before choosing: if your team gets the points, the other team loses the same points';

  @override
  String get helper_two_answers_name => 'Two answers';

  @override
  String get helper_two_answers_desc => 'Team gets two answer attempts';

  @override
  String get helper_bench_player_name => 'Bench a player';

  @override
  String get helper_bench_player_tile => 'على جنب';

  @override
  String get helper_bench_player_desc =>
      'Sit out one opposing player this question';

  @override
  String get helper_bounce_back_name => 'Bounce back';

  @override
  String get helper_bounce_back_desc =>
      'Send question to the other team (win or lose points)';

  @override
  String get split_teams_title => 'Split the teams for me';

  @override
  String get split_teams_subtitle =>
      'Optional — randomly assign players to both teams';

  @override
  String get players_count_label => 'Players count';

  @override
  String player_n_hint(int number) {
    return 'Player $number name';
  }

  @override
  String get split_now_button => 'Split';

  @override
  String get split_result_title => 'Team assignments';

  @override
  String get split_need_more_players => 'Enter at least 2 names to split';

  @override
  String get split_need_all_names => 'اكتب أسامي كل اللاعبين، أو قلّل العدد';

  @override
  String get start_game_button => 'Start game';

  @override
  String get login_sheet_title => 'Sign in to start';

  @override
  String get login_sheet_subtitle =>
      'Quick offline sign-in to keep your games saved locally';

  @override
  String get login_google => 'Continue with Google';

  @override
  String get login_apple => 'Continue with Apple';

  @override
  String get login_continue_guest => 'Continue';

  @override
  String get board_placeholder_title => 'Game board';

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
