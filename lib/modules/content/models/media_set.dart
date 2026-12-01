import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// Text plus optional media for a question or answer. Each media value is one of:
/// an asset path (content.json, `assets/...`), a URL (Supabase Storage,
/// `https://...`) or an absolute file path (downloaded by `GameMediaRepo`).
class MediaSet extends Equatable {
  const MediaSet({
    required this.text,
    this.image,
    this.video,
    this.audio,
  });

  factory MediaSet.fromJson(Map<String, dynamic> json) {
    return MediaSet(
      text: validateString(json['text']),
      image: _nullableString(json['image']),
      video: _nullableString(json['video']),
      audio: _nullableString(json['audio']),
    );
  }

  final String text;
  final String? image;
  final String? video;
  final String? audio;

  /// True when at least one media asset path is present.
  bool get hasMedia => image != null || video != null || audio != null;

  /// The media value, whichever type is set (or `null`).
  String? get media => image ?? video ?? audio;

  /// Same text with the media value replaced, keeping its type.
  MediaSet withMedia(String? value) => MediaSet(
        text: text,
        image: image == null ? null : value,
        video: video == null ? null : value,
        audio: audio == null ? null : value,
      );

  Map<String, dynamic> toJson() => {
        'text': text,
        'image': image,
        'video': video,
        'audio': audio,
      };

  static String? _nullableString(dynamic src) =>
      validString(src) ? src.toString().trim() : null;

  @override
  List<Object?> get props => [text, image, video, audio];
}
