class PodcastEpisodeModel {
  final String id;
  final String title;
  final String host;
  final String episodeLabel;
  final String durationLabel;
  final String emoji;
  final String searchQuery;

  const PodcastEpisodeModel({
    required this.id,
    required this.title,
    required this.host,
    required this.episodeLabel,
    required this.durationLabel,
    required this.emoji,
    required this.searchQuery,
  });
}
