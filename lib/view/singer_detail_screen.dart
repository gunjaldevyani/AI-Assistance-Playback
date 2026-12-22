import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';

class SingerDetailScreen extends GetView<SongsController> {
  const SingerDetailScreen({
    super.key,
    required this.singerName,
    required this.songs,
    required this.accentColor,
  });

  final String singerName;
  final List<SongModel> songs;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final initials = singerName
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join()
        .toUpperCase();

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(34),
                border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 18),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 92,
                          height: 92,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: Center(
                            child: Text(
                              initials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          singerName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Bollywood · Pop · Soul',
                          style: TextStyle(
                            color: Color(0xFFF3EFFF),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _StatColumn(
                              value:
                                  '${(songs.length * 7.1).toStringAsFixed(1)}M',
                              label: 'Listeners',
                            ),
                            _StatColumn(
                              value: '${songs.length * 18}',
                              label: 'Songs',
                            ),
                            _StatColumn(
                              value: '${(songs.length * 4.7).round()}',
                              label: 'Albums',
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            Expanded(
                              child: _ArtistButton(
                                label: 'Follow',
                                filled: true,
                                accent: accentColor,
                                onTap: () {
                                  if (songs.isNotEmpty) {
                                    controller.toggleFavorite(songs.first);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ArtistButton(
                                label: 'Share',
                                accent: accentColor,
                                onTap: () => Share.share(
                                  'Listening to $singerName on Playback.',
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _ArtistButton(
                                label: 'Play All',
                                accent: accentColor,
                                onTap: songs.isEmpty
                                    ? null
                                    : () => controller.openSong(
                                        songs.first,
                                        playlist: songs,
                                        playlistTitle: '$singerName Playlist',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Top Songs',
                    style: TextStyle(
                      color: PlaybackTheme.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      children: [
                        for (int index = 0; index < songs.length; index++) ...[
                          _TopSongRow(
                            index: index + 1,
                            song: songs[index],
                            onTap: () => controller.openSong(
                              songs[index],
                              playlist: songs,
                              playlistTitle: '$singerName Playlist',
                            ),
                          ),
                          if (index != songs.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  const _StatColumn({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 24,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFFF3EFFF),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ArtistButton extends StatelessWidget {
  const _ArtistButton({
    required this.label,
    required this.onTap,
    required this.accent,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onTap;
  final Color accent;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: filled ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: filled ? accent : Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _TopSongRow extends StatelessWidget {
  const _TopSongRow({
    required this.index,
    required this.song,
    required this.onTap,
  });

  final int index;
  final SongModel song;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$index',
              style: const TextStyle(
                color: Color(0xFF94A0C4),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(
            Icons.music_note_rounded,
            color: PlaybackTheme.secondary,
            size: 28,
          ),
          const SizedBox(width: 10),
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
                const SizedBox(height: 3),
                Text(
                  '${song.album} · ${(index * 142).toString()}M plays',
                  style: const TextStyle(
                    color: PlaybackTheme.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
