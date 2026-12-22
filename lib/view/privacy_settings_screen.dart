import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/songs_controllers.dart';

class PrivacySettingsScreen extends GetView<SongsController> {
  const PrivacySettingsScreen({super.key});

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
          'Privacy Settings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: Color(0xFF23308A),
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
              const SizedBox(height: 16),
              _buildPrivacySection(
                title: 'Control Visibility',
                icon: Icons.visibility_rounded,
                children: [
                  _buildSwitchTile(
                    title: 'Show Profile to Others',
                    subtitle: 'Allow other users to view your profile',
                    value: false,
                    icon: Icons.person_outline_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Show Listening Activity',
                    subtitle: 'Let others see what you\'re playing',
                    value: false,
                    icon: Icons.graphic_eq_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Show Recently Played',
                    subtitle: 'Allow others to see your recent activity',
                    value: false,
                    icon: Icons.history_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Show Favorite Songs',
                    subtitle: 'Make your favorites public',
                    value: false,
                    icon: Icons.favorite_rounded,
                    onChanged: (v) {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildPrivacySection(
                title: 'Listening Activity',
                icon: Icons.person_outline_rounded,
                children: [
                  _buildSwitchTile(
                    title: 'Activity Status',
                    subtitle: 'Show when you\'re actively listening',
                    value: true,
                    icon: Icons.online_prediction_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Listening History',
                    subtitle: 'Keep track of songs you play',
                    value: true,
                    icon: Icons.history_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Share Top Artists',
                    subtitle: 'Display your most-played artists',
                    value: false,
                    icon: Icons.mic_rounded,
                    onChanged: (v) {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildPrivacySection(
                title: 'Notifications',
                icon: Icons.notifications_active_rounded,
                children: [
                  _buildSwitchTile(
                    title: 'Release Alerts',
                    subtitle: 'Get notified about new music from artists you follow',
                    value: true,
                    icon: Icons.new_releases_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Activity Updates',
                    subtitle: 'Receive updates about your listening activity',
                    value: true,
                    icon: Icons.update_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Push Notifications',
                    subtitle: 'Allow push notifications for the app',
                    value: true,
                    icon: Icons.notifications_rounded,
                    onChanged: (v) {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildPrivacySection(
                title: 'Data Collection',
                icon: Icons.analytics_rounded,
                children: [
                  _buildSwitchTile(
                    title: 'Usage Analytics',
                    subtitle: 'Share anonymous data to improve the app',
                    value: true,
                    icon: Icons.bar_chart_rounded,
                    onChanged: (v) {},
                  ),
                  _buildSwitchTile(
                    title: 'Personalization',
                    subtitle: 'Use your listening habits to recommend songs',
                    value: true,
                    icon: Icons.star_rounded,
                    onChanged: (v) {},
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildPrivacySection(
                title: 'Data Management',
                icon: Icons.data_usage_rounded,
                children: [
                  _buildActionTile(
                    title: 'Download Your Data',
                    subtitle: 'Request a copy of your personal data',
                    icon: Icons.download_rounded,
                    showChevron: true,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Data export request submitted. Check your email.',
                          ),
                          backgroundColor: Color(0xFF4565F2),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  _buildActionTile(
                    title: 'Clear All Data',
                    subtitle: 'Remove all personal data and reset settings',
                    icon: Icons.delete_forever_rounded,
                    showChevron: true,
                    onTap: () {
                      _showClearDataDialog(context, controller);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      'Last updated: ${DateTime.now().year}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF8897B8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'View Privacy Policy',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4056E8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'Terms of Service',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF4056E8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
    );
  }

  Widget _buildPrivacySection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFF0F3FF).withOpacity(0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF4565F2).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, size: 22, color: const Color(0xFF4565F2)),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF23308A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required bool value,
    required IconData icon,
    required ValueChanged<bool>? onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6FF).withOpacity(0.6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: const Color(0xFF4056E8)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Color(0xFF1D276E),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF66728F),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Transform.scale(
            scale: 0.78,
            child: Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: const Color(0xFF4056E8),
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFD6E1FF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool showChevron,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F6FF).withOpacity(0.5),
          borderRadius: BorderRadius.circular(16),
        ),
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
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF1D276E),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF66728F),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (showChevron)
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF8897B8)),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context, SongsController controller) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Clear All Data',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Color(0xFF23308A),
          ),
        ),
        content: const Text(
          'This will remove all your favorites, downloads, and playback history. This action cannot be undone.',
          style: TextStyle(color: Color(0xFF61709A)),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF8897B8)),
            ),
          ),
          FilledButton(
            onPressed: () {
              controller.favoriteSongIds.clear();
              controller.downloadedSongIds.clear();
              controller.recentlyPlayedSongIds.clear();
              final box = GetStorage();
              box.remove('favorite_song_ids');
              box.remove('download_song_ids');
              box.remove('recently_played_song_ids');
              Get.back();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All data cleared successfully'),
                  backgroundColor: Color(0xFF4565F2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE74C52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }
}
