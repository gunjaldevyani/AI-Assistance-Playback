import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../models/song_models.dart';
import '../models/playlist_model.dart';
import '../models/podcast_episode_model.dart';
import '../models/radio_station_model.dart';
import '../services/api_service.dart';
import '../view/player_screen.dart';
import '../view/singer_detail_screen.dart';
import '../view/widgets/song_artwork.dart';

class SongsController extends GetxController {
  SongsController({ApiService? apiService, AudioPlayer? audioPlayer})
    : _apiService = apiService ?? ApiService(),
      _audioPlayer = audioPlayer ?? AudioPlayer();

  static const String _favoritesKey = 'favorite_song_ids';
  static const String _downloadsKey = 'download_song_ids';
  static const String _downloadPathsKey = 'download_song_paths';
  static const String _recentlyPlayedKey = 'recently_played_song_ids';
  static const String _queueKey = 'playback_queue_song_ids';
  static const String _queueIndexKey = 'playback_queue_index';
  static const String _queueTitleKey = 'playback_queue_title';
  static const String _playlistsKey = 'playback_playlists';
  static const String _sleepTimerKey = 'playback_sleep_timer_minutes';
  static const String _equalizerPresetKey = 'playback_equalizer_preset';
  static const String _equalizerBandsKey = 'playback_equalizer_bands';
  static const String _audioQualityKey = 'playback_audio_quality';
  static const String _autoplayNextKey = 'playback_autoplay_next';
  static const String _crossfadeEnabledKey = 'playback_crossfade_enabled';
  static const String _crossfadeSecondsKey = 'playback_crossfade_seconds';
  static const String _repeatPlaylistKey = 'playback_repeat_playlist';
  static const String _shuffleModeKey = 'playback_shuffle_mode';

  final ApiService _apiService;
  final AudioPlayer _audioPlayer;
  final GetStorage _storage = GetStorage();
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;

  final RxBool isLoading = true.obs;
  final RxBool isPlaying = false.obs;
  final RxBool isSearching = false.obs;
  final RxString errorMessage = ''.obs;
  final RxString searchMessage = ''.obs;
  final RxString searchQuery = ''.obs;
  final RxInt selectedCategoryIndex = 0.obs;
  final RxInt currentIndex = 0.obs;
  final RxInt bottomNavIndex = 0.obs;
  final Rx<Duration> currentPosition = Duration.zero.obs;
  final Rx<Duration> totalDuration = const Duration(seconds: 30).obs;
  final Rxn<SongModel> currentSong = Rxn<SongModel>();
  final RxString currentPlaylistTitle = 'PLAYBACK Queue'.obs;
  final RxString profileDisplayName = 'Dev'.obs;
  final RxString profileEmail = ''.obs;
  final RxString instagramId = ''.obs;
  final RxString snapId = ''.obs;
  final RxString audioQuality = 'High'.obs;
  final RxBool autoplayNextSong = true.obs;
  final RxBool crossfadeEnabled = true.obs;
  final RxDouble crossfadeSeconds = 3.0.obs;
  final RxBool repeatPlaylist = false.obs;
  final RxBool shuffleMode = false.obs;
  final RxInt sleepTimerMinutes = 30.obs;
  final RxString equalizerPreset = 'Custom'.obs;
  final RxList<double> equalizerBands = <double>[
    0.52,
    0.58,
    0.47,
    0.34,
    0.55,
  ].obs;

  final RxList<SongModel> trendingSongs = <SongModel>[].obs;
  final RxList<SongModel> bollywoodSongs = <SongModel>[].obs;
  final RxList<SongModel> romanceSongs = <SongModel>[].obs;
  final RxList<SongModel> acousticSongs = <SongModel>[].obs;

  final RxList<SongModel> arijitSongs = <SongModel>[].obs;
  final RxList<SongModel> darshanSongs = <SongModel>[].obs;
  final RxList<SongModel> atifSongs = <SongModel>[].obs;
  final RxList<SongModel> shreyaSongs = <SongModel>[].obs;
  final RxList<SongModel> armaanSongs = <SongModel>[].obs;

  final RxList<SongModel> currentPlaylist = <SongModel>[].obs;
  final RxList<SongModel> searchResults = <SongModel>[].obs;
  final RxSet<String> favoriteSongIds = <String>{}.obs;
  final RxSet<String> downloadedSongIds = <String>{}.obs;
  final RxMap<String, String> downloadedSongPaths = <String, String>{}.obs;
  final RxList<String> recentlyPlayedSongIds = <String>[].obs;
  final RxString profileImagePath = ''.obs;
  final RxList<PlaylistModel> playlists = <PlaylistModel>[].obs;
  final RxnString userId = RxnString();
  final RxMap<String, double> downloadProgress = <String, double>{}.obs;

  final List<PodcastEpisodeModel> podcasts = const [
    PodcastEpisodeModel(
      id: 'pod-1',
      title: 'The Ranveer Show',
      host: 'BeerBiceps',
      episodeLabel: 'Ep 312',
      durationLabel: '1h 12m',
      emoji: '🎙️',
      searchQuery: 'motivational audio india',
    ),
    PodcastEpisodeModel(
      id: 'pod-2',
      title: 'Dostcast',
      host: 'Nikhil Sharma',
      episodeLabel: 'Ep 88',
      durationLabel: '48m',
      emoji: '🎤',
      searchQuery: 'indian conversation podcast',
    ),
    PodcastEpisodeModel(
      id: 'pod-3',
      title: 'Cyrus Says',
      host: 'Cyrus Broacha',
      episodeLabel: 'Ep 201',
      durationLabel: '55m',
      emoji: '📻',
      searchQuery: 'india talk show audio',
    ),
  ];

