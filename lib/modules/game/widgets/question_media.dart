import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../core/localization/gen/loc.dart';
import '../../../core/navigation/nav.dart';
import '../../../core/theme/extensions/app_text_styles.dart';
import '../../../core/theme/tokens/app_colors.dart';
import '../../../core/theme/tokens/app_dimens.dart';
import '../../../core/widgets/buttons/app_icon_button.dart';
import '../../../core/widgets/icons/icon_3d.dart';
import '../../content/models/media_set.dart';

enum MediaKind { image, video, audio }

/// One question or answer media and its kind.
class MediaItem {
  const MediaItem({required this.url, required this.kind});

  final String url;
  final MediaKind kind;

  /// The media of [set] (video first, then audio, then the image).
  static MediaItem? of(MediaSet set) {
    if (set.video case final v? when v.isNotEmpty) return MediaItem(url: v, kind: MediaKind.video);
    if (set.audio case final a? when a.isNotEmpty) return MediaItem(url: a, kind: MediaKind.audio);
    if (set.image case final i? when i.isNotEmpty) return MediaItem(url: i, kind: MediaKind.image);
    return null;
  }
}

/// The media box on the question card (Figma `Question — Media`): the image,
/// or a dark player with ▶ for video and audio. A tap opens it full screen
/// (Figma P09).
class QuestionMedia extends StatelessWidget {
  const QuestionMedia({super.key, required this.item});

  final MediaItem item;

  @override
  Widget build(BuildContext context) {
    final loc = Loc.of(context);
    final radius = BorderRadius.circular(AppDimens.radius16);
    void open() => Nav.mediaFullscreen.push<void>(context, args: item);

    return Semantics(
      button: true,
      label: loc.media_fullscreen,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item.kind == MediaKind.image)
                ColoredBox(
                  color: AppColors.brandSoft,
                  child: CachedNetworkImage(
                    imageUrl: item.url,
                    fit: BoxFit.contain,
                    errorWidget: (_, _, _) => Center(child: Icon3D(Icon3d.mediaImage, size: AppDimens.mediaPlay)),
                  ),
                )
              else
                ColoredBox(
                  color: AppColors.dark,
                  child: Center(child: Icon3D(Icon3d.mediaPlay, size: AppDimens.mediaPlay)),
                ),
              if (item.kind != MediaKind.image)
                PositionedDirectional(
                  top: AppDimens.space8,
                  end: AppDimens.space8,
                  child: Icon3D(
                    item.kind == MediaKind.video ? Icon3d.mediaVideo : Icon3d.mediaAudio,
                    size: AppDimens.icon32,
                  ),
                ),
              PositionedDirectional(
                bottom: AppDimens.space8,
                start: AppDimens.space8,
                child: Icon3D(Icon3d.fullscreen, size: AppDimens.icon32),
              ),
            ],
          ),
        ),
      ),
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
      final player = VideoPlayerController.networkUrl(Uri.parse(widget.item.url));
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
      body = InteractiveViewer(
        maxScale: 4,
        child: Center(
          child: CachedNetworkImage(imageUrl: widget.item.url, fit: BoxFit.contain),
        ),
      );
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
            if (!ready || !player.value.isPlaying)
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
