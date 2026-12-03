import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/presentation/providers/firebase_providers.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserMediaRepository {
  final FirebaseAuth? auth;
  final FirebaseFirestore? firestore;

  const UserMediaRepository({required this.auth, required this.firestore});

  bool get isConfigured => auth != null && firestore != null;

  Future<void> toggleFavorite(Movie media) async {
    final user = auth?.currentUser;
    final database = firestore;
    if (user == null || database == null) {
      throw StateError('Inicia sesión para guardar tus favoritos.');
    }

    final favorite = database
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(mediaDocumentId(media));
    if ((await favorite.get()).exists) {
      await favorite.delete();
    } else {
      await favorite.set(movieToJson(media));
    }
  }

  Future<void> addComment(Movie media, String text) async {
    final user = auth?.currentUser;
    final database = firestore;
    if (user == null || database == null) {
      throw StateError('Inicia sesión para comentar.');
    }
    await database
        .collection('media')
        .doc(mediaDocumentId(media))
        .collection('comments')
        .add({
          'userId': user.uid,
          'userName': user.displayName ?? user.email ?? 'Usuario',
          'text': text,
          'createdAt': FieldValue.serverTimestamp(),
        });
  }
}
