import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';

import '../controllers/songs_controllers.dart';
import '../models/song_models.dart';
import 'edit_profile_screen.dart';
import 'home_screen.dart';
import 'search_screen.dart';
import 'widgets/mini_player_bar.dart';
import 'widgets/song_artwork.dart';
import 'widgets/lock_screen_player_widget.dart';
import 'playlists_screen.dart';
import 'music_settings_screen.dart';
import 'privacy_settings_screen.dart';

class AppShell extends GetView<SongsController> {
  const AppShell({super.key});

  @override
  Widget build(BuildContext context) {
    final songsController = Get.find<SongsController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      LockScreenPlayerWidget.show(context);
    });

    return Obx(() {
      final bool isPlaying = songsController.isPlaying.value;
      final bool hasSong = songsController.currentSong.value != null;

      if (isPlaying && hasSong) {
        LockScreenPlayerWidget.show(context);
      }

      return Scaffold(
        body: IndexedStack(
          index: controller.bottomNavIndex.value,
          children: [
            const HomeScreen(),
            const SearchScreen(),
            const FavoritesScreen(),
            const LibraryScreen(),
          ],
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayerBar(),
            Container(
              decoration: const BoxDecoration(
                color: Color(0xFFF6FFE8),
                border: Border(top: BorderSide(color: Color(0xFFD8E8B6))),
              ),
              child: BottomNavigationBar(
                currentIndex: controller.bottomNavIndex.value,
                onTap: controller.changeTab,
                selectedItemColor: Color(0xFF4565F2),
                unselectedItemColor: Color(0xFF6B7899),
                type: BottomNavigationBarType.fixed,
                backgroundColor: Color(0xFFF6FFE8),
                items: [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.search_rounded),
                    label: 'Search',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.favorite_rounded),
                    label: 'Favorites',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.library_music_rounded),
                    label: 'Library',
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class FavoritesScreen extends GetView<SongsController> {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final songs = controller.favoriteSongs;
      return _CollectionScaffold(
        title: 'Favorites',
        subtitle: 'Songs you loved in Playback',
        songs: songs,
        emptyMessage: 'No favorites yet. Tap the heart on any song.',
        playlistTitle: 'Favorite Songs',
      );
    });
  }
}

class LibraryScreen extends GetView<SongsController> {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final songs = controller.librarySongs;
      final favorites = controller.favoriteSongs;
      final recents = controller.recentlyPlayedSongs;

      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF6FFE9), Color(0xFFE7FFC8), Color(0xFFD7F76B)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Your Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1D276E),
                      ),
                    ),
                  ),
                  _TopActionButton(
                    icon: Icons.search_rounded,
                    onTap: controller.openSearchTab,
                  ),
                  const SizedBox(width: 10),
                  _CreateMenuButton(),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Stack(
                          children: [
                            Obx(() {
                              final controller = Get.find<SongsController>();
                              if (controller
                                  .profileImagePath
                                  .value
                                  .isNotEmpty) {
                                final file = File(
                                  controller.profileImagePath.value,
                                );
                                if (file.existsSync()) {
                                  return ClipOval(
                                    child: Image.file(
                                      file,
                                      width: 72,
                                      height: 72,
                                      fit: BoxFit.cover,
                                    ),
                                  );
                                }
                              }
                              return Container(
                                width: 72,
                                height: 72,
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Color(0xFF4565F2),
                                      Color(0xFF5B54CC),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Obx(() {
                                    final name = controller.profileDisplayName.value;
                                    return Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'D',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 28,
                                      ),
                                    );
                                  }),
                                ),
                              );
                            }),
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () => controller.pickProfileImage(),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Obx(
                            () => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.profileDisplayName.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF1D276E),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 20,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  controller.profileEmail.value.isNotEmpty
                                      ? controller.profileEmail.value
                                      : 'Your personal music space in Playback.',
                                  style: const TextStyle(
                                    color: Color(0xFF60709A),
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    InkWell(
                                      onTap: () => Get.to(
                                        () => const EditProfileScreen(),
                                        routeName: '/EditProfile',
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: _buildSocialChip(
                                        icon: Icons.camera_alt_rounded,
                                        label: controller.instagramId.value,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    InkWell(
                                      onTap: () => Get.to(
                                        () => const EditProfileScreen(),
                                        routeName: '/EditProfile',
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: _buildSocialChip(
                                        icon: Icons.chat_bubble_outline_rounded,
                                        label: controller.snapId.value,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Get.to(
                          () => const EditProfileScreen(),
                          routeName: '/EditProfile',
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4565F2),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text(
                          'Edit Profile',
                          style: TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 24) / 3;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _ProfileStatCard(
                          title: 'Favorites',
                          value: '${favorites.length}',
                          icon: Icons.favorite_rounded,
                          accent: const Color(0xFF5C53CF),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ProfileStatCard(
                          title: 'Saved',
                          value: '${songs.length}',
                          icon: Icons.download_done_rounded,
                          accent: const Color(0xFF89E050),
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _ProfileStatCard(
                          title: 'Recent',
                          value: '${recents.length}',
                          icon: Icons.history_rounded,
                          accent: const Color(0xFF4565F2),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              _ProfileListSection(
                title: 'Favorite Songs',
                subtitle: 'Your liked music collection',
                songs: favorites,
                playlistTitle: 'Favorite Songs',
                actionLabel: 'Add More',
                onActionTap: controller.openSearchTab,
              ),
              const SizedBox(height: 20),
              _ProfileListSection(
                title: 'Saved Songs',
                subtitle: 'Tracks marked for your library',
                songs: songs,
                playlistTitle: 'Saved Songs',
                actionLabel: 'Add More',
                onActionTap: controller.openSearchTab,
              ),
              const SizedBox(height: 20),
              _ProfileListSection(
                title: 'Recently Played',
                subtitle: 'Quick return to your last sessions',
                songs: recents,
                playlistTitle: 'Recently Played',
                actionLabel: 'View All',
                onActionTap: () => _showInfo(
                  'Recently Played',
                  'This list updates automatically when you open a song.',
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Profile Settings',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1D276E),
                ),
              ),
              const SizedBox(height: 12),
              _ProfileOptionTile(
                icon: Icons.person_rounded,
                title: 'Account',
                subtitle: 'Name, photo, and profile controls',
                onTap: () => Get.to(
                  () => const EditProfileScreen(),
                  routeName: '/EditProfile',
                ),
              ),
              const SizedBox(height: 12),
              _ProfileOptionTile(
                icon: Icons.notifications_active_rounded,
                title: 'Notifications',
                subtitle: 'Release alerts and activity updates',
                onTap: () => Get.to(
                  () => const PrivacySettingsScreen(),
                  routeName: '/PrivacySettings',
                ),
              ),
              const SizedBox(height: 12),
              _ProfileOptionTile(
                icon: Icons.graphic_eq_rounded,
                title: 'Music Settings',
                subtitle:
                    'Crossfade, autoplay, sleep timer, and streaming quality',
                onTap: () => Get.to(
                  () => const MusicSettingsScreen(),
                  routeName: '/MusicSettings',
                ),
              ),
              const SizedBox(height: 12),
              _ProfileOptionTile(
                icon: Icons.privacy_tip_rounded,
                title: 'Privacy',
                subtitle: 'Control visibility and listening activity',
                onTap: () => _showInfo(
                  'Privacy',
                  'Privacy options can be managed here.',
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Add More',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1D276E),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAddCard(
                      title: 'Artist',
                      icon: Icons.mic_rounded,
                      onTap: () => controller.openSearchTab(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAddCard(
                      title: 'Podcast',
                      icon: Icons.podcasts_rounded,
                      onTap: () => _showInfo(
                        'Add Podcast',
                        'Podcast support can be connected here.',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAddCard(
                      title: 'Events',
                      icon: Icons.event_rounded,
                      onTap: () => _showInfo(
                        'Add Event',
                        'Music events can be added here.',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAddCard(
                      title: 'Venues',
                      icon: Icons.location_city_rounded,
                      onTap: () => _showInfo(
                        'Add Venue',
                        'Venue tracking can be connected here.',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
            ],
          ),
        ),
      );
    });
  }

  void _showInfo(String title, String message) {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Wrap(
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1D276E),
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              message,
              style: const TextStyle(
                color: Color(0xFF60709A),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD6E1FF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF4565F2)),
          const SizedBox(width: 4),
          Text(
            label.isEmpty ? 'Add ID' : label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: label.isEmpty
                  ? const Color(0xFF8897B8)
                  : const Color(0xFF1D276E),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionScaffold extends GetView<SongsController> {
  const _CollectionScaffold({
    required this.title,
    required this.subtitle,
    required this.songs,
    required this.emptyMessage,
    required this.playlistTitle,
  });

  final String title;
  final String subtitle;
  final List<SongModel> songs;
  final String emptyMessage;
  final String playlistTitle;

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
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1D276E),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF5B6B91),
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 20),
            if (songs.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.88),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Text(
                  emptyMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF5B6B91),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else
              ListView.separated(
                itemCount: songs.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final song = songs[index];
                  return GestureDetector(
                    onTap: () => controller.openSong(
                      song,
                      playlist: songs,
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
                          SongArtwork(song: song, size: 54, radius: 18),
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
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${song.artist} - ${song.album}',
                                  style: const TextStyle(
                                    color: Color(0xFF60709A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            song.duration,
                            style: const TextStyle(
                              color: Color(0xFF60709A),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ProfileListSection extends StatelessWidget {
  const _ProfileListSection({
    required this.title,
    required this.subtitle,
    required this.songs,
    required this.playlistTitle,
    required this.actionLabel,
    required this.onActionTap,
  });

  final String title;
  final String subtitle;
  final List<SongModel> songs;
  final String playlistTitle;
  final String actionLabel;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF1D276E),
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF60709A),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton.icon(
                onPressed: onActionTap,
                icon: const Icon(Icons.add_rounded),
                label: Text(actionLabel),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (songs.isEmpty)
            const Text(
              'Nothing here yet. Start adding songs from search or home.',
              style: TextStyle(
                color: Color(0xFF60709A),
                fontWeight: FontWeight.w500,
              ),
            )
          else
            ListView.separated(
              itemCount: songs.length > 3 ? 3 : songs.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final song = songs[index];
                return _ProfileSongTile(
                  song: song,
                  playlist: songs,
                  playlistTitle: playlistTitle,
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ProfileSongTile extends GetView<SongsController> {
  const _ProfileSongTile({
    required this.song,
    required this.playlist,
    required this.playlistTitle,
  });

  final SongModel song;
  final List<SongModel> playlist;
  final String playlistTitle;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.openSong(
        song,
        playlist: playlist,
        playlistTitle: playlistTitle,
      ),
      child: Row(
        children: [
          SongArtwork(song: song, size: 50, radius: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  style: const TextStyle(
                    color: Color(0xFF1D276E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${song.artist} - ${song.album}',
                  style: const TextStyle(
                    color: Color(0xFF60709A),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            song.duration,
            style: const TextStyle(
              color: Color(0xFF60709A),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStatCard extends StatelessWidget {
  const _ProfileStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Icon(icon, color: accent, size: 28),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1D276E),
              fontWeight: FontWeight.w900,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF60709A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOptionTile extends StatelessWidget {
  const _ProfileOptionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xFF4565F2)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF1D276E),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: Color(0xFF60709A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Color(0xFF4565F2)),
          ],
        ),
      ),
    );
  }
}

class _QuickAddCard extends StatelessWidget {
  const _QuickAddCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xFF4565F2)),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1D276E),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Icon(Icons.add_circle_rounded, color: Color(0xFF89E050)),
          ],
        ),
      ),
    );
  }
}

class _TopActionButton extends StatelessWidget {
  const _TopActionButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.84),
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        iconSize: 24,
        constraints: const BoxConstraints.tightFor(width: 46, height: 46),
        icon: Icon(icon, color: const Color(0xFF4565F2)),
      ),
    );
  }
}

class _CreateMenuButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.84),
        shape: BoxShape.circle,
      ),
      child: PopupMenuButton<String>(
        padding: EdgeInsets.zero,
        iconSize: 24,
        constraints: const BoxConstraints.tightFor(width: 46, height: 46),
        icon: const Icon(Icons.add_rounded, color: Color(0xFF4565F2)),
        onSelected: (value) {
          final String label = switch (value) {
            'playlist' => 'Playlist',
            'collab' => 'Collaboration Playlist',
            'blend' => 'Blend',
            _ => 'Folder',
          };
          if (value == 'playlist') {
            Get.to(() => const PlaylistsScreen());
            return;
          }
          Get.bottomSheet(
            Container(
              padding: const EdgeInsets.all(22),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Text(
                '$label creation flow can be connected here.',
                style: const TextStyle(
                  color: Color(0xFF60709A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'playlist', child: Text('Playlist')),
          PopupMenuItem(value: 'collab', child: Text('Collaboration Playlist')),
          PopupMenuItem(value: 'blend', child: Text('Blend')),
          PopupMenuItem(value: 'folder', child: Text('Folder')),
        ],
      ),
    );
  }
}
