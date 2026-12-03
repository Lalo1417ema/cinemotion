import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/domain/entities/media_search_results.dart';

abstract class MoviesRepository {
  Future<List<Movie>> getNowPlaying({int page = 1});

  Future<List<Movie>> getPopular({int page = 1});

  Future<List<Movie>> getTopRated({int page = 1});

  Future<List<Movie>> getUpcoming({int page = 1});

  Future<Movie> getMovieById(String id);

  Future<List<Actor>> getMovieCast(String movieId);

  Future<List<Movie>> getPopularTv({int page = 1});

  Future<List<Movie>> getTopRatedTv({int page = 1});

  Future<List<Movie>> getOnTheAirTv({int page = 1});

  Future<List<Movie>> getAiringTodayTv({int page = 1});

  Future<Movie> getTvById(String id);

  Future<List<Actor>> getTvCast(String tvId);

  Future<MediaSearchResults> search(String query, {String type = 'all'});

  Future<List<Movie>> getActorCredits(String actorId);

  Future<String?> getTrailer(String id, {String type = 'movie'});
}
