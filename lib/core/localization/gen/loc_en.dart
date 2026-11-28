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
}
