import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../models/song_models.dart';

class ApiService {
  static const List<int> _accentColors = [
    0xFF4268F6,
    0xFF5C53CF,
    0xFF80DE4D,
    0xFF3178F6,
  ];

  Future<List<SongModel>> fetchSongs({
    required String term,
    int limit = 10,
    String? artistTag,
  }) async {
    final Uri uri = Uri.https('itunes.apple.com', '/search', {
      'term': term,
      'media': 'music',
      'entity': 'song',
      'limit': '$limit',
      'country': 'IN',
    });

    final http.Response response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Failed to load songs');
    }

    final Map<String, dynamic> data =
        jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> results = data['results'] as List<dynamic>? ?? [];

    return results
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> item) {
          final int index = results.indexOf(item);
          return SongModel(
            id: (item['trackId'] ?? item['collectionId'] ?? '$index')
                .toString(),
            title: (item['trackName'] ?? 'Unknown Title').toString(),
            artist: (item['artistName'] ?? 'Unknown Artist').toString(),
            duration: _formatDuration(item['trackTimeMillis'] as int?),
            mood: (item['primaryGenreName'] ?? 'Music').toString(),
            accentColorHex: _accentColors[index % _accentColors.length],
            album: (item['collectionName'] ?? 'Single').toString(),
            artworkUrl: (item['artworkUrl100'] ?? item['artworkUrl60'] ?? '')
                .toString(),
            previewUrl: (item['previewUrl'] ?? '').toString(),
            isArijitTrack: artistTag == 'Arijit Singh',
          );
        })
        .where((SongModel song) => song.hasPreview)
        .toList();
  }

  void sendPhoneCode({
    required String phoneNumber,
    required String countryCode,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onError,
  }) {
    FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: '+$countryCode$phoneNumber',
      timeout: const Duration(seconds: 60),
      verificationCompleted: (PhoneAuthCredential credential) async {
        await FirebaseAuth.instance.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException exception) {
        onError(exception.message ?? 'Unable to send code');
      },
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (String verificationId) {
        onCodeSent(verificationId, null);
      },
    );
  }

  Future<void> verifyPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final PhoneAuthCredential credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  static String _formatDuration(int? milliseconds) {
    if (milliseconds == null || milliseconds <= 0) {
      return '0:30';
    }

    final Duration duration = Duration(milliseconds: milliseconds);
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds.remainder(60);
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
