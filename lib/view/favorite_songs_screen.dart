import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import 'widgets/song_artwork.dart';

class FavoriteSongsScreen extends StatelessWidget {
  const FavoriteSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FFE8),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4FFE8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF23308A)),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Favorite Songs',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF23308A),
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.select_all_rounded, color: Color(0xFF4056E8)),
            onPressed: () {},
          ),
        ],
      ),
      body: Obx(() {
        final controller = Get.find<SongsController>();
        final List<SongModel> favorites = controller.favoriteSongs;

        if (favorites.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          itemCount: favorites.length,
          itemBuilder: (context, index) {
            final SongModel song = favorites[index];
            return _buildSongCard(song, controller, index);
          },
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.favorite_border_rounded, size: 64, color: const Color(0xFFD6DEFF)),
          ),
          const SizedBox(height: 24),
          const Text(
            'No favorite songs yet',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF60709A),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the heart on any song to add it to your favorites',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF8897B8),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSongCard(SongModel song, SongsController controller, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF0F3FF).withOpacity(0.8)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: SongArtwork(song: song, size: 52, radius: 14),
        title: Text(
          song.title,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            color: Color(0xFF1D276E),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${song.artist} · ${song.album}',
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF66728F),
            fontWeight: FontWeight.w500,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              song.duration,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF8897B8),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 10),
            IconButton(
              icon: Icon(
                controller.isFavorite(song.id)
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                color: controller.isFavorite(song.id) ? const Color(0xFFE74C52) : const Color(0xFFD6DEFF),
                size: 22,
              ),
              onPressed: () => controller.toggleFavorite(song),
            ),
          ],
        ),
        onTap: () => controller.openSong(
          song,
          playlist: controller.favoriteSongs,
          playlistTitle: 'Favorite Songs',
        ),
      ),
    );
  }
}