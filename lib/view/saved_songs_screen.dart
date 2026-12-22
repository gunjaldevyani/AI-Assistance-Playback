import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';
import 'widgets/song_artwork.dart';

class SavedSongsScreen extends StatelessWidget {
  const SavedSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: Get.back,
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: PlaybackTheme.ink,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(
                        child: Text(
                          'Saved Songs',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: PlaybackTheme.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.75),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const TabBar(
                    indicatorColor: PlaybackTheme.primary,
                    labelColor: PlaybackTheme.primary,
                    unselectedLabelColor: Color(0xFF8897B8),
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                    unselectedLabelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    tabs: [
                      Tab(text: 'Library'),
                      Tab(text: 'Downloads'),
                    ],
                  ),
                ),
                Expanded(
                  child: Obx(() {
                    final controller = Get.find<SongsController>();
                    return TabBarView(
                      children: [
                        _SongsListView(
                          songs: controller.librarySongs,
                          emptyIcon: Icons.library_music_rounded,
                          emptyTitle: 'No songs in library',
                          emptySubtitle:
                              'Favorite or download songs to see them here',
                          itemBuilder: (song) => _LibrarySongTile(
                            song: song,
                            controller: controller,
                          ),
                        ),
                        _SongsListView(
                          songs: _downloadedSongs(controller),
                          emptyIcon: Icons.download_done_rounded,
                          emptyTitle: 'No downloads yet',
                          emptySubtitle: 'Download songs to listen offline',
                          itemBuilder: (song) => _DownloadSongTile(
                            song: song,
                            controller: controller,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<SongModel> _downloadedSongs(SongsController controller) {
    return controller.downloadedSongIds.map((id) {
      return controller.allSongs.firstWhere(
        (s) => s.id == id,
        orElse: () => SongModel(
          id: id,
          title: 'Unknown Song',
          artist: 'Unknown Artist',
          duration: '0:00',
          mood: 'Unknown',
          accentColorHex: 0xFF4268F6,
          album: 'Unknown',
          artworkUrl: '',
          previewUrl: '',
        ),
      );
    }).toList();
  }
}

class _SongsListView extends StatelessWidget {
  const _SongsListView({
    required this.songs,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.itemBuilder,
  });

  final List<SongModel> songs;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Widget Function(SongModel song) itemBuilder;

  @override
  Widget build(BuildContext context) {
    if (songs.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  emptyIcon,
                  size: 56,
                  color: const Color(0xFFD6DEFF),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                emptyTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: PlaybackTheme.muted,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                emptySubtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Color(0xFF8897B8)),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: songs.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: itemBuilder(songs[index]),
      ),
    );
  }
}

class _LibrarySongTile extends StatelessWidget {
  const _LibrarySongTile({required this.song, required this.controller});

  final SongModel song;
  final SongsController controller;

  @override
  Widget build(BuildContext context) {
    final isDownloaded = controller.downloadedSongIds.contains(song.id);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F3FF)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Stack(
          children: [
            SongArtwork(song: song, size: 52, radius: 14),
            if (isDownloaded)
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: PlaybackTheme.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    size: 12,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: PlaybackTheme.ink,
          ),
        ),
        subtitle: Text(
          '${song.artist} · ${song.album}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF66728F),
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: SizedBox(
          width: 92,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(
                  isDownloaded
                      ? Icons.download_done_rounded
                      : Icons.download_rounded,
                  color: isDownloaded
                      ? PlaybackTheme.primary
                      : const Color(0xFF8897B8),
                  size: 22,
                ),
                onPressed: () => controller.toggleDownload(song),
              ),
              IconButton(
                icon: Icon(
                  controller.isFavorite(song.id)
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: controller.isFavorite(song.id)
                      ? const Color(0xFFE74C52)
                      : const Color(0xFFD6DEFF),
                  size: 22,
                ),
                onPressed: () => controller.toggleFavorite(song),
              ),
            ],
          ),
        ),
        onTap: () => controller.openSong(
          song,
          playlist: controller.librarySongs,
          playlistTitle: 'Library',
        ),
      ),
    );
  }
}

class _DownloadSongTile extends StatelessWidget {
  const _DownloadSongTile({required this.song, required this.controller});

  final SongModel song;
  final SongsController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F3FF)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Stack(
          children: [
            SongArtwork(song: song, size: 52, radius: 14),
            Positioned(
              bottom: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: PlaybackTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.download_done_rounded,
                  size: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        title: Text(
          song.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: PlaybackTheme.ink,
          ),
        ),
        subtitle: Text(
          '${song.artist} · ${song.album}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF66728F),
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(
            Icons.delete_outline_rounded,
            color: Color(0xFFE74C52),
            size: 22,
          ),
          onPressed: () {
            controller.toggleDownload(song);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${song.title} removed from downloads'),
                backgroundColor: PlaybackTheme.primary,
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(
                  label: 'UNDO',
                  textColor: Colors.white,
                  onPressed: () => controller.toggleDownload(song),
                ),
              ),
            );
          },
        ),
        onTap: () {
          final allDownloads = controller.downloadedSongIds.map((id) {
            return controller.allSongs.firstWhere(
              (s) => s.id == id,
              orElse: () => SongModel(
                id: id,
                title: 'Unknown',
                artist: 'Unknown',
                duration: '0:00',
                mood: '',
                accentColorHex: 0xFF4268F6,
                album: '',
                artworkUrl: '',
                previewUrl: '',
              ),
            );
          }).toList();

          controller.openSong(
            song,
            playlist: allDownloads,
            playlistTitle: 'Downloads',
          );
        },
      ),
    );
  }
}
