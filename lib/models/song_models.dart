class SongModel {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final String mood;
  final int accentColorHex;
  final String album;
  final String artworkUrl;
  final String previewUrl;
  final bool isArijitTrack;

  const SongModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.mood,
    required this.accentColorHex,
    required this.album,
    required this.artworkUrl,
    required this.previewUrl,
    this.isArijitTrack = false,
  });

  bool get hasPreview => previewUrl.isNotEmpty;

  SongModel copyWith({
    String? id,
    String? title,
    String? artist,
    String? duration,
    String? mood,
    int? accentColorHex,
    String? album,
    String? artworkUrl,
    String? previewUrl,
    bool? isArijitTrack,
  }) {
    return SongModel(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      duration: duration ?? this.duration,
      mood: mood ?? this.mood,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      album: album ?? this.album,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      previewUrl: previewUrl ?? this.previewUrl,
      isArijitTrack: isArijitTrack ?? this.isArijitTrack,
    );
  }
}