  final List<RadioStationModel> radioStations = const [
    RadioStationModel(
      id: 'radio-1',
      title: 'Radio Mirchi 98.3',
      subtitle: 'Mumbai · Now: Kesariya',
      accentColorHex: 0xFF4952D6,
      searchQuery: 'kesariya arijit singh',
    ),
    RadioStationModel(
      id: 'radio-2',
      title: 'Red FM 93.5',
      subtitle: 'Delhi · Bajate Raho',
      accentColorHex: 0xFFCC3F73,
      searchQuery: 'bollywood hits',
    ),
    RadioStationModel(
      id: 'radio-3',
      title: 'Chill Beats Radio',
      subtitle: 'Lo-fi 24/7 · 4.2K listeners',
      accentColorHex: 0xFFE87B31,
      searchQuery: 'chill lofi beats',
    ),
  ];

  List<String>? _pendingQueueIds;
  int? _pendingQueueIndex;
  Timer? _syncDebounce;
  Timer? _playbackPopupDebounce;

  final List<String> categories = const [
    'Trending',
    'Bollywood',
    'Romance',
    'Acoustic',
  ];

  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;
  StreamSubscription<void>? _completeSubscription;
  Timer? _searchDebounce;

  SongModel? get featuredSong {
    final List<SongModel> songs = selectedCategorySongs;
    if (songs.isNotEmpty) {
      return songs.first;
    }
    if (trendingSongs.isNotEmpty) {
      return trendingSongs.first;
    }
    return null;
  }

  List<SongModel> get selectedCategorySongs {
    switch (selectedCategoryIndex.value) {
      case 1:
        return bollywoodSongs;
      case 2:
        return romanceSongs;
      case 3:
        return acousticSongs;
      default:
        return trendingSongs;
    }
  }

  List<SongModel> get favoriteSongs => allSongs
      .where((SongModel song) => favoriteSongIds.contains(song.id))
      .toList();

  List<SongModel> get librarySongs => allSongs
      .where(
        (SongModel song) =>
            favoriteSongIds.contains(song.id) ||
            downloadedSongIds.contains(song.id),
      )
      .toList();

  List<SongModel> get recentlyPlayedSongs {
    final Map<String, SongModel> songMap = {
      for (final SongModel song in allSongs) song.id: song,
    };
    return recentlyPlayedSongIds
        .map((String id) => songMap[id])
        .whereType<SongModel>()
        .toList();
  }

  List<SongModel> get allSongs {
    final Map<String, SongModel> uniqueSongs = <String, SongModel>{};
    for (final SongModel song in [
      ...trendingSongs,
      ...bollywoodSongs,
      ...romanceSongs,
      ...acousticSongs,
      ...arijitSongs,
      ...darshanSongs,
      ...atifSongs,
      ...shreyaSongs,
      ...armaanSongs,
      ...searchResults,
    ]) {
      uniqueSongs[song.id] = song;
    }
    return uniqueSongs.values.toList();
  }

  List<String> get currentLyrics {
    final String title = currentSong.value?.title.trim() ?? '';
    if (title.isEmpty) {
      return const ['Start playing a track to see live lyrics here.'];
    }

    return _lyricsLibrary[title] ??
        <String>[
          title,
          'Feel the rhythm in every line',
          '${currentSong.value?.artist ?? 'Playback'} in your headphones',
          'A little closer to the chorus',
          'Playback keeps the music moving',
          'Sing along with the moment',
        ];
  }

  int get currentLyricsIndex {
    final int lines = currentLyrics.length;
    if (lines <= 1) {
      return 0;
    }

    final int total = totalDuration.value.inSeconds <= 0
        ? 30
        : totalDuration.value.inSeconds;
    final int current = currentPosition.value.inSeconds.clamp(0, total);
    final int index = ((current / total) * lines).floor();
    return index.clamp(0, lines - 1);
  }

  double get totalDownloadedMb {
    double total = 0;
    for (final String songId in downloadedSongIds) {
      SongModel? song;
      for (final SongModel item in allSongs) {
        if (item.id == songId) {
          song = item;
          break;
        }
      }
      if (song != null) {
        total += estimateDownloadSizeMb(song);
      }
    }
    return total;
  }

  @override
  void onInit() {
    super.onInit();
    _initializeFirebaseClients();
    _restoreSavedCollections();
    _bindPlayerStreams();
    unawaited(_ensureSignedIn());
    unawaited(loadHomeData());
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    _syncDebounce?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    _completeSubscription?.cancel();
    _audioPlayer.dispose();
    super.onClose();
  }

  Future<void> loadHomeData() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      final results = await Future.wait<List<SongModel>>([
        _apiService.fetchSongs(term: 'trending hindi songs', limit: 8),
        _apiService.fetchSongs(term: 'bollywood songs', limit: 8),
        _apiService.fetchSongs(term: 'romantic hindi songs', limit: 8),
        _apiService.fetchSongs(term: 'acoustic hindi songs', limit: 8),
        _apiService.fetchSongs(
          term: 'arijit singh',
          limit: 8,
          artistTag: 'Arijit Singh',
        ),
        _apiService.fetchSongs(
          term: 'darshan raval',
          limit: 8,
          artistTag: 'Darshan Raval',
        ),
        _apiService.fetchSongs(
          term: 'atif aslam',
          limit: 8,
          artistTag: 'Atif Aslam',
        ),
        _apiService.fetchSongs(
          term: 'shreya ghoshal',
          limit: 8,
          artistTag: 'Shreya Ghoshal',
        ),
        _apiService.fetchSongs(
          term: 'armaan malik',
          limit: 8,
          artistTag: 'Armaan Malik',
        ),
      ]);

