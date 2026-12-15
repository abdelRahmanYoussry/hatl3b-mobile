import 'package:flutter/foundation.dart';

import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';

/// The player's sound and music switches (Settings), saved on the device.
/// Sounds and music are on by default; the music plays once unless «تكرار
/// الموسيقى» is on.
class SoundRepo extends ChangeNotifier {
  SoundRepo({required this.cacheHelper});

  final CacheHelper cacheHelper;

  bool _sounds = true;
  bool _music = true;
  bool _musicLoop = false;

  /// Sound effects (taps, correct / wrong, timer).
  bool get sounds => _sounds;

  /// Background music.
  bool get music => _music;

  /// The music starts over when it ends.
  bool get musicLoop => _musicLoop;

  /// Call once on start.
  void load() {
    _sounds = cacheHelper.get(CacheKeys.sounds) != false;
    _music = cacheHelper.get(CacheKeys.music) != false;
    _musicLoop = cacheHelper.get(CacheKeys.musicLoop) == true;
  }

  Future<void> setSounds(bool value) async {
    if (value == _sounds) return;
    _sounds = value;
    notifyListeners();
    await cacheHelper.put(CacheKeys.sounds, value);
  }

  Future<void> setMusic(bool value) async {
    if (value == _music) return;
    _music = value;
    notifyListeners();
    await cacheHelper.put(CacheKeys.music, value);
  }

  Future<void> setMusicLoop(bool value) async {
    if (value == _musicLoop) return;
    _musicLoop = value;
    notifyListeners();
    await cacheHelper.put(CacheKeys.musicLoop, value);
  }
}
