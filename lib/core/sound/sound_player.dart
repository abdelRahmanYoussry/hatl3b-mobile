import 'package:flutter/widgets.dart';

import '../di/di.dart';

/// The game's sound effects. Each one is a file in `assets/sounds/`
/// ([asset]); a missing file is simply silent (the files come from the
/// client, see `assets/sounds/README.md`).
enum SoundEffect {
  /// Any 3D button.
  tap('tap'),

  /// A cell opens on the board.
  cellOpen('cell_open'),

  /// A team takes the points.
  correct('correct'),

  /// Nobody takes the points.
  wrong('wrong'),

  /// A team uses a helper.
  helper('helper'),

  /// The question timer reaches `questionWarnSeconds`.
  timeWarning('time_warning'),

  /// The game ends with a winner.
  win('win'),

  /// The game ends in a draw.
  draw('draw'),

  /// «الإجابة»: the answer shows.
  answerReveal('answer_reveal'),

  /// «كلّم صاحبك» ends («إنهاء», or the countdown ran out).
  callEnd('call_end'),

  /// A helper card closes without being used (X, a tap outside, or the
  /// banner going away).
  helperExit('helper_exit'),

  /// «قسّملي الفرق»: the teams are split.
  shuffle('shuffle'),

  /// Good news: a purchase went through, a new account.
  success('success');

  const SoundEffect(this.name);

  final String name;

  /// The path under `assets/`.
  String get asset => 'sounds/$name.mp3';
}

/// Plays the sound effects and the background music, following the
/// «الأصوات» / «الموسيقى» settings. Never throws: a sound must never break
/// the game.
abstract class SoundPlayer {
  /// The background music file under `assets/`.
  static const String musicAsset = 'sounds/music.mp3';

  /// Plays [effect] once (nothing when sounds are off or the file is missing).
  void play(SoundEffect effect);

  /// A screen that wants silence (the board) calls this on open with `true`
  /// and on close with `false`; the music plays only when no screen mutes it.
  void muteMusic(bool mute);

  Future<void> dispose();

  /// [effect] through the app's player, if there is one (tests may have none).
  static void playEffect(SoundEffect effect) {
    if (di.isRegistered<SoundPlayer>()) di<SoundPlayer>().play(effect);
  }

  /// [muteMusic] through the app's player, if there is one.
  static void setMusicMuted(bool mute) {
    if (di.isRegistered<SoundPlayer>()) di<SoundPlayer>().muteMusic(mute);
  }
}

/// No sound at all (tests, or a device without audio). Records what was
/// asked so tests can check it.
class SilentSoundPlayer implements SoundPlayer {
  final List<SoundEffect> played = [];
  int musicMutes = 0;

  @override
  void play(SoundEffect effect) => played.add(effect);

  @override
  void muteMusic(bool mute) => musicMutes += mute ? 1 : -1;

  @override
  Future<void> dispose() async {}
}

/// Silences the background music while it is on screen (the board has its own
/// sounds).
class MusicMute extends StatefulWidget {
  const MusicMute({super.key, required this.child});

  final Widget child;

  @override
  State<MusicMute> createState() => _MusicMuteState();
}

class _MusicMuteState extends State<MusicMute> {
  @override
  void initState() {
    super.initState();
    SoundPlayer.setMusicMuted(true);
  }

  @override
  void dispose() {
    SoundPlayer.setMusicMuted(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
