import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/presentation/providers/providers.dart';
import 'package:flutter_riverpod/legacy.dart';

final movieInfoProvider =
    StateNotifierProvider<MovieMapNotifier, Map<String, Movie>>((ref) {
      final movieRepository = ref.watch(movieRepositoryProvider);
      return MovieMapNotifier(
        getMovie: (id, type) => type == 'tv'
            ? movieRepository.getTvById(id)
            : movieRepository.getMovieById(id),
      );
    });

/*
  '56789': Movie(...),
  '65657': Movie(...),
  ...
*/

typedef GetMovieCallback = Future<Movie> Function(String mediaId, String type);

class MovieMapNotifier extends StateNotifier<Map<String, Movie>> {
  final GetMovieCallback getMovie;

  MovieMapNotifier({required this.getMovie}) : super({});

  String key(String id, String type) => '$type:$id';

  Future<void> loadMovie(String mediaId, {String type = 'movie'}) async {
    final mediaKey = key(mediaId, type);
    if (state[mediaKey] != null) return;

    final movie = await getMovie(mediaId, type);
    state = {...state, mediaKey: movie};
  }
}
