import 'package:audio_service/audio_service.dart';
import 'package:flutter_playback_music/controllers/songs_controllers.dart';
import 'package:get/get.dart';

class AudioServiceHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  final SongsController _controller = Get.find<SongsController>();
  final List<MediaItem> _queue = [];

  AudioServiceHandler() {
    _setupListeners();
  }

  void _setupListeners() {
    _controller.isPlaying.listen((playing) {
      final state = PlaybackState(
        controls: const [
          MediaControl.skipToPrevious,
          MediaControl.pause,
          MediaControl.stop,
          MediaControl.skipToNext,
        ],
        systemActions: const {MediaAction.seek},
        androidCompactActionIndices: const [0, 1, 3],
        processingState: AudioProcessingState.ready,
        playing: playing,
        updatePosition: _controller.currentPosition.value,
        bufferedPosition: _controller.currentPosition.value,
        speed: 1.0,
        queueIndex: _controller.currentIndex.value,
      );
      playbackState.add(state);
    });

    _controller.currentSong.listen((song) {
      if (song != null) {
        final item = MediaItem(
          id: song.id,
          album: song.album,
          title: song.title,
          artist: song.artist,
          duration: _controller.totalDuration.value,
        );
        mediaItem.add(item);

        _queue
          ..clear()
          ..addAll(
            _controller.currentPlaylist.map((s) => MediaItem(
                  id: s.id,
                  album: s.album,
                  title: s.title,
                  artist: s.artist,
                  duration: _controller.totalDuration.value,
                )),
          );
        queue.add(List.unmodifiable(_queue));
      }
    });
  }

  @override
  Future<void> play() => _controller.togglePlayback();

  @override
  Future<void> pause() => _controller.togglePlayback();

  @override
  Future<void> stop() => _controller.stopPlayback();

  @override
  Future<void> seek(Duration position) =>
      _controller.seekTo(position.inSeconds.toDouble());

  @override
  Future<void> skipToNext() => _controller.playNext();

  @override
  Future<void> skipToPrevious() => _controller.playPrevious();
}
