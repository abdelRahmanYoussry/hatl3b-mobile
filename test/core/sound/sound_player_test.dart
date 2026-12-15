import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hatl3ab/core/cache/cache_helper.dart';
import 'package:hatl3ab/core/di/di.dart';
import 'package:hatl3ab/core/repos/sound_repo.dart';
import 'package:hatl3ab/core/sound/audio_sound_player.dart';
import 'package:hatl3ab/core/sound/sound_player.dart';
import 'package:hatl3ab/core/widgets/buttons/app_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../modules/home/home_test_kit.dart' show pumpScreen, setUpScreenDi;

void main() {
  late SilentSoundPlayer sounds;

  setUp(() async {
    await setUpScreenDi();
    sounds = SilentSoundPlayer();
    di.registerSingleton<SoundPlayer>(sounds);
  });
  tearDown(() => di.reset());

  testWidgets('a 3D button plays the tap, a disabled one does not', (tester) async {
    var pressed = 0;
    await pumpScreen(
      tester,
      Scaffold(
        body: Column(
          children: [
            AppButton(label: 'on', onPressed: () => pressed++),
            const AppButton(label: 'off', onPressed: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('on'));
    await tester.tap(find.text('off'));
    await tester.pump();
    expect(pressed, 1);
    expect(sounds.played, [SoundEffect.tap]);
  });

  testWidgets('MusicMute silences the music while it is on screen', (tester) async {
    await tester.pumpWidget(const MusicMute(child: SizedBox()));
    expect(sounds.musicMutes, 1);
    await tester.pumpWidget(const SizedBox());
    expect(sounds.musicMutes, 0);
  });

  test('every effect has its own file name under sounds/', () {
    final assets = SoundEffect.values.map((e) => e.asset).toSet();
    expect(assets, hasLength(SoundEffect.values.length));
    expect(assets.every((a) => a.startsWith('sounds/') && a.endsWith('.mp3')), isTrue);
  });

  testWidgets('without the sound files nothing plays and nothing breaks', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SoundRepo(cacheHelper: CacheHelper(await SharedPreferences.getInstance()))..load();
    // A bundle with no files: the app's sounds exist now, but this checks a
    // build without them (and the test has no audio plugin to play them).
    final player = AudioSoundPlayer(settings: settings, bundle: _NoFilesBundle());
    await tester.pump();
    for (final effect in SoundEffect.values) {
      player.play(effect);
    }
    player
      ..muteMusic(true)
      ..muteMusic(false);
    await settings.setMusic(false);
    await settings.setMusic(true);
    await tester.pump();
    expect(tester.takeException(), isNull);
    await player.dispose();
  });
}

/// An asset bundle with nothing in it.
class _NoFilesBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) => throw FlutterError('no asset: $key');
}
