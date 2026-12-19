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

  /// The music has a source (it resumes where it stopped instead of starting over).
  bool _musicStarted = false;

  /// Played to the end with «تكرار الموسيقى» off: silent until it is turned on
  /// or the app opens again.
  bool _musicEnded = false;

  /// The whole app was too loud: effects at half, the music lower still.
  static const double effectVolume = 0.5;
  static const double musicVolume = 0.25;

  /// Effects play over the music without taking the phone's audio focus
  /// (with focus, Android paused the music at every tap).
  static final AudioContext _effectContext = AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build();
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
      var player = _effects[effect];
      if (player == null) {
        player = _effects[effect] = AudioPlayer();
        await player.setAudioContext(_effectContext);
        await player.setPlayerMode(PlayerMode.lowLatency);
      }
      await player.stop();
      await player.play(AssetSource(effect.asset), volume: effectVolume);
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

  /// Starts, resumes or pauses the music to match the settings, the screens
  /// (the splash and the board mute it) and the app. A pause keeps the place:
  /// back from a game, the music goes on where it stopped.
  void _syncMusic() {
    if (settings.musicLoop || !settings.music) _musicEnded = false;
    _music?.setReleaseMode(settings.musicLoop ? ReleaseMode.loop : ReleaseMode.stop);
    final want = settings.music && !_musicEnded && _mutes == 0 && _foreground && _exists(SoundPlayer.musicAsset);
    if (want == _musicPlaying) return;
    _musicPlaying = want;
    _guard('music', () async {
      if (want) {
        final music = _music ??= _newMusicPlayer();
        if (_musicStarted) {
          await music.resume();
        } else {
          _musicStarted = true;
          await music.play(AssetSource(SoundPlayer.musicAsset), volume: musicVolume);
        }
      } else {
        await _music?.pause();
      }
    });
  }

  AudioPlayer _newMusicPlayer() {
    final player = AudioPlayer()..setReleaseMode(settings.musicLoop ? ReleaseMode.loop : ReleaseMode.stop);
    // Played to the end (no loop): next time it starts from the top.
    player.onPlayerComplete.listen((_) {
      if (settings.musicLoop) return;
      _musicEnded = true;
      _musicStarted = false;
      _musicPlaying = false;
    });
    return player;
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
