import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'loc_ar.dart';
import 'loc_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of Loc
/// returned by `Loc.of(context)`.
///
/// Applications need to include `Loc.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/loc.dart';
///
/// return MaterialApp(
///   localizationsDelegates: Loc.localizationsDelegates,
///   supportedLocales: Loc.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the Loc.supportedLocales
/// property.
abstract class Loc {
  Loc(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static Loc of(BuildContext context) {
    return Localizations.of<Loc>(context, Loc)!;
  }

  static const LocalizationsDelegate<Loc> delegate = _LocDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'Hatl3ab'**
  String get app_name;

  /// No description provided for @home_tagline.
  ///
  /// In en, this message translates to:
  /// **'Party trivia with your friends'**
  String get home_tagline;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get language;

  /// No description provided for @start_playing.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get start_playing;

  /// No description provided for @new_game.
  ///
  /// In en, this message translates to:
  /// **'New game'**
  String get new_game;

  /// No description provided for @my_games.
  ///
  /// In en, this message translates to:
  /// **'My games'**
  String get my_games;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @sign_in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get sign_in;

  /// No description provided for @log_out.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get log_out;

  /// No description provided for @guest_label.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guest_label;

  /// No description provided for @coming_soon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get coming_soon;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @no_categories.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get no_categories;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @error_network.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again'**
  String get error_network;

  /// No description provided for @error_server.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side, try again'**
  String get error_server;

  /// No description provided for @error_unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session expired, please sign in again'**
  String get error_unauthorized;

  /// No description provided for @error_unknown.
  ///
  /// In en, this message translates to:
  /// **'Unexpected error, try again'**
  String get error_unknown;

  /// No description provided for @error_backend_insufficient_balance.
  ///
  /// In en, this message translates to:
  /// **'Your games balance is empty. Buy a package to play'**
  String get error_backend_insufficient_balance;

  /// No description provided for @error_backend_category_exhausted.
  ///
  /// In en, this message translates to:
  /// **'You\'ve played every question in one of these categories. Pick another one'**
  String get error_backend_category_exhausted;

  /// No description provided for @error_backend_not_enough_questions.
  ///
  /// In en, this message translates to:
  /// **'There aren\'t enough questions in one of these categories right now. Pick another one'**
  String get error_backend_not_enough_questions;

  /// No description provided for @error_backend_invalid_categories.
  ///
  /// In en, this message translates to:
  /// **'Pick 6 different categories'**
  String get error_backend_invalid_categories;

  /// No description provided for @error_backend_invalid_game_name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for the game'**
  String get error_backend_invalid_game_name;

  /// No description provided for @error_backend_invalid_team_name.
  ///
  /// In en, this message translates to:
  /// **'Enter a name for each team'**
  String get error_backend_invalid_team_name;

  /// No description provided for @error_backend_invalid_helpers.
  ///
  /// In en, this message translates to:
  /// **'Each team picks 3 different helpers'**
  String get error_backend_invalid_helpers;

  /// No description provided for @error_backend_invalid_helper_usage.
  ///
  /// In en, this message translates to:
  /// **'This helper can\'t be used now'**
  String get error_backend_invalid_helper_usage;

  /// No description provided for @error_backend_invalid_replay.
  ///
  /// In en, this message translates to:
  /// **'This game can\'t be played again'**
  String get error_backend_invalid_replay;

  /// No description provided for @error_backend_game_not_found.
  ///
  /// In en, this message translates to:
  /// **'This game no longer exists'**
  String get error_backend_game_not_found;

  /// No description provided for @error_backend_game_finished.
  ///
  /// In en, this message translates to:
  /// **'This game is already over'**
  String get error_backend_game_finished;

  /// No description provided for @error_backend_preview_not_found.
  ///
  /// In en, this message translates to:
  /// **'No try-it question for this category yet'**
  String get error_backend_preview_not_found;

  /// No description provided for @error_backend_forbidden.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have access to this'**
  String get error_backend_forbidden;

  /// No description provided for @error_backend_terms_not_accepted.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms to continue'**
  String get error_backend_terms_not_accepted;

  /// No description provided for @error_backend_invalid_birth_date.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid birth date'**
  String get error_backend_invalid_birth_date;

  /// No description provided for @error_backend_phone_taken.
  ///
  /// In en, this message translates to:
  /// **'This phone number is already registered'**
  String get error_backend_phone_taken;

  /// No description provided for @error_backend_invalid_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get error_backend_invalid_phone;

  /// No description provided for @error_backend_invalid_name.
  ///
  /// In en, this message translates to:
  /// **'Enter your first and last name (up to 50 letters each)'**
  String get error_backend_invalid_name;

  /// No description provided for @error_backend_purchase_pending.
  ///
  /// In en, this message translates to:
  /// **'Your payment is still pending. Your games will be added once it goes through'**
  String get error_backend_purchase_pending;

  /// No description provided for @error_backend_purchase_canceled.
  ///
  /// In en, this message translates to:
  /// **'The payment was canceled, no games were added'**
  String get error_backend_purchase_canceled;

  /// No description provided for @error_backend_purchase_refunded.
  ///
  /// In en, this message translates to:
  /// **'This purchase was refunded'**
  String get error_backend_purchase_refunded;

  /// No description provided for @error_backend_purchase_not_found.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm this purchase with the store yet. Try again in a minute'**
  String get error_backend_purchase_not_found;

  /// No description provided for @error_backend_purchase_wrong_user.
  ///
  /// In en, this message translates to:
  /// **'This purchase belongs to another account'**
  String get error_backend_purchase_wrong_user;

  /// No description provided for @error_backend_wrong_app.
  ///
  /// In en, this message translates to:
  /// **'This purchase is not for this app'**
  String get error_backend_wrong_app;

  /// No description provided for @error_backend_unknown_product.
  ///
  /// In en, this message translates to:
  /// **'This package is not available right now'**
  String get error_backend_unknown_product;

  /// No description provided for @error_backend_store_unavailable.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach the store. Your payment is safe, try again shortly'**
  String get error_backend_store_unavailable;

  /// No description provided for @error_backend_store_not_available.
  ///
  /// In en, this message translates to:
  /// **'The store isn\'t available on this device'**
  String get error_backend_store_not_available;

  /// No description provided for @error_backend_invalid_credentials.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password'**
  String get error_backend_invalid_credentials;

  /// No description provided for @error_backend_email_taken.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Sign in instead'**
  String get error_backend_email_taken;

  /// No description provided for @error_backend_weak_password.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters with letters and numbers'**
  String get error_backend_weak_password;

  /// No description provided for @error_backend_invalid_email.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get error_backend_invalid_email;

  /// No description provided for @error_backend_rate_limited.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute and try again'**
  String get error_backend_rate_limited;

  /// No description provided for @error_backend_invalid_reset_code.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or expired. Request a new one'**
  String get error_backend_invalid_reset_code;

  /// No description provided for @error_backend_same_password.
  ///
  /// In en, this message translates to:
  /// **'Choose a password different from your old one'**
  String get error_backend_same_password;

  /// No description provided for @error_backend_sign_up_failed.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t create your account. Check your details and try again'**
  String get error_backend_sign_up_failed;

  /// No description provided for @create_game_title.
  ///
  /// In en, this message translates to:
  /// **'Create game'**
  String get create_game_title;

  /// No description provided for @pick_categories_title.
  ///
  /// In en, this message translates to:
  /// **'Pick categories'**
  String get pick_categories_title;

  /// No description provided for @pick_categories_subtitle.
  ///
  /// In en, this message translates to:
  /// **'{perTeam} for your team, {perTeam} for the other team ({total} total)'**
  String pick_categories_subtitle(int perTeam, int total);

  /// No description provided for @search_categories_hint.
  ///
  /// In en, this message translates to:
  /// **'Search categories...'**
  String get search_categories_hint;

  /// No description provided for @random_fill.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get random_fill;

  /// No description provided for @selected_count.
  ///
  /// In en, this message translates to:
  /// **'Selected {selected}/{total}'**
  String selected_count(int selected, int total);

  /// No description provided for @games_left_badge.
  ///
  /// In en, this message translates to:
  /// **'{count} left'**
  String games_left_badge(int count);

  /// No description provided for @no_games_left.
  ///
  /// In en, this message translates to:
  /// **'0 left'**
  String get no_games_left;

  /// No description provided for @no_matching_categories.
  ///
  /// In en, this message translates to:
  /// **'No matching categories'**
  String get no_matching_categories;

  /// No description provided for @category_info_title.
  ///
  /// In en, this message translates to:
  /// **'About category'**
  String get category_info_title;

  /// No description provided for @game_and_teams_title.
  ///
  /// In en, this message translates to:
  /// **'Game & teams'**
  String get game_and_teams_title;

  /// No description provided for @game_name_label.
  ///
  /// In en, this message translates to:
  /// **'Game name'**
  String get game_name_label;

  /// No description provided for @game_name_hint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Friday Night'**
  String get game_name_hint;

  /// No description provided for @team_a_label.
  ///
  /// In en, this message translates to:
  /// **'Team 1'**
  String get team_a_label;

  /// No description provided for @team_b_label.
  ///
  /// In en, this message translates to:
  /// **'Team 2'**
  String get team_b_label;

  /// No description provided for @required_field.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required_field;

  /// No description provided for @helpers_section_title.
  ///
  /// In en, this message translates to:
  /// **'Helpers'**
  String get helpers_section_title;

  /// No description provided for @helpers_pick_hint.
  ///
  /// In en, this message translates to:
  /// **'Pick {count} of {total} per team'**
  String helpers_pick_hint(int count, int total);

  /// No description provided for @helper_call_friend_name.
  ///
  /// In en, this message translates to:
  /// **'Call a friend'**
  String get helper_call_friend_name;

  /// No description provided for @helper_call_friend_desc.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s countdown to call a friend'**
  String helper_call_friend_desc(int seconds);

  /// No description provided for @helper_two_answers_name.
  ///
  /// In en, this message translates to:
  /// **'Two answers'**
  String get helper_two_answers_name;

  /// No description provided for @helper_two_answers_desc.
  ///
  /// In en, this message translates to:
  /// **'Team gets two answer attempts'**
  String get helper_two_answers_desc;

  /// No description provided for @helper_bench_player_name.
  ///
  /// In en, this message translates to:
  /// **'Bench a player'**
  String get helper_bench_player_name;

  /// No description provided for @helper_bench_player_desc.
  ///
  /// In en, this message translates to:
  /// **'Sit out one opposing player this question'**
  String get helper_bench_player_desc;

  /// No description provided for @helper_bounce_back_name.
  ///
  /// In en, this message translates to:
  /// **'Bounce back'**
  String get helper_bounce_back_name;

  /// No description provided for @helper_bounce_back_desc.
  ///
  /// In en, this message translates to:
  /// **'Send question to the other team (win or lose points)'**
  String get helper_bounce_back_desc;

  /// No description provided for @timer_section_title.
  ///
  /// In en, this message translates to:
  /// **'Question timer'**
  String get timer_section_title;

  /// No description provided for @timer_seconds_label.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String timer_seconds_label(int seconds);

  /// No description provided for @timer_no_limit.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get timer_no_limit;

  /// No description provided for @split_teams_title.
  ///
  /// In en, this message translates to:
  /// **'Split the teams for me'**
  String get split_teams_title;

  /// No description provided for @split_teams_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Optional — randomly assign players to both teams'**
  String get split_teams_subtitle;

  /// No description provided for @players_count_label.
  ///
  /// In en, this message translates to:
  /// **'Players count'**
  String get players_count_label;

  /// No description provided for @player_n_hint.
  ///
  /// In en, this message translates to:
  /// **'Player {number} name'**
  String player_n_hint(int number);

  /// No description provided for @split_now_button.
  ///
  /// In en, this message translates to:
  /// **'Split'**
  String get split_now_button;

  /// No description provided for @split_result_title.
  ///
  /// In en, this message translates to:
  /// **'Team assignments'**
  String get split_result_title;

  /// No description provided for @split_need_more_players.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 2 names to split'**
  String get split_need_more_players;

  /// No description provided for @start_game_button.
  ///
  /// In en, this message translates to:
  /// **'Start game'**
  String get start_game_button;

  /// No description provided for @login_sheet_title.
  ///
  /// In en, this message translates to:
  /// **'Sign in to start'**
  String get login_sheet_title;

  /// No description provided for @login_sheet_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Quick offline sign-in to keep your games saved locally'**
  String get login_sheet_subtitle;

  /// No description provided for @login_google.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get login_google;

  /// No description provided for @login_apple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get login_apple;

  /// No description provided for @login_continue_guest.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get login_continue_guest;

  /// No description provided for @board_placeholder_title.
  ///
  /// In en, this message translates to:
  /// **'Game board'**
  String get board_placeholder_title;
}

class _LocDelegate extends LocalizationsDelegate<Loc> {
  const _LocDelegate();

  @override
  Future<Loc> load(Locale locale) {
    return SynchronousFuture<Loc>(lookupLoc(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_LocDelegate old) => false;
}

Loc lookupLoc(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return LocAr();
    case 'en':
      return LocEn();
  }

  throw FlutterError(
    'Loc.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
