import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';
import 'live_lyrics_screen.dart';
import 'music_settings_screen.dart';
import 'widgets/song_artwork.dart';

class PlayerScreen extends GetView<SongsController> {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: Obx(() {
            final SongModel? song = controller.currentSong.value;
            if (song == null) {
              return const Center(child: CircularProgressIndicator());
            }

            final double maxSeconds = controller.totalDuration.value.inSeconds
                .clamp(1, 3600)
                .toDouble();
            final double currentSeconds = controller
                .currentPosition
                .value
                .inSeconds
                .clamp(0, maxSeconds.toInt())
                .toDouble();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                    decoration: BoxDecoration(
                      color: PlaybackTheme.primary,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x334565F2),
                          blurRadius: 28,
                          offset: Offset(0, 16),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _PlayerTopIcon(
                              icon: Icons.arrow_back_ios_new_rounded,
                              onTap: Get.back,
                            ),
                            const Expanded(
                              child: Text(
                                'Now Playing',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Color(0xFFDDE5FF),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            _PlayerTopIcon(
                              icon: Icons.share_rounded,
                              onTap: () => _shareSong(song),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _PlayerArtwork(song: song),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            song.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '${song.artist} - ${song.album}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFFD1D9FF),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: PlaybackTheme.accent,
                            inactiveTrackColor: const Color(0xFF8FA2FF),
                            thumbColor: Colors.white,
                            overlayColor: const Color(0x33FFFFFF),
                            trackHeight: 4,
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 6,
                            ),
                          ),
                          child: Slider(
                            value: currentSeconds,
                            max: maxSeconds,
                            onChanged: controller.seekTo,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              controller.formatPosition(
                                controller.currentPosition.value,
                              ),
                              style: const TextStyle(
                                color: Color(0xFFD1D9FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              controller.formatPosition(
                                controller.totalDuration.value,
                              ),
                              style: const TextStyle(
                                color: Color(0xFFD1D9FF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _ControlButton(
                              icon: Icons.skip_previous_rounded,
                              onTap: controller.playPrevious,
                            ),
                            const SizedBox(width: 22),
                            GestureDetector(
                              onTap: controller.togglePlayback,
                              child: Container(
                                width: 78,
                                height: 78,
                                decoration: const BoxDecoration(
                                  color: PlaybackTheme.accent,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  controller.isPlaying.value
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 38,
                                  color: PlaybackTheme.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 22),
                            _ControlButton(
                              icon: Icons.skip_next_rounded,
                              onTap: controller.playNext,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _BottomAction(
                                icon: Icons.lyrics_rounded,
                                label: 'Lyrics',
                                onTap: _showLyrics,
                              ),
                              _BottomAction(
                                icon: Icons.queue_music_rounded,
                                label: 'Queue',
                                onTap: _openQueueSheet,
                              ),
                              _BottomAction(
                                icon: Icons.nightlight_round,
                                label: 'Sleep',
                                onTap: () => Get.to(
                                   () => const MusicSettingsScreen(),
                                   routeName: '/MusicSettings',
                                ),
                              ),
                              _BottomAction(
                                icon: Icons.download_rounded,
                                label: controller.isDownloaded(song.id)
                                    ? 'Saved'
                                    : 'Download',
                                onTap: () => controller.toggleDownload(song),
                                active: controller.isDownloaded(song.id),
                              ),
                              _BottomAction(
                                icon: Icons.favorite_rounded,
                                label: 'Like',
                                onTap: () => controller.toggleFavorite(song),
                                active: controller.isFavorite(song.id),
                              ),
                            ],
                          ),
                        ),
                        if (song.previewUrl.isEmpty) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Preview is unavailable for this track right now.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Color(0xFFE6EBFF),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  void _openQueueSheet() {
    Get.bottomSheet(
      Container(
        decoration: const BoxDecoration(
          color: Color(0xFFF4FFE8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Obx(() {
            final queue = controller.currentPlaylist.toList();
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
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Queue',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: PlaybackTheme.ink,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: controller.clearQueue,
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
                if (queue.isEmpty)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Text(
                      'Queue is empty. Play a song to build your Up Next list.',
                      style: TextStyle(
                        color: PlaybackTheme.muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: ReorderableListView.builder(
                      shrinkWrap: true,
                      onReorder: controller.reorderQueue,
                      itemCount: queue.length,
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      itemBuilder: (context, index) {
                        final item = queue[index];
                        final isActive = index == controller.currentIndex.value;
                        return Container(
                          key: ValueKey(item.id),
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFFEBF0FF)
                                : Colors.white.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isActive
                                  ? PlaybackTheme.primary
                                  : const Color(0xFFD5DEF7),
                            ),
                          ),
                          child: Row(
                            children: [
                              SongArtwork(song: item, size: 46, radius: 14),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: PlaybackTheme.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.artist,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: PlaybackTheme.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                item.duration,
                                style: const TextStyle(
                                  color: PlaybackTheme.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.drag_handle_rounded,
                                color: Color(0xFF8897B8),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 8),
              ],
            );
          }),
        ),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  Future<void> _shareSong(SongModel song) async {
    final title = song.title.trim().isEmpty ? 'Song' : song.title.trim();
    final artist = song.artist.trim().isEmpty
        ? 'Unknown artist'
        : song.artist.trim();
    final text =
        'Listening to "$title" by $artist on Playback Music.\nDownload Playback Music: https://play.google.com/store/apps/details?id=music.app';
    await Share.share(text);
  }

  void _showLyrics() {
    Get.to(() => const LiveLyricsScreen(), routeName: '/LiveLyrics');
  }
}

class _PlayerArtwork extends StatelessWidget {
  const _PlayerArtwork({required this.song});

  final SongModel song;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: const Color(0xFF5E73B9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SongArtwork(
              song: song,
              size: 280,
              radius: 22,
              useLargeArtwork: true,
            ),
            Container(color: const Color(0xAA5E73B9)),
            const Center(
              child: Icon(
                Icons.music_note_rounded,
                size: 88,
                color: Color(0x778A5BB9),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerTopIcon extends StatelessWidget {
  const _PlayerTopIcon({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: SizedBox(
        width: 36,
        height: 36,
        child: Icon(icon, color: Colors.white, size: 18),
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  const _ControlButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 28),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: active ? PlaybackTheme.accent : const Color(0xFFD7DEFF),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: active ? PlaybackTheme.accent : const Color(0xFFD7DEFF),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
