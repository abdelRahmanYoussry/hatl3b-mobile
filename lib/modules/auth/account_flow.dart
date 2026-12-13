import 'package:flutter/widgets.dart';

import '../../core/navigation/nav.dart';
import 'widgets/account_builder.dart';

/// Where the screens send a guest. With the server account
/// ([AccountBuilder.online]) these are the Figma account screens; without
/// it (no env file: tests, offline runs) the old test login sheet.
abstract final class AccountFlow {
  /// «سجّل دخول» (home, settings): the log-in page. `true` once signed in.
  static Future<bool> signIn(BuildContext context) async {
    if (!AccountBuilder.online) return await Nav.mockLogin.sheet<bool>(context) == true;
    return await Nav.signIn.push<bool>(context) == true;
  }

  /// Before a game starts: the free-game gate for guests. `true` when the
  /// player is (now) signed in.
  static Future<bool> requireAccount(BuildContext context) async {
    if (AccountBuilder.current.signedIn) return true;
    if (!AccountBuilder.online) return await Nav.mockLogin.sheet<bool>(context) == true;
    return await Nav.freeGameGate.push<bool>(context) == true;
  }
}