      trendingSongs.assignAll(
        results[0].isNotEmpty ? results[0] : _fallbackTrendingSongs,
      );
      bollywoodSongs.assignAll(
        results[1].isNotEmpty ? results[1] : _fallbackBollywoodSongs,
      );
      romanceSongs.assignAll(
        results[2].isNotEmpty ? results[2] : _fallbackRomanceSongs,
      );
      acousticSongs.assignAll(
        results[3].isNotEmpty ? results[3] : _fallbackAcousticSongs,
      );
      arijitSongs.assignAll(
        results[4].isNotEmpty ? results[4] : _fallbackArijitSongs,
      );
      darshanSongs.assignAll(
        results[5].isNotEmpty ? results[5] : _fallbackDarshanSongs,
      );
      atifSongs.assignAll(
        results[6].isNotEmpty ? results[6] : _fallbackAtifSongs,
      );
      shreyaSongs.assignAll(
        results[7].isNotEmpty ? results[7] : _fallbackShreyaSongs,
      );
      armaanSongs.assignAll(
        results[8].isNotEmpty ? results[8] : _fallbackArmaanSongs,
      );

      _hydratePendingQueueIfNeeded();
    } catch (_) {
      errorMessage.value =
          'Could not load online songs right now. Showing Playback demo lists.';
      trendingSongs.assignAll(_fallbackTrendingSongs);
      bollywoodSongs.assignAll(_fallbackBollywoodSongs);
      romanceSongs.assignAll(_fallbackRomanceSongs);
      acousticSongs.assignAll(_fallbackAcousticSongs);
      arijitSongs.assignAll(_fallbackArijitSongs);
      darshanSongs.assignAll(_fallbackDarshanSongs);
      atifSongs.assignAll(_fallbackAtifSongs);
      shreyaSongs.assignAll(_fallbackShreyaSongs);
      armaanSongs.assignAll(_fallbackArmaanSongs);
      _hydratePendingQueueIfNeeded();
    } finally {
      isLoading.value = false;
    }
  }

  void changeTab(int index) {
    bottomNavIndex.value = index;
  }

  void openSearchTab() {
    bottomNavIndex.value = 1;
  }

  List<SongModel> getSingerSongs(String singerName) {
    switch (singerName) {
      case 'Arijit Singh':
        return arijitSongs;
      case 'Darshan Raval':
        return darshanSongs;
      case 'Atif Aslam':
        return atifSongs;
      case 'Shreya Ghoshal':
        return shreyaSongs;
      case 'Armaan Malik':
        return armaanSongs;
      default:
        return <SongModel>[];
    }
  }

  Color getSingerAccent(String singerName) {
    switch (singerName) {
      case 'Darshan Raval':
        return const Color(0xFF5C53CF);
      case 'Atif Aslam':
        return const Color(0xFF3178F6);
      case 'Shreya Ghoshal':
        return const Color(0xFF80DE4D);
      case 'Armaan Malik':
        return const Color(0xFF4565F2);
      default:
        return const Color(0xFF4565F2);
    }
  }

  void selectCategory(int index) {
    selectedCategoryIndex.value = index;
  }

  void scheduleSearch(String query) {
    searchQuery.value = query;
    _searchDebounce?.cancel();

    if (query.trim().isEmpty) {
      searchResults.clear();
      searchMessage.value = 'Search artists, albums, or songs';
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(searchMusic(query));
    });
  }

  Future<void> searchMusic(String query) async {
    final String trimmed = query.trim();
    searchQuery.value = trimmed;

    if (trimmed.isEmpty) {
      searchResults.clear();
      searchMessage.value = 'Search artists, albums, or songs';
      return;
    }

    try {
      isSearching.value = true;
      searchMessage.value = '';
      final List<SongModel> results = await _apiService.fetchSongs(
        term: trimmed,
        limit: 14,
      );

      if (results.isEmpty) {
        searchResults.clear();
        searchMessage.value = 'No songs found for "$trimmed".';
      } else {
        searchResults.assignAll(results);
      }
    } catch (_) {
      searchResults.clear();
      searchMessage.value =
          'Could not search right now. Check your connection and try again.';
    } finally {
      isSearching.value = false;
    }
  }

  Future<void> openSong(
    SongModel song, {
    List<SongModel>? playlist,
    String? playlistTitle,
  }) async {
    final List<SongModel> queue =
        playlist ??
        (selectedCategorySongs.isNotEmpty
                ? selectedCategorySongs
                : trendingSongs)
            .toList();
    final int songIndex = queue.indexWhere(
      (SongModel item) => item.id == song.id,
    );

    currentPlaylist.assignAll(queue);
    currentPlaylistTitle.value = playlistTitle ?? 'PLAYBACK Queue';
    currentIndex.value = songIndex >= 0 ? songIndex : 0;
    currentSong.value = currentPlaylist[currentIndex.value];
    _persistQueue();
    _trackRecentlyPlayed(currentSong.value!);
    currentPosition.value = Duration.zero;
    totalDuration.value = _durationFromLabel(currentSong.value!.duration);

    await _playCurrentSong();

    if (Get.currentRoute != '/PlayerScreen') {
      await Get.to(() => const PlayerScreen(), routeName: '/PlayerScreen');
    }
  }

  Future<void> playFeaturedTrack() async {
    final SongModel? song = featuredSong;
    if (song == null) {
      return;
    }

    await openSong(
      song,
      playlist: selectedCategorySongs.toList(),
      playlistTitle: '${categories[selectedCategoryIndex.value]} Picks',
    );
  }

  Future<void> openSingerPlaylist(String singerName) async {
    final List<SongModel> playlist = getSingerSongs(singerName);
    if (playlist.isEmpty) {
      return;
    }

    await openSong(
      playlist.first,
      playlist: playlist,
      playlistTitle: '$singerName Playlist',
    );
  }

  void openSingerDetail(String singerName) {
    final List<SongModel> playlist = getSingerSongs(singerName);
    if (playlist.isEmpty) {
      return;
    }

    Get.to(
      () => SingerDetailScreen(
        singerName: singerName,
        songs: playlist,
        accentColor: getSingerAccent(singerName),
      ),
    );
  }

  Future<void> togglePlayback() async {
    if (currentSong.value == null) {
      await playFeaturedTrack();
      return;
    }

    if (isPlaying.value) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
  }

  void setAutoplayNextSong(bool value) {
    autoplayNextSong.value = value;
    _storage.write(_autoplayNextKey, value);
  }

  void setCrossfadeEnabled(bool value) {
    crossfadeEnabled.value = value;
    _storage.write(_crossfadeEnabledKey, value);
  }

  void setCrossfadeSeconds(double value) {
    crossfadeSeconds.value = value;
    _storage.write(_crossfadeSecondsKey, value);
  }

  void setAudioQuality(String value) {
    audioQuality.value = value;
    _storage.write(_audioQualityKey, value);
  }

  void setRepeatPlaylist(bool value) {
    repeatPlaylist.value = value;
    _storage.write(_repeatPlaylistKey, value);
  }

  void setShuffleMode(bool value) {
    shuffleMode.value = value;
    _storage.write(_shuffleModeKey, value);
  }

  void setSleepTimer(int minutes) {
    sleepTimerMinutes.value = minutes;
    _storage.write(_sleepTimerKey, minutes);
  }

  void selectEqualizerPreset(String preset) {
    equalizerPreset.value = preset;
    equalizerBands.assignAll(switch (preset) {
      'Bass Boost' => <double>[0.75, 0.7, 0.45, 0.28, 0.34],
      'Acoustic' => <double>[0.46, 0.52, 0.58, 0.48, 0.4],
      'Vocal' => <double>[0.34, 0.48, 0.72, 0.7, 0.46],
      _ => <double>[0.52, 0.58, 0.47, 0.34, 0.55],
    });
    _storage.write(_equalizerPresetKey, preset);
    _storage.write(_equalizerBandsKey, equalizerBands.toList());
  }

  void updateEqualizerBand(int index, double value) {
    if (index < 0 || index >= equalizerBands.length) {
      return;
    }
    equalizerBands[index] = value;
    equalizerPreset.value = 'Custom';
    _storage.write(_equalizerPresetKey, 'Custom');
    _storage.write(_equalizerBandsKey, equalizerBands.toList());
  }

  double estimateDownloadSizeMb(SongModel song) {
    final int duration = _durationFromLabel(song.duration).inSeconds;
    final int qualityKbps = switch (audioQuality.value) {
      'Normal' => 128,
      'Data Saver' => 64,
      _ => 320,
    };
    final double bytes = duration * qualityKbps * 1000 / 8;
    return bytes / (1024 * 1024);
  }

  Future<void> openPodcastEpisode(PodcastEpisodeModel episode) async {
    final List<SongModel> results = await _safeFetchSongs(
      term: episode.searchQuery,
      limit: 8,
    );
    if (results.isEmpty) {
      openSearchTab();
      searchQuery.value = episode.searchQuery;
      searchMessage.value = 'No preview tracks found for ${episode.title}.';
      return;
    }

    await openSong(
      results.first,
      playlist: results,
      playlistTitle: episode.title,
    );
  }

  Future<void> playRadioStation(RadioStationModel station) async {
    final List<SongModel> results = await _safeFetchSongs(
      term: station.searchQuery,
      limit: 10,
    );
    final List<SongModel> queue = results.isNotEmpty
        ? results
        : (selectedCategorySongs.isNotEmpty
              ? selectedCategorySongs.toList()
              : trendingSongs.toList());
    if (queue.isEmpty) {
      return;
    }

    await openSong(queue.first, playlist: queue, playlistTitle: station.title);
  }

  Future<void> seekTo(double value) async {
    await _audioPlayer.seek(Duration(seconds: value.round()));
  }

  Future<void> playNext() async {
    if (currentPlaylist.isEmpty) {
      return;
    }

    if (shuffleMode.value && currentPlaylist.length > 1) {
      int nextIndex = currentIndex.value;
      while (nextIndex == currentIndex.value) {
        nextIndex = math.Random().nextInt(currentPlaylist.length);
      }
      currentIndex.value = nextIndex;
    } else {
      currentIndex.value = (currentIndex.value + 1) % currentPlaylist.length;
    }
    currentSong.value = currentPlaylist[currentIndex.value];
    _persistQueue();
    currentPosition.value = Duration.zero;
    totalDuration.value = _durationFromLabel(currentSong.value!.duration);
    await _playCurrentSong();
  }

  Future<void> playPrevious() async {
    if (currentPlaylist.isEmpty) {
      return;
    }

    currentIndex.value =
        (currentIndex.value - 1 + currentPlaylist.length) %
        currentPlaylist.length;
    currentSong.value = currentPlaylist[currentIndex.value];
    _persistQueue();
    currentPosition.value = Duration.zero;
    totalDuration.value = _durationFromLabel(currentSong.value!.duration);
    await _playCurrentSong();
  }

  Future<void> playFromCurrentQueue(int index) async {
    if (index < 0 || index >= currentPlaylist.length) {
      return;
    }

    currentIndex.value = index;
    currentSong.value = currentPlaylist[index];
    _persistQueue();
    currentPosition.value = Duration.zero;
    totalDuration.value = _durationFromLabel(currentSong.value!.duration);
    await _playCurrentSong();
  }

  bool isFavorite(String songId) => favoriteSongIds.contains(songId);

  bool isDownloaded(String songId) => downloadedSongIds.contains(songId);

  void toggleFavorite(SongModel song) {
    if (favoriteSongIds.contains(song.id)) {
      favoriteSongIds.remove(song.id);
    } else {
      favoriteSongIds.add(song.id);
    }
    _persistSet(_favoritesKey, favoriteSongIds);
    _scheduleSyncToCloud();
  }

  void toggleDownload(SongModel song) {
    if (downloadedSongIds.contains(song.id)) {
      unawaited(removeDownload(song.id));
    } else {
      unawaited(downloadSong(song));
    }
  }

  String formatPosition(Duration value) {
    final int minutes = value.inMinutes;
    final int seconds = value.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void _restoreSavedCollections() {
    final List<dynamic> favoriteIds =
        _storage.read<List<dynamic>>(_favoritesKey) ?? <dynamic>[];
    final List<dynamic> downloadIds =
        _storage.read<List<dynamic>>(_downloadsKey) ?? <dynamic>[];
    final Map<String, dynamic> savedDownloadPaths =
        _storage.read<Map<String, dynamic>>(_downloadPathsKey) ??
        <String, dynamic>{};
    final List<dynamic> recentIds =
        _storage.read<List<dynamic>>(_recentlyPlayedKey) ?? <dynamic>[];
    final List<dynamic> queuedIds =
        _storage.read<List<dynamic>>(_queueKey) ?? <dynamic>[];
    final int savedQueueIndex = _storage.read<int>(_queueIndexKey) ?? 0;
    final String savedQueueTitle =
        _storage.read<String>(_queueTitleKey) ?? 'PLAYBACK Queue';
    final List<dynamic> storedPlaylists =
        _storage.read<List<dynamic>>(_playlistsKey) ?? <dynamic>[];
    final List<dynamic> storedBands =
        _storage.read<List<dynamic>>(_equalizerBandsKey) ?? <dynamic>[];

    favoriteSongIds.addAll(favoriteIds.map((dynamic item) => item.toString()));
    downloadedSongIds.addAll(
      downloadIds.map((dynamic item) => item.toString()),
    );
    downloadedSongPaths.assignAll(
      savedDownloadPaths.map(
        (key, value) => MapEntry(key.toString(), value.toString()),
      ),
    );
    recentlyPlayedSongIds.assignAll(
      recentIds.map((dynamic item) => item.toString()),
    );

    final String? savedProfileImagePath = _storage.read<String>(
      'profile_image_path',
    );
    if (savedProfileImagePath != null &&
        File(savedProfileImagePath).existsSync()) {
      profileImagePath.value = savedProfileImagePath;
    }
    profileDisplayName.value =
        _storage.read<String>('profile_display_name') ?? 'Dev';
    profileEmail.value = _storage.read<String>('profile_email') ?? '';
    instagramId.value = _storage.read<String>('profile_instagram_id') ?? '';
    snapId.value = _storage.read<String>('profile_snap_id') ?? '';

    if (queuedIds.isNotEmpty) {
      currentPlaylistTitle.value = savedQueueTitle;
      _pendingQueueIds = queuedIds.map((dynamic e) => e.toString()).toList();
      _pendingQueueIndex = savedQueueIndex;
    }

    playlists.assignAll(
      storedPlaylists
          .whereType<Map>()
          .map((e) => PlaylistModel.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
    autoplayNextSong.value = _storage.read<bool>(_autoplayNextKey) ?? true;
    crossfadeEnabled.value = _storage.read<bool>(_crossfadeEnabledKey) ?? true;
    crossfadeSeconds.value = (_storage.read<num>(_crossfadeSecondsKey) ?? 3)
        .toDouble();
    repeatPlaylist.value = _storage.read<bool>(_repeatPlaylistKey) ?? false;
    shuffleMode.value = _storage.read<bool>(_shuffleModeKey) ?? false;
    sleepTimerMinutes.value = _storage.read<int>(_sleepTimerKey) ?? 30;
    audioQuality.value = _storage.read<String>(_audioQualityKey) ?? 'High';
    equalizerPreset.value =
        _storage.read<String>(_equalizerPresetKey) ?? 'Custom';
    if (storedBands.length == 5) {
      equalizerBands.assignAll(
        storedBands.map((dynamic item) => (item as num).toDouble()),
      );
    }

    searchMessage.value = 'Search artists, albums, or songs';
  }

  void _persistPlaylists() {
    _storage.write(_playlistsKey, playlists.map((p) => p.toJson()).toList());
  }

  PlaylistModel createPlaylist(String name) {
    final id = 'pl_${DateTime.now().millisecondsSinceEpoch}';
    final playlist = PlaylistModel(
      id: id,
      name: name.trim(),
      songIds: const [],
    );
    playlists.insert(0, playlist);
    _persistPlaylists();
    _scheduleSyncToCloud();
    return playlist;
  }

  void renamePlaylist(String playlistId, String newName) {
    final idx = playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    playlists[idx] = playlists[idx].copyWith(name: newName.trim());
    _persistPlaylists();
    _scheduleSyncToCloud();
  }

  void deletePlaylist(String playlistId) {
    playlists.removeWhere((p) => p.id == playlistId);
    _persistPlaylists();
    _scheduleSyncToCloud();
  }

  void addSongToPlaylist(String playlistId, SongModel song) {
    final idx = playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final p = playlists[idx];
    if (p.songIds.contains(song.id)) return;
    playlists[idx] = p.copyWith(songIds: [...p.songIds, song.id]);
    _persistPlaylists();
    _scheduleSyncToCloud();
  }

  void removeSongFromPlaylist(String playlistId, String songId) {
    final idx = playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final p = playlists[idx];
    playlists[idx] = p.copyWith(
      songIds: p.songIds.where((id) => id != songId).toList(),
    );
    _persistPlaylists();
    _scheduleSyncToCloud();
  }

  void reorderPlaylistSongs(String playlistId, int oldIndex, int newIndex) {
    final idx = playlists.indexWhere((p) => p.id == playlistId);
    if (idx < 0) return;
    final p = playlists[idx];
    final ids = [...p.songIds];
    if (oldIndex < 0 || oldIndex >= ids.length) return;
    if (newIndex < 0 || newIndex > ids.length) return;
    if (newIndex > oldIndex) newIndex -= 1;
    final item = ids.removeAt(oldIndex);
    ids.insert(newIndex, item);
    playlists[idx] = p.copyWith(songIds: ids);
    _persistPlaylists();
    _scheduleSyncToCloud();
  }

  List<SongModel> songsForPlaylist(PlaylistModel playlist) {
    final map = {for (final s in allSongs) s.id: s};
    return playlist.songIds
        .map((id) => map[id])
        .whereType<SongModel>()
        .toList();
  }

  Future<void> downloadSong(SongModel song) async {
    if (song.previewUrl.isEmpty) {
      return;
    }
    if (downloadedSongIds.contains(song.id)) {
      return;
    }

    try {
      downloadProgress[song.id] = 0.18;
      final dir = await getApplicationDocumentsDirectory();
      final downloadsDir = Directory('${dir.path}/downloads');
      if (!await downloadsDir.exists()) {
        await downloadsDir.create(recursive: true);
      }

      final uri = Uri.tryParse(song.previewUrl);
      if (uri == null) {
        downloadProgress.remove(song.id);
        return;
      }

      final response = await http.get(uri);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        downloadProgress.remove(song.id);
        return;
      }
      downloadProgress[song.id] = 0.72;

      final filePath = '${downloadsDir.path}/${song.id}.mp3';
      final file = File(filePath);
      await file.writeAsBytes(response.bodyBytes, flush: true);

      downloadedSongIds.add(song.id);
      downloadedSongPaths[song.id] = filePath;
      downloadProgress[song.id] = 1.0;
      _persistSet(_downloadsKey, downloadedSongIds);
      _storage.write(_downloadPathsKey, downloadedSongPaths);
      _scheduleSyncToCloud();
    } catch (_) {
      // Ignore download errors for now; UI can be improved later.
      downloadProgress.remove(song.id);
    }
  }

  Future<void> removeDownload(String songId) async {
    final path = downloadedSongPaths[songId];
    if (path != null && path.isNotEmpty) {
      try {
        final file = File(path);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }
    downloadedSongIds.remove(songId);
    downloadedSongPaths.remove(songId);
    downloadProgress.remove(songId);
    _persistSet(_downloadsKey, downloadedSongIds);
    _storage.write(_downloadPathsKey, downloadedSongPaths);
    _scheduleSyncToCloud();
  }

  void _persistSet(String key, Set<String> value) {
    _storage.write(key, value.toList());
  }

  void _persistQueue() {
    _storage.write(_queueKey, currentPlaylist.map((e) => e.id).toList());
    _storage.write(_queueIndexKey, currentIndex.value);
    _storage.write(_queueTitleKey, currentPlaylistTitle.value);
  }

  void clearQueue() {
    currentPlaylist.clear();
    currentSong.value = null;
    currentIndex.value = 0;
    currentPlaylistTitle.value = 'PLAYBACK Queue';
    _storage.remove(_queueKey);
    _storage.remove(_queueIndexKey);
    _storage.remove(_queueTitleKey);
  }

  void reorderQueue(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= currentPlaylist.length) return;
    if (newIndex < 0 || newIndex > currentPlaylist.length) return;
    if (newIndex > oldIndex) newIndex -= 1;

    final item = currentPlaylist.removeAt(oldIndex);
    currentPlaylist.insert(newIndex, item);

    if (currentIndex.value == oldIndex) {
      currentIndex.value = newIndex;
      currentSong.value = currentPlaylist[currentIndex.value];
    } else if (oldIndex < currentIndex.value &&
        newIndex >= currentIndex.value) {
      currentIndex.value -= 1;
    } else if (oldIndex > currentIndex.value &&
        newIndex <= currentIndex.value) {
      currentIndex.value += 1;
    }

    _persistQueue();
  }

  void _hydratePendingQueueIfNeeded() {
    final ids = _pendingQueueIds;
    if (ids == null || ids.isEmpty) return;

    final map = {for (final s in allSongs) s.id: s};
    final hydrated = ids.map((id) => map[id]).whereType<SongModel>().toList();
    if (hydrated.isEmpty) {
      _pendingQueueIds = null;
      _pendingQueueIndex = null;
      return;
    }

    currentPlaylist.assignAll(hydrated);
    final idx = (_pendingQueueIndex ?? 0).clamp(0, currentPlaylist.length - 1);
    currentIndex.value = idx;
    currentSong.value = currentPlaylist[idx];
    _pendingQueueIds = null;
    _pendingQueueIndex = null;
  }

  Future<void> _ensureSignedIn() async {
    final auth = _auth;
    if (auth == null) {
      return;
    }

    try {
      final current = auth.currentUser;
      if (current != null) {
        userId.value = current.uid;
        await _pullFromCloud();
        return;
      }
      final cred = await auth.signInAnonymously();
      userId.value = cred.user?.uid;
      await _pullFromCloud();
    } catch (_) {
      // Firebase not configured or offline: keep local-only mode.
    }
  }

  void _scheduleSyncToCloud() {
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 700), () {
      unawaited(_pushToCloud());
    });
  }

  DocumentReference<Map<String, dynamic>>? _userDoc() {
    final uid = userId.value;
    final firestore = _firestore;
    if (uid == null || uid.isEmpty || firestore == null) return null;
    return firestore.collection('users').doc(uid);
  }

  void _initializeFirebaseClients() {
    try {
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
    } catch (_) {
      _auth = null;
      _firestore = null;
    }
  }

  Future<void> _pushToCloud() async {
    final doc = _userDoc();
    if (doc == null) return;
    try {
      await doc.set({
        'favorites': favoriteSongIds.toList(),
        'downloads': downloadedSongIds.toList(),
        'downloadPaths': downloadedSongPaths,
        'playlists': playlists.map((p) => p.toJson()).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> _pullFromCloud() async {
    final doc = _userDoc();
    if (doc == null) return;
    try {
      final snap = await doc.get();
      final data = snap.data();
      if (data == null) return;

      final fav =
          (data['favorites'] as List?)?.map((e) => e.toString()).toSet() ??
          <String>{};
      final down =
          (data['downloads'] as List?)?.map((e) => e.toString()).toSet() ??
          <String>{};
      final pathsRaw = (data['downloadPaths'] as Map?) ?? const {};
      final paths = pathsRaw.map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      );
      final plRaw = (data['playlists'] as List?) ?? const [];
      final pls = plRaw
          .whereType<Map>()
          .map((e) => PlaylistModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      favoriteSongIds.assignAll(fav);
      downloadedSongIds.assignAll(down);
      downloadedSongPaths.assignAll(paths);
      playlists.assignAll(pls);

      _persistSet(_favoritesKey, favoriteSongIds);
      _persistSet(_downloadsKey, downloadedSongIds);
      _storage.write(_downloadPathsKey, downloadedSongPaths);
      _persistPlaylists();
    } catch (_) {}
  }

  void _trackRecentlyPlayed(SongModel song) {
    recentlyPlayedSongIds.remove(song.id);
    recentlyPlayedSongIds.insert(0, song.id);
    if (recentlyPlayedSongIds.length > 12) {
      recentlyPlayedSongIds.removeRange(12, recentlyPlayedSongIds.length);
    }
    _storage.write(_recentlyPlayedKey, recentlyPlayedSongIds.toList());
  }

  Future<void> pickProfileImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
      imageQuality: 85,
    );
    if (image == null) return;

    try {
      final appDir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext = image.path.split('.').last;
      final fileName = 'profile_$timestamp.$ext';
      final savedImage = await File(
        image.path,
      ).copy('${appDir.path}/$fileName');

      // Delete previous profile image if exists
      if (profileImagePath.value.isNotEmpty) {
        final oldFile = File(profileImagePath.value);
        if (await oldFile.exists()) {
          await oldFile.delete();
        }
      }

      profileImagePath.value = savedImage.path;
      await _storage.write('profile_image_path', savedImage.path);
    } catch (e) {
      // Optionally show error message
    }
  }

  Future<void> updateProfileDisplayName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    profileDisplayName.value = trimmed;
    await _storage.write('profile_display_name', trimmed);
    await _saveProfileToCloud();
  }

  Future<void> updateProfileEmail(String email) async {
    final trimmed = email.trim();
    profileEmail.value = trimmed;
    await _storage.write('profile_email', trimmed);
    await _saveProfileToCloud();
  }

  Future<void> updateInstagramId(String value) async {
    final trimmed = value.trim();
    instagramId.value = trimmed;
    await _storage.write('profile_instagram_id', trimmed);
    await _saveProfileToCloud();
  }

  Future<void> updateSnapId(String value) async {
    final trimmed = value.trim();
    snapId.value = trimmed;
    await _storage.write('profile_snap_id', trimmed);
    await _saveProfileToCloud();
  }

  Future<void> _saveProfileToCloud() async {
    final doc = _userDoc();
    if (doc == null) return;
    try {
      await doc.set({
        'profileDisplayName': profileDisplayName.value,
        'profileImagePath': profileImagePath.value,
        'profileEmail': profileEmail.value,
        'profileInstagramId': instagramId.value,
        'profileSnapId': snapId.value,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  void _onPlaybackStarted() {
    _playbackPopupDebounce?.cancel();
    _playbackPopupDebounce = Timer(const Duration(milliseconds: 300), () {
      if (currentSong.value != null && isPlaying.value) {
        Get.rawSnackbar(
          backgroundColor: const Color(0xFF4565F2),
          borderRadius: 16,
          margin: const EdgeInsets.all(16),
          snackPosition: SnackPosition.TOP,
          duration: const Duration(seconds: 3),
          messageText: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SongArtwork(
                  song: currentSong.value!,
                  size: 36,
                  radius: 10,
                  useLargeArtwork: true,
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Now Playing',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFDDE5FF),
                      ),
                    ),
                    Text(
                      currentSong.value!.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          mainButton: TextButton(
            onPressed: () {
              _playbackPopupDebounce?.cancel();
              Get.closeAllSnackbars();
              Get.to(() => const PlayerScreen(), routeName: '/PlayerScreen');
            },
            child: const Text(
              'OPEN',
              style: TextStyle(
                color: Color(0xFFEAFFDA),
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        );
      }
    });
  }

  void _bindPlayerStreams() {
    _playerStateSubscription = _audioPlayer.onPlayerStateChanged.listen((
      PlayerState state,
    ) {
      final wasPlaying = isPlaying.value;
      isPlaying.value = state == PlayerState.playing;
      if (!wasPlaying && isPlaying.value) {
        _onPlaybackStarted();
      }
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((
      Duration position,
    ) {
      currentPosition.value = position;
    });

    _durationSubscription = _audioPlayer.onDurationChanged.listen((
      Duration duration,
    ) {
      if (duration > Duration.zero) {
        totalDuration.value = duration;
      }
    });

    _completeSubscription = _audioPlayer.onPlayerComplete.listen((_) async {
      if (autoplayNextSong.value) {
        final bool isLastSong =
            currentPlaylist.isNotEmpty &&
            currentIndex.value == currentPlaylist.length - 1;
        if (isLastSong && !repeatPlaylist.value && !shuffleMode.value) {
          isPlaying.value = false;
          currentPosition.value = totalDuration.value;
          return;
        }
        await playNext();
      } else {
        isPlaying.value = false;
      }
    });
  }

  Future<List<SongModel>> _safeFetchSongs({
    required String term,
    int limit = 8,
  }) async {
    try {
      return await _apiService.fetchSongs(term: term, limit: limit);
    } catch (_) {
      return <SongModel>[];
    }
  }

  Future<void> _playCurrentSong() async {
    final song = currentSong.value;
    if (song == null) return;

    await _audioPlayer.stop();
    final localPath = downloadedSongPaths[song.id];
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (await file.exists()) {
        await _audioPlayer.play(DeviceFileSource(localPath));
        return;
      }
    }
    final source = UrlSource(song.previewUrl);
    await _audioPlayer.play(source);
  }

  Future<void> stopPlayback() async {
    await _audioPlayer.stop();
    isPlaying.value = false;
  }

  Duration _durationFromLabel(String value) {
    final List<String> parts = value.split(':');
    if (parts.length != 2) {
      return const Duration(seconds: 30);
    }

    final int minutes = int.tryParse(parts[0]) ?? 0;
    final int seconds = int.tryParse(parts[1]) ?? 30;
    return Duration(minutes: minutes, seconds: seconds);
  }

  final Map<String, List<String>> _lyricsLibrary = const {
    'Bol Do Na Zara': [
      'Ek baar zara, bol do na zara',
      'Jo hai dil mein, woh kehdo',
      'Bol do na zara, ek baar zara',
      'Aahon ko dil mein',
      'Roke nahi rukti',
      'Aankhon se baat karo',
      'Seedha dil tak pahuncho',
    ],
    'Kesariya': [
      'Kesariya tera ishq hai piya',
      'Rang jaaun jo main haath lagaun',
      'Din beete saara teri fikr mein',
      'Rain saari teri khair manaun',
      'Patjhad ke mausam mein bhi',
      'Rangi chanaron jaisi',
    ],
    'Apna Bana Le': [
      'Apna bana le piya',
      'Apna bana le piya',
      'Dil ke nagar mein',
      'Shehar tu basa le piya',
      'Chhoone se tere',
      'Haan tere haan se hi',
    ],
  };

  List<SongModel> get _fallbackTrendingSongs => const [
    SongModel(
      id: 'trend-1',
      title: 'Playback Nights',
      artist: 'Luna Verse',
      duration: '3:19',
      mood: 'Trending',
      accentColorHex: 0xFF4268F6,
      album: 'Playback Vol. 1',
      artworkUrl: '',
      previewUrl: '',
    ),
    SongModel(
      id: 'trend-2',
      title: 'City Lights',
      artist: 'Nova Pulse',
      duration: '2:58',
      mood: 'Trending',
      accentColorHex: 0xFF5C53CF,
      album: 'After Hours',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackBollywoodSongs => const [
    SongModel(
      id: 'bolly-1',
      title: 'Desi Heartbeat',
      artist: 'Playback Crew',
      duration: '3:25',
      mood: 'Bollywood',
      accentColorHex: 0xFF4268F6,
      album: 'Bollywood Glow',
      artworkUrl: '',
      previewUrl: '',
    ),
    SongModel(
      id: 'bolly-2',
      title: 'Dil Ki Baat',
      artist: 'Luma',
      duration: '3:12',
      mood: 'Bollywood',
      accentColorHex: 0xFF5C53CF,
      album: 'Bollywood Glow',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackRomanceSongs => const [
    SongModel(
      id: 'rom-1',
      title: 'Soft Promise',
      artist: 'Aster',
      duration: '3:44',
      mood: 'Romance',
      accentColorHex: 0xFF80DE4D,
      album: 'Velvet Hearts',
      artworkUrl: '',
      previewUrl: '',
    ),
    SongModel(
      id: 'rom-2',
      title: 'Moonline',
      artist: 'Nova Pulse',
      duration: '3:01',
      mood: 'Romance',
      accentColorHex: 0xFF3178F6,
      album: 'Velvet Hearts',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackAcousticSongs => const [
    SongModel(
      id: 'aco-1',
      title: 'Bare Strings',
      artist: 'River Ash',
      duration: '3:05',
      mood: 'Acoustic',
      accentColorHex: 0xFF4268F6,
      album: 'Wood & Air',
      artworkUrl: '',
      previewUrl: '',
    ),
    SongModel(
      id: 'aco-2',
      title: 'Quiet Morning',
      artist: 'Lina Vale',
      duration: '2:49',
      mood: 'Acoustic',
      accentColorHex: 0xFF80DE4D,
      album: 'Wood & Air',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackArijitSongs => const [
    SongModel(
      id: 'arijit-demo-1',
      title: 'Arijit Playlist',
      artist: 'Arijit Singh',
      duration: '3:30',
      mood: 'Bollywood',
      accentColorHex: 0xFF4268F6,
      album: 'Playback Picks',
      artworkUrl: '',
      previewUrl: '',
      isArijitTrack: true,
    ),
  ];

  List<SongModel> get _fallbackDarshanSongs => const [
    SongModel(
      id: 'darshan-demo-1',
      title: 'Darshan Playlist',
      artist: 'Darshan Raval',
      duration: '3:18',
      mood: 'Pop',
      accentColorHex: 0xFF5C53CF,
      album: 'Playback Picks',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackAtifSongs => const [
    SongModel(
      id: 'atif-demo-1',
      title: 'Atif Playlist',
      artist: 'Atif Aslam',
      duration: '3:26',
      mood: 'Romance',
      accentColorHex: 0xFF3178F6,
      album: 'Playback Picks',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackShreyaSongs => const [
    SongModel(
      id: 'shreya-demo-1',
      title: 'Shreya Playlist',
      artist: 'Shreya Ghoshal',
      duration: '3:22',
      mood: 'Melody',
      accentColorHex: 0xFF80DE4D,
      album: 'Playback Picks',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];

  List<SongModel> get _fallbackArmaanSongs => const [
    SongModel(
      id: 'armaan-demo-1',
      title: 'Armaan Playlist',
      artist: 'Armaan Malik',
      duration: '3:08',
      mood: 'Pop',
      accentColorHex: 0xFF4268F6,
      album: 'Playback Picks',
      artworkUrl: '',
      previewUrl: '',
    ),
  ];
}
