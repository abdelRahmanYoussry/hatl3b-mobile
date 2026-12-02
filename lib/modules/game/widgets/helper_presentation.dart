import 'package:flutter/material.dart';

import '../../../core/config/game_config.dart';
import '../../../core/localization/gen/loc.dart';

/// UI presentation (icon, localized name, short description) for each [HelperId].
///
/// Adding a helper = one strategy class + ARB strings + a config entry + a case here.
extension HelperPresentation on HelperId {
  IconData get icon => switch (this) {
        HelperId.callFriend => Icons.phone_in_talk_rounded,
        HelperId.ambush => Icons.gps_fixed_rounded,
        HelperId.twoAnswers => Icons.looks_two_rounded,
        HelperId.benchPlayer => Icons.event_seat_rounded,
        HelperId.bounceBack => Icons.swap_horiz_rounded,
      };

  String localizedName(Loc loc) => switch (this) {
        HelperId.callFriend => loc.helper_call_friend_name,
        HelperId.ambush => loc.helper_ambush_name,
        HelperId.twoAnswers => loc.helper_two_answers_name,
        HelperId.benchPlayer => loc.helper_bench_player_name,
        HelperId.bounceBack => loc.helper_bounce_back_name,
      };

  String localizedDescription(Loc loc, GameConfig config) => switch (this) {
        HelperId.callFriend => loc.helper_call_friend_desc(config.callFriendSeconds),
        HelperId.ambush => loc.helper_ambush_desc,
        HelperId.twoAnswers => loc.helper_two_answers_desc,
        HelperId.benchPlayer => loc.helper_bench_player_desc,
        HelperId.bounceBack => loc.helper_bounce_back_desc,
      };
}
