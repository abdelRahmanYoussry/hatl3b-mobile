import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../repos/sound_repo.dart';
import 'sound_player.dart';

/// [SoundPlayer] over `audioplayers`. Plays only the files that exist in the
/// app (checked once in the asset manifest), so with no files it never
/// touches the audio plugin. Follows [settings] live, and pauses the music
/// while the app is in the background.
class AudioSoundPlayer implements SoundPlayer {
  AudioSoundPlayer({required this.settings, AssetBundle? bundle}) : _bundle = bundle ?? rootBundle {
    settings.addListener(_syncMusic);
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    _loadAvailable();
  }

  final SoundRepo settings;
  final AssetBundle _bundle;
  late final AppLifecycleListener _lifecycle;

  /// The files that exist, under `assets/` (`null` until the manifest loads).
  Set<String>? _available;
  final Map<SoundEffect, AudioPlayer> _effects = {};
  AudioPlayer? _music;
  bool _musicPlaying = false;
  int _mutes = 0;
  bool _foreground = true;

  bool _exists(String asset) => _available?.contains('assets/$asset') ?? false;

  Future<void> _loadAvailable() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(_bundle);
      _available = manifest.listAssets().where((a) => a.startsWith('assets/sounds/')).toSet();
    } catch (e) {
      _available = const {};
      _log('manifest', e);
    }
    _syncMusic();
  }

  @override
  void play(SoundEffect effect) {
    if (!settings.sounds || !_exists(effect.asset)) return;
    _guard('play ${effect.name}', () async {
      final player = _effects[effect] ??= AudioPlayer()..setPlayerMode(PlayerMode.lowLatency);
      await player.stop();
      await player.play(AssetSource(effect.asset));
    });
  }

  @override
  void muteMusic(bool mute) {
    _mutes = (_mutes + (mute ? 1 : -1)).clamp(0, 1 << 20);
    _syncMusic();
  }

  void _onLifecycle(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _syncMusic();
  }

  /// Starts or stops the music to match the settings, the screens and the app.
  void _syncMusic() {
    final want = settings.music && _mutes == 0 && _foreground && _exists(SoundPlayer.musicAsset);
    if (want == _musicPlaying) return;
    _musicPlaying = want;
    _guard('music', () async {
      if (want) {
        final music = _music ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);
        await music.play(AssetSource(SoundPlayer.musicAsset), volume: 0.4);
      } else {
        await _music?.pause();
      }
    });
  }

  void _guard(String what, Future<void> Function() action) {
    action().catchError((Object e) => _log(what, e));
  }

  void _log(String what, Object error) {
    if (kDebugMode) debugPrint('AudioSoundPlayer $what: $error');
  }

  @override
  Future<void> dispose() async {
    settings.removeListener(_syncMusic);
    _lifecycle.dispose();
    for (final player in _effects.values) {
      await player.dispose();
    }
    await _music?.dispose();
  }
}
