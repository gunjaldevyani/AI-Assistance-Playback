import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';
import 'widgets/song_artwork.dart';

class DownloadCenterScreen extends GetView<SongsController> {
  const DownloadCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              ),
              child: Obx(() {
                final songs = controller.downloadedSongIds
                    .map((id) => controller.allSongs.where((s) => s.id == id))
                    .where((items) => items.isNotEmpty)
                    .map((items) => items.first)
                    .toList();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Downloads',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: PlaybackTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Used ${controller.totalDownloadedMb.toStringAsFixed(0)} MB of 2 GB',
                      style: const TextStyle(
                        color: PlaybackTheme.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: (controller.totalDownloadedMb / 2048).clamp(
                          0.0,
                          1.0,
                        ),
                        minHeight: 5,
                        backgroundColor: const Color(0xFFE8EDFF),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          PlaybackTheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Expanded(
                      child: songs.isEmpty
                          ? const Center(
                              child: Text(
                                'Download songs from the player to see them here.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: PlaybackTheme.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : ListView.separated(
                              itemCount: songs.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final song = songs[index];
                                final progress =
                                    controller.downloadProgress[song.id] ?? 1.0;
                                return _DownloadTile(
                                  song: song,
                                  progress: progress,
                                );
                              },
                            ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _DownloadTile extends GetView<SongsController> {
  const _DownloadTile({required this.song, required this.progress});

  final SongModel song;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final size = controller.estimateDownloadSizeMb(song);
    final downloading = progress < 1.0;

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => controller.openSong(
        song,
        playlist: controller.librarySongs,
        playlistTitle: 'Downloads',
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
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
                    style: const TextStyle(
                      color: PlaybackTheme.ink,
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    downloading
                        ? 'Downloading... ${(progress * 100).round()}%'
                        : '${song.artist} · ${controller.audioQuality.value}kbps',
                    style: const TextStyle(
                      color: PlaybackTheme.muted,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${size.toStringAsFixed(1)} MB',
              style: const TextStyle(
                color: PlaybackTheme.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
