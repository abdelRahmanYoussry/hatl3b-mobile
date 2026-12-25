import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/config/wait_rules.dart';
import '../../../core/localization/gen/loc.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../../core/widgets/loading/app_loader.dart';
import '../../content/models/media_set.dart';

enum MediaKind { image, video, audio }

/// One question or answer media and its kind.
class MediaItem {
  const MediaItem({required this.url, required this.kind});

  /// A web address, or a file path once the game's media is downloaded.
  final String url;
  final MediaKind kind;

  bool get isLocal => !url.startsWith('http://') && !url.startsWith('https://');

  /// A player for the video or audio, from the web or the device.
  VideoPlayerController player() =>
      isLocal ? VideoPlayerController.file(File(url)) : VideoPlayerController.networkUrl(Uri.parse(url));

  ImageProvider get _picture => isLocal ? FileImage(File(url)) : CachedNetworkImageProvider(url) as ImageProvider;

  /// The image, from the web (the loader while it downloads) or the device.
  Widget image() => isLocal
      ? Image.file(File(url), fit: BoxFit.contain)
      : CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.contain,
          placeholder: (_, _) => const Center(child: AppLoader()),
        );

  /// The media of [set] (video first, then audio, then the image).
  static MediaItem? of(MediaSet set) {
    if (set.video case final v? when v.isNotEmpty) return MediaItem(url: v, kind: MediaKind.video);
    if (set.audio case final a? when a.isNotEmpty) return MediaItem(url: a, kind: MediaKind.audio);
    if (set.image case final i? when i.isNotEmpty) return MediaItem(url: i, kind: MediaKind.image);
    return null;
  }
}

/// The media box on the question card (Figma `Question — Media`): the image
/// or a frame of the video with ▶, opened full screen on a tap (Figma P09);
/// audio plays right in the box as a voice note ([_AudioNote]).
class QuestionMedia extends StatelessWidget {
  const QuestionMedia({super.key, required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final radius = BorderRadius.circular(AppDimens.radius16);
    if (item.kind == MediaKind.audio) {
      return ClipRRect(
        borderRadius: radius,
        child: _AudioNote(item: item),
      );
    }
    void open() => Nav.mediaFullscreen.push<void>(context, args: item);

    return Semantics(
      button: true,
      label: loc.media_fullscreen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: item.kind == MediaKind.image
            ? _Picture(item: item)
            : ClipRRect(
                borderRadius: radius,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ColoredBox(
                      color: AppColors.dark,
                      child: _VideoThumbnail(item: item),
                    ),
                    PositionedDirectional(
                      top: AppDimens.space8,
                      end: AppDimens.space8,
                      child: Icon3D(Icon3d.mediaVideo, size: AppDimens.icon32),
                    ),
                    const _FullscreenMark(),
                  ],
                ),
              ),
      ),
    );
  }
}

class _FullscreenMark extends StatelessWidget {
  const _FullscreenMark();

  @override
  Widget build(BuildContext context) => PositionedDirectional(
    bottom: AppDimens.space8,
    start: AppDimens.space8,
    child: Icon3D(Icon3d.fullscreen, size: AppDimens.icon32),
  );
}

/// The whole image in a frame of its own shape, as large as the box allows:
/// no coloured bars beside a flag. The soft box shows only while it loads, or
/// when it cannot be read. One from the web that fails is tried again by
/// itself.
class _Picture extends StatefulWidget {
  const _Picture({required this.item});

  final MediaItem item;

  @override
  State<_Picture> createState() => _PictureState();
}

