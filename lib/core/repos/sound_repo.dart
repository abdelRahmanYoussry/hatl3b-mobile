import 'package:flutter/foundation.dart';

import '../cache/cache_helper.dart';
import '../constants/cache_keys.dart';

/// The player's sound and music switches (Settings), saved on the device.
/// Both are on by default.
class SoundRepo extends ChangeNotifier {
  SoundRepo({required this.cacheHelper});

  final CacheHelper cacheHelper;

  bool _sounds = true;
  bool _music = true;

  /// Sound effects (taps, correct / wrong, timer).
  bool get sounds => _sounds;

  /// Background music.
  bool get music => _music;

  /// Call once on start.
  void load() {
    _sounds = cacheHelper.get(CacheKeys.sounds) != false;
    _music = cacheHelper.get(CacheKeys.music) != false;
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
}
