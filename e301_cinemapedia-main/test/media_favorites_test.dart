import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/presentation/providers/firebase_providers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('movie and TV favorites with the same TMDB id stay separate', () {
    final movie = _media(id: 42, type: 'movie');
    final show = _media(id: 42, type: 'tv');

    expect(mediaDocumentId(movie), 'movie_42');
    expect(mediaDocumentId(show), 'tv_42');
    expect(mediaDocumentId(movie), isNot(equals(mediaDocumentId(show))));
  });
}

Movie _media({required int id, required String type}) => Movie(
  adult: false,
  backdropPath: '',
  genreIds: const [],
  id: id,
  originalLanguage: 'es',
  originalTitle: 'Título',
  overview: '',
  popularity: 0,
  posterPath: '',
  releaseDate: DateTime(2026),
  title: 'Título',
  video: false,
  voteAverage: 0,
  voteCount: 0,
  mediaType: type,
);
