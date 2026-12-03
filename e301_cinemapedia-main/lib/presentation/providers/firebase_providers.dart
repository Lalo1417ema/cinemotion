import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:e301_cinemapedia/domain/entities/media_comment.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firebaseAuthProvider = Provider<FirebaseAuth?>((ref) {
  return Firebase.apps.isEmpty ? null : FirebaseAuth.instance;
});

final firestoreProvider = Provider<FirebaseFirestore?>((ref) {
  return Firebase.apps.isEmpty ? null : FirebaseFirestore.instance;
});

final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider)?.authStateChanges() ??
      Stream<User?>.value(null);
});

String mediaDocumentId(Movie media) => '${media.mediaType}_${media.id}';

final isFavoriteProvider = StreamProvider.family<bool, Movie>((ref, media) {
  ref.watch(authStateProvider);
  final auth = ref.watch(firebaseAuthProvider);
  final firestore = ref.watch(firestoreProvider);
  final user = auth?.currentUser;
  if (user == null || firestore == null) return Stream<bool>.value(false);
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('favorites')
      .doc(mediaDocumentId(media))
      .snapshots()
      .map((snapshot) => snapshot.exists);
});

final favoritesProvider = StreamProvider<List<Movie>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  final firestore = ref.watch(firestoreProvider);
  if (user == null || firestore == null) {
    return Stream<List<Movie>>.value(const []);
  }
  return firestore
      .collection('users')
      .doc(user.uid)
      .collection('favorites')
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((document) => _movieFromJson(document.data()))
            .toList(),
      );
});

final mediaCommentsProvider = StreamProvider.family<List<MediaComment>, String>(
  (ref, mediaKey) {
    final firestore = ref.watch(firestoreProvider);
    if (firestore == null) return Stream<List<MediaComment>>.value(const []);
    return firestore
        .collection('media')
        .doc(mediaKey)
        .collection('comments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) => MediaComment(
                  id: document.id,
                  userId: document.data()['userId'] as String? ?? '',
                  userName: document.data()['userName'] as String? ?? 'Usuario',
                  text: document.data()['text'] as String? ?? '',
                  createdAt:
                      (document.data()['createdAt'] as Timestamp?)?.toDate() ??
                      DateTime.now(),
                ),
              )
              .toList(),
        );
  },
);

Map<String, dynamic> movieToJson(Movie media) => {
  'id': media.id,
  'mediaType': media.mediaType,
  'title': media.title,
  'originalTitle': media.originalTitle,
  'overview': media.overview,
  'posterPath': media.posterPath,
  'backdropPath': media.backdropPath,
  'genreIds': media.genreIds,
  'releaseDate': media.releaseDate.toIso8601String(),
  'voteAverage': media.voteAverage,
  'popularity': media.popularity,
};

Movie _movieFromJson(Map<String, dynamic> data) => Movie(
  adult: false,
  backdropPath: data['backdropPath'] as String? ?? '',
  genreIds: List<String>.from(data['genreIds'] as List? ?? const []),
  id: data['id'] as int? ?? 0,
  originalLanguage: '',
  originalTitle: data['originalTitle'] as String? ?? '',
  overview: data['overview'] as String? ?? '',
  popularity: (data['popularity'] as num?)?.toDouble() ?? 0,
  posterPath: data['posterPath'] as String? ?? '',
  releaseDate:
      DateTime.tryParse(data['releaseDate'] as String? ?? '') ?? DateTime(1900),
  title: data['title'] as String? ?? '',
  video: false,
  voteAverage: (data['voteAverage'] as num?)?.toDouble() ?? 0,
  voteCount: 0,
  mediaType: data['mediaType'] as String? ?? 'movie',
);
