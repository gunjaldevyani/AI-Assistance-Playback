import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../models/playlist_model.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';
import 'widgets/song_artwork.dart';

class PlaylistsScreen extends GetView<SongsController> {
  const PlaylistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: Obx(() {
            final playlists = controller.playlists;
            final cards = playlists.isEmpty
                ? _demoCards(controller)
                : playlists
                      .map(
                        (playlist) => _PlaylistPreviewCardData.fromPlaylist(
                          playlist,
                          controller.songsForPlaylist(playlist),
                        ),
                      )
                      .toList();

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: PlaybackTheme.ink,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        'Your Playlists',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: PlaybackTheme.ink,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _openCreatePlaylistDialog,
                      child: const Text(
                        'Edit',
                        style: TextStyle(
                          color: PlaybackTheme.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 190,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: cards.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 14),
                    itemBuilder: (context, index) {
                      final card = cards[index];
                      return _PlaylistPreviewCard(
                        card: card,
                        onTap: card.playlistId == null
                            ? _openCreatePlaylistDialog
                            : () => Get.to(
                                () => PlaylistDetailScreen(
                                  playlistId: card.playlistId!,
                                ),
                              ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Playlist Library',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: PlaybackTheme.ink,
                        ),
                      ),
                    ),
                    _PrimaryPillButton(
                      icon: Icons.add_rounded,
                      label: 'New',
                      onTap: _openCreatePlaylistDialog,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (playlists.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'No playlists yet. Create one and start adding songs from Home, Search, or Player.',
                      style: TextStyle(
                        color: PlaybackTheme.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  ...playlists.map(
                    (playlist) => _PlaylistListTile(playlist: playlist),
                  ),
              ],
            );
          }),
        ),
      ),
    );
  }

  List<_PlaylistPreviewCardData> _demoCards(SongsController controller) {
    return [
      _PlaylistPreviewCardData(
        title: 'Night Vibes',
        subtitle: '${controller.trendingSongs.length.clamp(8, 20)} songs',
        icon: Icons.music_note_rounded,
        tileColor: const Color(0xFFE6E8FA),
        accentColor: PlaybackTheme.secondary,
      ),
      const _PlaylistPreviewCardData(
        title: 'Morning Mix',
        subtitle: '12 songs',
        icon: Icons.favorite_rounded,
        tileColor: Color(0xFFFFEBDD),
        accentColor: Color(0xFFFFB52E),
      ),
      const _PlaylistPreviewCardData(
        title: 'Study Mode',
        subtitle: '20 songs',
        icon: Icons.spa_rounded,
        tileColor: Color(0xFFE6FFE4),
        accentColor: PlaybackTheme.accent,
      ),
    ];
  }

  void _openCreatePlaylistDialog() {
    final text = TextEditingController();
    Get.dialog(
      AlertDialog(
        title: const Text('Create playlist'),
        content: TextField(
          controller: text,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = text.text.trim();
              if (name.isEmpty) return;
              controller.createPlaylist(name);
              Get.back();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _PlaylistPreviewCardData {
  const _PlaylistPreviewCardData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tileColor,
    required this.accentColor,
    this.playlistId,
    this.coverSong,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color tileColor;
  final Color accentColor;
  final String? playlistId;
  final SongModel? coverSong;

  factory _PlaylistPreviewCardData.fromPlaylist(
    PlaylistModel playlist,
    List<SongModel> songs,
  ) {
    final String lower = playlist.name.toLowerCase();
    final SongModel? coverSong = songs.isNotEmpty ? songs.first : null;

    Color tileColor = const Color(0xFFE6E8FA);
    Color accentColor = PlaybackTheme.secondary;
    IconData icon = Icons.music_note_rounded;

    if (lower.contains('morning') || lower.contains('love')) {
      tileColor = const Color(0xFFFFEBDD);
      accentColor = const Color(0xFFFFB52E);
      icon = Icons.favorite_rounded;
    } else if (lower.contains('study') || lower.contains('focus')) {
      tileColor = const Color(0xFFE6FFE4);
      accentColor = PlaybackTheme.accent;
      icon = Icons.spa_rounded;
    } else if (lower.contains('night') || lower.contains('chill')) {
      tileColor = const Color(0xFFE6E8FA);
      accentColor = PlaybackTheme.secondary;
      icon = Icons.music_note_rounded;
    }

    return _PlaylistPreviewCardData(
      playlistId: playlist.id,
      title: playlist.name,
      subtitle: '${playlist.songIds.length} songs',
      icon: icon,
      tileColor: tileColor,
      accentColor: accentColor,
      coverSong: coverSong,
    );
  }
}

class _PlaylistPreviewCard extends StatelessWidget {
  const _PlaylistPreviewCard({required this.card, required this.onTap});

  final _PlaylistPreviewCardData card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 136,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: 136,
                  height: 136,
                  decoration: BoxDecoration(
                    color: card.tileColor,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: card.coverSong != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: SongArtwork(
                            song: card.coverSong!,
                            size: 136,
                            radius: 24,
                            useLargeArtwork: true,
                          ),
                        )
                      : Icon(card.icon, size: 54, color: card.accentColor),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              card.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: PlaybackTheme.ink,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              card.subtitle,
              style: const TextStyle(
                color: PlaybackTheme.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistListTile extends GetView<SongsController> {
  const _PlaylistListTile({required this.playlist});

  final PlaylistModel playlist;

  @override
  Widget build(BuildContext context) {
    final songs = controller.songsForPlaylist(playlist);
    final coverSong = songs.isNotEmpty ? songs.first : null;

    return GestureDetector(
      onTap: () => Get.to(() => PlaylistDetailScreen(playlistId: playlist.id)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            if (coverSong == null)
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.queue_music_rounded,
                  color: PlaybackTheme.primary,
                ),
              )
            else
              SongArtwork(song: coverSong, size: 64, radius: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playlist.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: PlaybackTheme.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${playlist.songIds.length} songs',
                    style: const TextStyle(
                      color: PlaybackTheme.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: PlaybackTheme.primary,
            ),
          ],
        ),
      ),
    );
  }
}

class PlaylistDetailScreen extends GetView<SongsController> {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final playlist = controller.playlists.firstWhereOrNull(
        (p) => p.id == playlistId,
      );
      if (playlist == null) {
        return const Scaffold(body: Center(child: Text('Playlist not found')));
      }
      final songs = controller.songsForPlaylist(playlist);

      return Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
          child: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: Get.back,
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: PlaybackTheme.ink,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        playlist.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: PlaybackTheme.ink,
                        ),
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: PlaybackTheme.primary,
                      ),
                      onSelected: (value) {
                        if (value == 'rename') {
                          _renameDialog(playlist);
                        } else if (value == 'delete') {
                          controller.deletePlaylist(playlist.id);
                          Get.back();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: 'rename', child: Text('Rename')),
                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _PrimaryPillButton(
                        icon: Icons.play_arrow_rounded,
                        label: 'Play',
                        onTap: songs.isEmpty
                            ? null
                            : () => controller.openSong(
                                songs.first,
                                playlist: songs,
                                playlistTitle: playlist.name,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _PrimaryPillButton(
                        icon: Icons.add_rounded,
                        label: 'Add songs',
                        onTap: () => _addSongsSheet(playlist),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (songs.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'No songs in this playlist yet.',
                      style: TextStyle(
                        color: PlaybackTheme.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 200),
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      onReorder: (a, b) =>
                          controller.reorderPlaylistSongs(playlist.id, a, b),
                      itemCount: songs.length,
                      itemBuilder: (context, index) {
                        final song = songs[index];
                        return Container(
                          key: ValueKey('${playlist.id}_${song.id}'),
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            leading: SongArtwork(
                              song: song,
                              size: 52,
                              radius: 14,
                            ),
                            title: Text(
                              song.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: PlaybackTheme.ink,
                              ),
                            ),
                            subtitle: Text(
                              song.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: PlaybackTheme.muted,
                              ),
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.remove_circle_outline_rounded,
                                color: Color(0xFFE74C52),
                              ),
                              onPressed: () => controller
                                  .removeSongFromPlaylist(playlist.id, song.id),
                            ),
                            onTap: () => controller.openSong(
                              song,
                              playlist: songs,
                              playlistTitle: playlist.name,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      );
    });
  }

  void _renameDialog(PlaylistModel playlist) {
    final text = TextEditingController(text: playlist.name);
    Get.dialog(
      AlertDialog(
        title: const Text('Rename playlist'),
        content: TextField(
          controller: text,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Playlist name'),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = text.text.trim();
              if (name.isEmpty) return;
              controller.renamePlaylist(playlist.id, name);
              Get.back();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addSongsSheet(PlaylistModel playlist) {
    final TextEditingController searchController = TextEditingController();
    Get.bottomSheet(
      StatefulBuilder(
        builder: (context, setState) {
          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              child: Obx(() {
                final all = controller.allSongs;
                final query = searchController.text.trim().toLowerCase();
                final filtered = query.isEmpty
                    ? all
                    : all
                        .where((song) =>
                            song.title.toLowerCase().contains(query) ||
                            song.artist.toLowerCase().contains(query))
                        .toList();
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 12),
                    Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD6E1FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Add songs',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: PlaybackTheme.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: TextField(
                        controller: searchController,
                        onChanged: (value) => setState(() {}),
                        decoration: InputDecoration(
                          hintText: 'Search songs to add...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          filled: true,
                          fillColor: const Color(0xFFF4FFE8),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFD6E1FF),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: Color(0xFFD6E1FF),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: const BorderSide(
                              color: PlaybackTheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 360),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final song = filtered[index];
                          final already = playlist.songIds.contains(song.id);
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF4FFE8),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFFD6E1FF)),
                            ),
                            child: Row(
                              children: [
                                SongArtwork(song: song, size: 46, radius: 14),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        song.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                          color: PlaybackTheme.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        song.artist,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: PlaybackTheme.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                _PrimaryPillButton(
                                  icon: already
                                      ? Icons.check_rounded
                                      : Icons.add_rounded,
                                  label: already ? 'Added' : 'Add',
                                  onTap: already
                                      ? null
                                      : () => controller.addSongToPlaylist(
                                          playlist.id,
                                          song,
                                        ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              }),
            ),
          );
        },
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}

class _PrimaryPillButton extends StatelessWidget {
  const _PrimaryPillButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: enabled
            ? PlaybackTheme.primary
            : const Color(0xFFB9C6F2),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }
}
