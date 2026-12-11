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
}
