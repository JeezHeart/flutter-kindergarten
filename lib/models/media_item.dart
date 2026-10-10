enum MediaType { audio, video }

class MediaItem {
  final String title;
  final String assetPath;
  final String emoji;
  final String description;
  final MediaType type;

  const MediaItem({
    required this.title,
    required this.assetPath,
    required this.emoji,
    required this.description,
    required this.type,
  });

  bool get isVideo => type == MediaType.video;
  bool get isAudio => type == MediaType.audio;

  String get fileExtension {
    return assetPath.split('.').last.toLowerCase();
  }
}
