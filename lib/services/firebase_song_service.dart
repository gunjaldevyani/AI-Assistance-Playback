import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseSongService {
  FirebaseFirestore? _firestore;

  FirebaseFirestore? get firestore {
    try {
      _firestore ??= FirebaseFirestore.instance;
      return _firestore;
    } catch (_) {
      return null;
    }
  }

  Future<void> addSong({
    required String title,
    required String artist,
    required String album,
    required String imageUrl,
    required String audioUrl,
  }) async {
    final store = firestore;
    if (store == null) return;
    await store.collection('songs').add({
      'title': title,
      'artist': artist,
      'album': album,
      'imageUrl': imageUrl,
      'audioUrl': audioUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getSongs() {
    final store = firestore;
    if (store == null) {
      return const Stream.empty();
    }
    return store.collection('songs').snapshots();
  }

  Future<void> deleteSong(String docId) async {
    final store = firestore;
    if (store == null) return;
    await store.collection('songs').doc(docId).delete();
  }

  Future<void> updateSong(String docId, String title) async {
    final store = firestore;
    if (store == null) return;
    await store.collection('songs').doc(docId).update({'title': title});
  }
}
