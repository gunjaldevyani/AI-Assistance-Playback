import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_playback_music/controllers/songs_controllers.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:audio_service/audio_service.dart';
import 'package:flutter_playback_music/services/audio_service_handler.dart';
import 'package:flutter_playback_music/view/splash_screen.dart';
import 'package:flutter_playback_music/view/edit_profile_screen.dart';
import 'package:flutter_playback_music/view/favorite_songs_screen.dart';
import 'package:flutter_playback_music/view/saved_songs_screen.dart';
import 'package:flutter_playback_music/view/music_settings_screen.dart';
import 'package:flutter_playback_music/view/privacy_settings_screen.dart';
import 'package:flutter_playback_music/view/premium_plans_screen.dart';
import 'package:flutter_playback_music/view/free_plan_screen.dart';
import 'package:flutter_playback_music/view/ready_to_pay_screen.dart';
import 'package:flutter_playback_music/view/pin_screen.dart';
import 'package:flutter_playback_music/view/premium_upgrade_screen.dart';
import 'package:flutter_playback_music/view/live_lyrics_screen.dart';
import 'package:flutter_playback_music/view/podcasts_screen.dart';
import 'package:flutter_playback_music/view/live_radio_screen.dart';
import 'package:flutter_playback_music/view/download_center_screen.dart';
import 'package:flutter_playback_music/theme/playback_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Keep the app usable in local-only mode when Firebase config is missing
    // or the Android package name does not match the Firebase project setup.
  }
  await GetStorage.init();
  Get.put(SongsController(), permanent: true);
  await AudioService.init(
    builder: () => AudioServiceHandler(),
    config: AudioServiceConfig(
      androidNotificationChannelId: 'music.app.channel',
      androidNotificationChannelName: 'Playback Music',
      androidNotificationOngoing: true,
      androidStopForegroundOnPause: true,
      notificationColor: const Color(0xFF4565F2),
    ),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PLAYBACK',
      themeMode: ThemeMode.light,
      theme: PlaybackTheme.theme(),
      home: const SplashScreen(),
      routes: {
        '/EditProfile': (context) => const EditProfileScreen(),
        '/FavoriteSongs': (context) => const FavoriteSongsScreen(),
        '/SavedSongs': (context) => const SavedSongsScreen(),
        '/MusicSettings': (context) => const MusicSettingsScreen(),
        '/PrivacySettings': (context) => const PrivacySettingsScreen(),
        '/PremiumPlans': (context) => const PremiumPlansScreen(),
        '/FreePlan': (context) => const FreePlanScreen(),
        '/ReadyToPay': (context) => const ReadyToPayScreen(),
        '/PinScreen': (context) => const PinScreen(),
        '/PremiumUpgrade': (context) => const PremiumUpgradeScreen(),
        '/LiveLyrics': (context) => const LiveLyricsScreen(),
        '/Podcasts': (context) => const PodcastsScreen(),
        '/LiveRadio': (context) => const LiveRadioScreen(),
        '/DownloadCenter': (context) => const DownloadCenterScreen(),
      },
    );
  }
}
