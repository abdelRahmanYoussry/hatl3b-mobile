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
  String get timer_section_title => 'Question timer';

  @override
  String timer_seconds_label(int seconds) {
    return '${seconds}s';
  }

  @override
  String get timer_no_limit => 'No limit';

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