class _PictureState extends State<_Picture> {
  late final ImageStreamListener _listener = ImageStreamListener(_loaded, onError: (_, _) => _fail());
  ImageStream? _stream;
  Timer? _retry;
  double? _ratio;
  bool _failed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolve();
  }

  @override
  void didUpdateWidget(_Picture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.url == widget.item.url) return;
    _retry?.cancel();
    _ratio = null;
    _failed = false;
    _resolve();
  }

  void _resolve() {
    final stream = widget.item._picture.resolve(createLocalImageConfiguration(context));
    if (stream.key == _stream?.key) return;
    _stream?.removeListener(_listener);
    _stream = stream..addListener(_listener);
  }

  void _loaded(ImageInfo info, bool sync) {
    final ratio = info.image.width / info.image.height;
    info.dispose();
    if (ratio == _ratio && !_failed) return;
    setState(() {
      _ratio = ratio;
      _failed = false;
    });
  }

  void _fail() {
    if (!mounted) return;
    setState(() => _failed = true);
    if (widget.item.isLocal) return;
    _retry?.cancel();
    _retry = Timer(WaitRules.retryAfter, () {
      _stream?.removeListener(_listener);
      _stream = null;
      _resolve();
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppDimens.radius16);
    final ratio = _ratio;
    if (_failed || ratio == null) {
      return ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: AppColors.brandSoft,
          child: Center(child: _failed ? Icon3D(Icon3d.mediaImage, size: AppDimens.mediaPlay) : const AppLoader()),
        ),
      );
    }
    return Center(
      child: AspectRatio(
        aspectRatio: ratio,
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image(image: widget.item._picture, fit: BoxFit.cover),
              // A white picture (Japan's flag) keeps its edge on the card.
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  border: Border.all(color: AppColors.border),
                ),
              ),
              const _FullscreenMark(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The question's audio as a voice note. It shows the design's dark box with
/// ▶ until the first tap, then plays in place: ▶ / ⏸, the wave (played part in
/// yellow, a tap or drag seeks) and the time.
class _AudioNote extends StatefulWidget {
  const _AudioNote({required this.item});

  final MediaItem item;

  /// How many bars the wave has.
  static const bars = 36;

  @override
  State<_AudioNote> createState() => _AudioNoteState();
}

class _AudioNoteState extends State<_AudioNote> {
  VideoPlayerController? _player;
  bool _failed = false;

  /// The bar heights (0..1). A fixed shape per file, not read from the sound:
  /// reading the real wave would mean decoding the whole file on the phone.
  late final List<double> _wave = () {
    final random = math.Random(widget.item.url.hashCode);
    return List.generate(_AudioNote.bars, (_) => 0.25 + random.nextDouble() * 0.75);
  }();

  Future<void> _start() async {
    final player = widget.item.player();
    setState(() => _player = player);
    player.addListener(_changed);
    try {
      await player.initialize();
      if (mounted) await player.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _changed() {
    if (!mounted) return;
    final player = _player!;
    final value = player.value;
    // Played to the end: back to the start, ready to play again.
    if (value.isInitialized && !value.isPlaying && value.position >= value.duration && value.duration > Duration.zero) {
      player.seekTo(Duration.zero);
    }
    setState(() {});
  }

  void _seek(double fraction) {
    final player = _player;
    if (player == null || !player.value.isInitialized) return;
    player.seekTo(player.value.duration * fraction.clamp(0, 1));
  }

  @override
  void dispose() {
    _player?.removeListener(_changed);
    _player?.dispose();
    super.dispose();
  }

  static String _time(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final player = _player;

    if (player == null) {
      // The design's box until the first tap.
      return Semantics(
        button: true,
        label: loc.media_play,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _start,
          child: ColoredBox(
            color: AppColors.dark,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Center(child: Icon3D(Icon3d.mediaPlay, size: AppDimens.mediaPlay)),
                PositionedDirectional(
                  top: AppDimens.space8,
                  end: AppDimens.space8,
                  child: Icon3D(Icon3d.mediaAudio, size: AppDimens.icon32),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final value = player.value;
    final ready = value.isInitialized;
    final total = value.duration.inMilliseconds;
    final progress = !ready || total == 0 ? 0.0 : value.position.inMilliseconds / total;

    Widget body;
    if (_failed) {
      body = Center(
        child: Text(
          loc.media_failed,
          textAlign: TextAlign.center,
          style: styles.body.copyWith(color: AppColors.textOnBrand),
        ),
      );
    } else if (!ready) {
      body = const Center(child: AppLoader());
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Semantics(
                button: true,
                label: value.isPlaying ? loc.media_pause : loc.media_play,
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => value.isPlaying ? player.pause() : player.play(),
                  child: Container(
                    width: AppDimens.buttonM,
                    height: AppDimens.buttonM,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                    child: Icon3D(value.isPlaying ? Icon3d.pause : Icon3d.mediaPlay, size: AppDimens.icon24),
                  ),
                ),
              ),
              SizedBox(width: AppDimens.space12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) => _seek(d.localPosition.dx / box.maxWidth),
                    onHorizontalDragUpdate: (d) => _seek(d.localPosition.dx / box.maxWidth),
                    child: SizedBox(
                      height: AppDimens.buttonM,
                      child: CustomPaint(
                        size: Size(box.maxWidth, AppDimens.buttonM),
                        painter: _WavePainter(wave: _wave, progress: progress),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppDimens.space8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${_time(value.position)} / ${_time(value.duration)}',
              style: styles.caption.copyWith(color: AppColors.textOnBrand),
            ),
          ),
        ],
      );
    }

    return ColoredBox(
      color: AppColors.dark,
      child: Padding(
        padding: EdgeInsets.all(AppDimens.space16),
        // The wave runs left to right like the time, in Arabic too. On a short
        // box the note shrinks instead of overflowing.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: LayoutBuilder(
            builder: (context, box) => FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(width: box.maxWidth, child: body),
            ),
          ),
        ),
      ),
    );
  }
}

/// The voice-note wave: rounded bars, the played part in yellow.
class _WavePainter extends CustomPainter {
  const _WavePainter({required this.wave, required this.progress});

  final List<double> wave;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final slot = size.width / wave.length;
    final bar = slot * 0.55;
    final played = Paint()..color = AppColors.accent;
    final rest = Paint()..color = AppColors.mediaTrack;
    for (var i = 0; i < wave.length; i++) {
      final height = size.height * wave[i];
      final rect = Rect.fromLTWH(i * slot + (slot - bar) / 2, (size.height - height) / 2, bar, height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(bar / 2)),
        (i + 0.5) / wave.length <= progress ? played : rest,
      );
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.progress != progress || old.wave != wave;
}

/// A still frame of the video filling the box, with ▶ on it. The loader
/// shows while the frame loads; ▶ alone if the video cannot be read.
class _VideoThumbnail extends StatefulWidget {
  const _VideoThumbnail({required this.item});

  final MediaItem item;

  /// The first frame is often black, so show a frame a little later.
  static const frameAt = Duration(milliseconds: 500);

  @override
  State<_VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<_VideoThumbnail> {
  VideoPlayerController? _player;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final player = widget.item.player();
    _player = player;
    try {
      await player.initialize();
      await player.setVolume(0);
      final duration = player.value.duration;
      await player.seekTo(duration > _VideoThumbnail.frameAt ? _VideoThumbnail.frameAt : Duration.zero);
      if (mounted) setState(() => _ready = true);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    _player?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = _player;
    final size = player?.value.size ?? Size.zero;
    final play = Center(child: Icon3D(Icon3d.mediaPlay, size: AppDimens.mediaPlay));
    if (_failed || (_ready && size.isEmpty)) return play;
    if (!_ready || player == null) return const Center(child: AppLoader());
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          child: FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(width: size.width, height: size.height, child: VideoPlayer(player)),
          ),
        ),
        play,
      ],
    );
  }
}

