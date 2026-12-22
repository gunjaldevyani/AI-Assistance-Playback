import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/songs_controllers.dart';
import '../theme/playback_theme.dart';

class LiveLyricsScreen extends GetView<SongsController> {
  const LiveLyricsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: PlaybackTheme.backgroundGradient),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF16193F),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Obx(() {
                final song = controller.currentSong.value;
                final lyrics = controller.currentLyrics;
                final activeIndex = controller.currentLyricsIndex;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            song?.title ?? 'Live Lyrics',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: PlaybackTheme.accent,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            'LIVE LYRICS',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Expanded(
                      child: ListView.separated(
                        itemCount: lyrics.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final isActive = index == activeIndex;
                          return Text(
                            lyrics[index],
                            style: TextStyle(
                              color: isActive
                                  ? PlaybackTheme.accent
                                  : const Color(0xFF7F8AB4),
                              fontSize: isActive ? 18 : 16,
                              fontWeight: isActive
                                  ? FontWeight.w900
                                  : FontWeight.w500,
                              height: 1.35,
                            ),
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
