import 'package:equatable/equatable.dart';

import '../../../core/utils/data_utils.dart';

/// Text plus optional media for a question or answer: offline asset paths
/// (content.json) or URLs (Supabase Storage).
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
