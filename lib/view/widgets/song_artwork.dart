import 'package:flutter/material.dart';

import '../../models/song_models.dart';
import 'playback_logo.dart';

class SongArtwork extends StatelessWidget {
  const SongArtwork({
    super.key,
    required this.song,
    required this.size,
    this.radius = 18,
    this.useLargeArtwork = false,
  });

  final SongModel song;
  final double size;
  final double radius;
  final bool useLargeArtwork;

  @override
  Widget build(BuildContext context) {
    final String artworkUrl = useLargeArtwork
        ? song.artworkUrl.replaceAll('100x100bb', '600x600bb')
        : song.artworkUrl;

    if (song.artworkUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          artworkUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _FallbackArtwork(
            song: song,
            size: size,
            radius: radius,
          ),
        ),
      );
    }

    return _FallbackArtwork(song: song, size: size, radius: radius);
  }
}

class _FallbackArtwork extends StatelessWidget {
  const _FallbackArtwork({
    required this.song,
    required this.size,
    required this.radius,
  });

  final SongModel song;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(song.accentColorHex),
            const Color(0xFF89E050),
          ],
        ),
      ),
      child: Center(
        child: size > 72
            ? PlaybackLogo(size: size * 0.42)
            : Icon(
                Icons.graphic_eq_rounded,
                color: Colors.white,
                size: size * 0.42,
              ),
      ),
    );
  }
}