/// Media full screen (Figma P09): the image to zoom, or the player with its
/// progress line and time. X closes it.
class MediaFullscreenPage extends StatefulWidget {
  const MediaFullscreenPage({super.key, required this.item});

  final MediaItem item;

  @override
  State<MediaFullscreenPage> createState() => _MediaFullscreenPageState();
}

class _MediaFullscreenPageState extends State<MediaFullscreenPage> {
  VideoPlayerController? _player;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.item.kind != MediaKind.image) {
      final player = widget.item.player();
      _player = player;
      player.addListener(_changed);
      player.initialize().then(
        (_) {
          if (mounted) player.play();
        },
        onError: (_) {
          if (mounted) setState(() => _failed = true);
        },
      );
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _player?.removeListener(_changed);
    _player?.dispose();
    super.dispose();
  }

  static String _time(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final styles = AppTextStyles.of(context);
    final player = _player;
    final ready = player != null && player.value.isInitialized;

    Widget body;
    if (widget.item.kind == MediaKind.image) {
      body = InteractiveViewer(maxScale: 4, child: Center(child: widget.item.image()));
    } else if (_failed) {
      body = Center(
        child: Text(loc.media_failed, style: styles.bodyL.copyWith(color: AppColors.textOnBrand)),
      );
    } else {
      body = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: ready ? () => player.value.isPlaying ? player.pause() : player.play() : null,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (ready && widget.item.kind == MediaKind.video)
              AspectRatio(aspectRatio: player.value.aspectRatio, child: VideoPlayer(player))
            else if (widget.item.kind == MediaKind.audio)
              Icon3D(Icon3d.music, size: AppDimens.revealIcon * 1.5),
            if (!ready)
              const AppLoader()
            else if (!player.value.isPlaying)
              Semantics(
                button: true,
                label: loc.media_play,
                child: Icon3D(Icon3d.mediaPlay, size: AppDimens.mediaPlay),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.mediaBackground,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: body),
            PositionedDirectional(
              top: AppDimens.space16,
              start: AppDimens.space16,
              child: AppIconButton(
                icon: Icon3d.close,
                tooltip: loc.close,
                variant: AppIconButtonVariant.onBrand,
                small: true,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            if (ready)
              PositionedDirectional(
                start: AppDimens.space24,
                end: AppDimens.space24,
                bottom: AppDimens.space16,
                child: Row(
                  children: [
                    Text(
                      '${_time(player.value.position)} / ${_time(player.value.duration)}',
                      textDirection: TextDirection.ltr,
                      style: styles.caption.copyWith(color: AppColors.textOnBrand),
                    ),
                    SizedBox(width: AppDimens.space16),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: VideoProgressIndicator(
                          player,
                          allowScrubbing: true,
                          padding: EdgeInsets.zero,
                          colors: const VideoProgressColors(
                            playedColor: AppColors.accent,
                            bufferedColor: AppColors.mediaTrack,
                            backgroundColor: AppColors.mediaTrack,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
