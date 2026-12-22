import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import '../theme/playback_theme.dart';
import 'edit_profile_screen.dart';
import 'favorite_songs_screen.dart';
import 'download_center_screen.dart';
import 'live_lyrics_screen.dart';
import 'live_radio_screen.dart';
import 'music_settings_screen.dart';
import 'podcasts_screen.dart';
import 'privacy_settings_screen.dart';
import 'premium_plans_screen.dart';
import 'saved_songs_screen.dart';
import 'widgets/song_artwork.dart';
import 'add_account_screen.dart';

class HomeScreen extends GetView<SongsController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF6FFE9), Color(0xFFE7FFC8), Color(0xFFD7F76B)],
        ),
      ),
      child: SafeArea(
        child: Obx(() {
          final SongModel? featuredSong = controller.featuredSong;
          final List<SongModel> categorySongs =
              controller.selectedCategorySongs;

          return RefreshIndicator(
            color: const Color(0xFF4565F2),
            onRefresh: controller.loadHomeData,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildTopBar(),
                const SizedBox(height: 24),
                if (controller.errorMessage.value.isNotEmpty)
                  _InfoBanner(message: controller.errorMessage.value),
                if (controller.errorMessage.value.isNotEmpty)
                  const SizedBox(height: 20),
                if (featuredSong != null)
                  _buildHeroCard(featuredSong)
                else
                  const SizedBox(
                    height: 240,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                const SizedBox(height: 28),
                _buildPremiumPreviewCard(),
                const SizedBox(height: 28),
                _buildSectionHeader(
                  'More for You',
                  'Lyrics, podcasts, radio, downloads, and studio controls',
                ),
                const SizedBox(height: 14),
                _buildFeatureGrid(),
                const SizedBox(height: 28),
                _buildSectionHeader(
                  'Categories',
                  'Trending, Bollywood, Romance, Acoustic',
                ),
                const SizedBox(height: 14),
                _buildCategoryTabs(),
                const SizedBox(height: 18),
                _buildHorizontalSongs(
                  title:
                      '${controller.categories[controller.selectedCategoryIndex.value]} List',
                  songs: categorySongs,
                  playlistTitle:
                      '${controller.categories[controller.selectedCategoryIndex.value]} List',
                ),
                const SizedBox(height: 28),
                _buildSectionHeader(
                  'Top Singers',
                  'Open detailed artist pages with their songs',
                ),
                const SizedBox(height: 14),
                _buildSingerRow(
                  'Arijit Singh',
                  controller.arijitSongs.length,
                  const Color(0xFF4565F2),
                ),
                const SizedBox(height: 12),
                _buildSingerRow(
                  'Darshan Raval',
                  controller.darshanSongs.length,
                  const Color(0xFF5C53CF),
                ),
                const SizedBox(height: 12),
                _buildSingerRow(
                  'Atif Aslam',
                  controller.atifSongs.length,
                  const Color(0xFF3178F6),
                ),
                const SizedBox(height: 12),
                _buildSingerRow(
                  'Shreya Ghoshal',
                  controller.shreyaSongs.length,
                  const Color(0xFF80DE4D),
                ),
                const SizedBox(height: 12),
                _buildSingerRow(
                  'Armaan Malik',
                  controller.armaanSongs.length,
                  const Color(0xFF4565F2),
                ),
                const SizedBox(height: 28),
                _buildHorizontalSongs(
                  title: 'Trending Songs',
                  songs: controller.trendingSongs,
                  playlistTitle: 'Trending Songs',
                ),
                const SizedBox(height: 24),
                _buildHorizontalSongs(
                  title: 'Bollywood Songs',
                  songs: controller.bollywoodSongs,
                  playlistTitle: 'Bollywood Songs',
                ),
                const SizedBox(height: 24),
                _buildHorizontalSongs(
                  title: 'Romance Songs',
                  songs: controller.romanceSongs,
                  playlistTitle: 'Romance Songs',
                ),
                const SizedBox(height: 24),
                _buildHorizontalSongs(
                  title: 'Acoustic Songs',
                  songs: controller.acousticSongs,
                  playlistTitle: 'Acoustic Songs',
                ),
                const SizedBox(height: 24),
                _buildSectionHeader(
                  'Now in Playback',
                  'Live album covers for every song card',
                ),
                const SizedBox(height: 14),
                ListView.separated(
                  itemCount: controller.trendingSongs.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    final song = controller.trendingSongs[index];
                    return _buildSongTile(
                      song: song,
                      highlight: featuredSong?.id == song.id,
                      playlist: controller.trendingSongs.toList(),
                      playlistTitle: 'Trending Songs',
                    );
                  },
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        GestureDetector(
          onTap: _openSideMenu,
          child: Obx(() {
            final hasImage = controller.profileImagePath.value.isNotEmpty;
            final file = File(controller.profileImagePath.value);
            final showImage = hasImage && file.existsSync();
            return showImage
                ? ClipOval(
                    child: Image.file(
                      file,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                    ),
                  )
                : Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF4565F2), Color(0xFF5B54CC)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        controller.profileDisplayName.value.isNotEmpty
                            ? controller.profileDisplayName.value[0].toUpperCase()
                            : 'D',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  );
          }),
        ),
        const Spacer(),
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.76),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            onPressed: controller.openSearchTab,
            padding: EdgeInsets.zero,
            iconSize: 24,
            constraints: const BoxConstraints.tightFor(width: 46, height: 46),
            icon: const Icon(Icons.search_rounded, color: Color(0xFF4056E8)),
          ),
        ),
      ],
    );
  }

  void _openSideMenu() {
    showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: const BoxDecoration(
          color: Color(0xFFF4FFE8),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          child: Column(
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
              const SizedBox(height: 20),
              _buildProfileHeader(),
              const SizedBox(height: 18),
              _buildMenuItem(
                icon: Icons.person_add_rounded,
                title: 'Add Account',
                onTap: () {
                  Get.back();
                  Get.to(
                    () => const AddAccountScreen(),
                    routeName: '/AddAccountScreen',
                  );
                },
              ),
              _buildMenuItem(
                icon: Icons.history_rounded,
                title: 'Recents',
                onTap: () {
                  Get.back();
                },
              ),
              _buildMenuItem(
                icon: Icons.notifications_active_rounded,
                title: 'Your Updates',
                onTap: () {
                  Get.back();
                },
              ),
              _buildMenuItem(
                icon: Icons.settings_rounded,
                title: 'Settings',
                onTap: () {
                  Get.back();
                },
              ),
              _buildMenuItem(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy',
                onTap: () {
                  Get.back();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD6E1FF)),
      ),
      child: Row(
        children: [
          Obx(() {
            final hasImage = controller.profileImagePath.value.isNotEmpty;
            final file = File(controller.profileImagePath.value);
            final showImage = hasImage && file.existsSync();
            return showImage
                ? ClipOval(
                    child: Image.file(
                      file,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  )
                : Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF4565F2), Color(0xFF5B54CC)],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        controller.profileDisplayName.value.isNotEmpty
                            ? controller.profileDisplayName.value[0].toUpperCase()
                            : 'D',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  );
          }),
          const SizedBox(width: 14),
          Expanded(
            child: Obx(() {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    controller.profileDisplayName.value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1D276E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'View your profile',
                    style: TextStyle(
                      fontSize: 12,
                      color: const Color(0xFF61709A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF4565F2).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 22, color: const Color(0xFF4565F2)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF23308A),
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8897B8)),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF4565F2).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, size: 24, color: const Color(0xFF4565F2)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF23308A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF61709A),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF8897B8)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroCard(SongModel song) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4763F3), Color(0xFF5B54CC)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x334763F3),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF89E050),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  controller.categories[controller.selectedCategoryIndex.value],
                  style: const TextStyle(
                    color: Color(0xFF1B2371),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              SizedBox(
                width: 66,
                height: 66,
                child: SongArtwork(song: song, size: 66, radius: 22),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            song.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${song.artist} - ${song.mood}',
            style: const TextStyle(fontSize: 15, color: Color(0xFFE6EBFF)),
          ),
          const SizedBox(height: 4),
          Text(
            song.album,
            style: const TextStyle(fontSize: 13, color: Color(0xFFD6DEFF)),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: controller.playFeaturedTrack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF89E050),
                    foregroundColor: const Color(0xFF1F2870),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Play now',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: IconButton(
                  onPressed: () => controller.toggleFavorite(song),
                  icon: Icon(
                    controller.isFavorite(song.id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1D276E),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFF61709B),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildPremiumPreviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4763F3), Color(0xFF5B54CC)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x334763F3),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF89E050),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Text(
                  'Premium',
                  style: TextStyle(
                    color: Color(0xFF1D276E),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.workspace_premium_rounded,
                  color: Color(0xFFEAF7FF),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Upgrade your music experience',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'See the new premium plan UI with the same Playback logo colors and button style.',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFFDDE6FF),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Get.to(
                () => const PremiumPlansScreen(),
                routeName: '/PremiumPlans',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF89E050),
                foregroundColor: const Color(0xFF1F2870),
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Text(
                'View Plans',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: controller.categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final bool isSelected =
              controller.selectedCategoryIndex.value == index;
          return GestureDetector(
            onTap: () => controller.selectCategory(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF4056E8) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF4056E8)
                      : const Color(0xFFCED8FF),
                ),
              ),
              child: Text(
                controller.categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF42507B),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeatureGrid() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _FeatureCard(
                title: 'Live Lyrics',
                icon: Icons.lyrics_rounded,
                accent: const Color(0xFF16193F),
                onTap: () => Get.to(
                  () => const LiveLyricsScreen(),
                  routeName: '/LiveLyrics',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FeatureCard(
                title: 'Podcasts',
                icon: Icons.podcasts_rounded,
                accent: const Color(0xFF4565F2),
                onTap: () => Get.to(
                  () => const PodcastsScreen(),
                  routeName: '/Podcasts',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _FeatureCard(
                title: 'Live Radio',
                icon: Icons.radio_rounded,
                accent: const Color(0xFF5C53CF),
                onTap: () => Get.to(
                  () => const LiveRadioScreen(),
                  routeName: '/LiveRadio',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FeatureCard(
                title: 'Downloads',
                icon: Icons.download_done_rounded,
                accent: const Color(0xFF89E050),
                onTap: () => Get.to(
                  () => const DownloadCenterScreen(),
                  routeName: '/DownloadCenter',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildSingerRow(String singer, int count, Color accent) {
    return GestureDetector(
      onTap: () => controller.openSingerDetail(singer),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, const Color(0xFF89E050)],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.mic_rounded, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    singer,
                    style: const TextStyle(
                      color: Color(0xFF1D276E),
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$count songs with artist profile',
                    style: const TextStyle(
                      color: Color(0xFF60709A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: accent, size: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalSongs({
    required String title,
    required List<SongModel> songs,
    required String playlistTitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1D276E),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: songs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final song = songs[index];
              return GestureDetector(
                onTap: () => controller.openSong(
                  song,
                  playlist: songs,
                  playlistTitle: playlistTitle,
                ),
                child: Container(
                  width: 152,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SongArtwork(song: song, size: 124, radius: 20),
                      const SizedBox(height: 12),
                      Text(
                        song.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF1D276E),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        song.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF60709A),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSongTile({
    required SongModel song,
    required bool highlight,
    required List<SongModel> playlist,
    required String playlistTitle,
  }) {
    return GestureDetector(
      onTap: () => controller.openSong(
        song,
        playlist: playlist,
        playlistTitle: playlistTitle,
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.88),
          borderRadius: BorderRadius.circular(24),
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
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                      color: Color(0xFF1D276E),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${song.artist} - ${song.album}',
                    style: const TextStyle(
                      color: Color(0xFF66728F),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Icon(
                  highlight
                      ? Icons.play_circle_fill_rounded
                      : Icons.play_arrow_rounded,
                  color: highlight
                      ? const Color(0xFF4056E8)
                      : Color(song.accentColorHex),
                  size: highlight ? 30 : 24,
                ),
                const SizedBox(height: 6),
                Text(
                  song.duration,
                  style: const TextStyle(
                    color: Color(0xFF66728F),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.86),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFD6E1FF)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_tethering_error_rounded,
            color: Color(0xFF4565F2),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFF526084),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accent),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1D276E),
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WideFeatureCard extends StatelessWidget {
  const _WideFeatureCard({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF16193F), Color(0xFF2E356A)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFFD5DBFF),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: PlaybackTheme.accent,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.tune_rounded, color: PlaybackTheme.ink),
            ),
          ],
        ),
      ),
    );
  }
}
