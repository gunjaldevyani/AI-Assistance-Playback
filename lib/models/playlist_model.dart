class PlaylistModel {
  final String id;
  final String name;
  final List<String> songIds;

  const PlaylistModel({
    required this.id,
    required this.name,
    required this.songIds,
  });

  PlaylistModel copyWith({
    String? id,
    String? name,
    List<String>? songIds,
  }) {
    return PlaylistModel(
      id: id ?? this.id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'songIds': songIds,
      };

  static PlaylistModel fromJson(Map<String, dynamic> json) {
    final rawIds = (json['songIds'] as List?) ?? const [];
    return PlaylistModel(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      songIds: rawIds.map((e) => e.toString()).toList(),
    );
  }
}

