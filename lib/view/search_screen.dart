import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import 'widgets/song_artwork.dart';

class SearchScreen extends GetView<SongsController> {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF5FFE8), Color(0xFFE9FFC6), Color(0xFFD7F76B)],
        ),
      ),
      child: SafeArea(
        child: Obx(
          () => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.88),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: TextField(
                    onChanged: controller.scheduleSearch,
                    onSubmitted: controller.searchMusic,
                    decoration: const InputDecoration(
                      hintText: 'Search artists, albums, songs',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: Color(0xFF4565F2),
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  children: [
                    const Text(
                      'Search',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1D276E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Find artists, albums, and start playback instantly.',
                      style: TextStyle(
                        color: Color(0xFF5B6B91),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _QuickSearchChip(
                          label: 'Darshan Raval',
                          onTap: () => controller.searchMusic('Darshan Raval'),
                        ),
                        _QuickSearchChip(
                          label: 'Arijit Singh',
                          onTap: () => controller.searchMusic('Arijit Singh'),
                        ),
                        _QuickSearchChip(
                          label: 'Bollywood Hits',
                          onTap: () => controller.searchMusic('bollywood hits'),
                        ),
                        _QuickSearchChip(
                          label: 'Acoustic',
                          onTap: () => controller.searchMusic('acoustic songs'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (controller.isSearching.value)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (controller.searchResults.isEmpty)
                      _EmptySearchState(message: controller.searchMessage.value)
                    else
                      ListView.separated(
                        itemCount: controller.searchResults.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final SongModel song = controller.searchResults[index];
                          return _SearchSongTile(song: song);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchSongTile extends GetView<SongsController> {
  const _SearchSongTile({required this.song});

  final SongModel song;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.openSong(
        song,
        playlist: controller.searchResults.toList(),
        playlistTitle: 'Search Results',
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            SongArtwork(song: song, size: 56, radius: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: const TextStyle(
                      color: Color(0xFF1D276E),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${song.artist} - ${song.album}',
                    style: const TextStyle(
                      color: Color(0xFF61709B),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              song.duration,
              style: const TextStyle(
                color: Color(0xFF61709B),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickSearchChip extends StatelessWidget {
  const _QuickSearchChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.88),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFD2DCF8)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF4056E8),
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptySearchState extends StatelessWidget {
  const _EmptySearchState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.86),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.manage_search_rounded,
            size: 44,
            color: Color(0xFF4565F2),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF5B6B91),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
