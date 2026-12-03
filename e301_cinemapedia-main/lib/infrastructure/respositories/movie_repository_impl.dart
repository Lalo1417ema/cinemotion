import 'package:e301_cinemapedia/domain/datasources/movies_datasource.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/domain/entities/media_search_results.dart';
import 'package:e301_cinemapedia/domain/repositories/movies_repository.dart';

class MovieRepositoryImpl extends MoviesRepository {
  final MoviesDatasource datasource;

  MovieRepositoryImpl(this.datasource);

  @override
  Future<List<Movie>> getNowPlaying({int page = 1}) {
    return datasource.getNowPlaying(page: page);
  }

  @override
  Future<List<Movie>> getPopular({int page = 1}) {
    return datasource.getPopular(page: page);
  }

  @override
  Future<List<Movie>> getTopRated({int page = 1}) {
    return datasource.getTopRated(page: page);
  }

  @override
  Future<List<Movie>> getUpcoming({int page = 1}) {
    return datasource.getUpcoming(page: page);
  }

  @override
  Future<Movie> getMovieById(String id) {
    return datasource.getMovieById(id);
  }

  @override
  Future<List<Actor>> getMovieCast(String movieId) {
    return datasource.getMovieCast(movieId);
  }

  @override
  Future<List<Movie>> getPopularTv({int page = 1}) =>
      datasource.getPopularTv(page: page);

  @override
  Future<List<Movie>> getTopRatedTv({int page = 1}) =>
      datasource.getTopRatedTv(page: page);

  @override
  Future<List<Movie>> getOnTheAirTv({int page = 1}) =>
      datasource.getOnTheAirTv(page: page);

  @override
  Future<List<Movie>> getAiringTodayTv({int page = 1}) =>
      datasource.getAiringTodayTv(page: page);

  @override
  Future<Movie> getTvById(String id) => datasource.getTvById(id);

  @override
  Future<List<Actor>> getTvCast(String tvId) => datasource.getTvCast(tvId);

  @override
  Future<MediaSearchResults> search(String query, {String type = 'all'}) =>
      datasource.search(query, type: type);

  @override
  Future<List<Movie>> getActorCredits(String actorId) =>
      datasource.getActorCredits(actorId);

  @override
  Future<String?> getTrailer(String id, {String type = 'movie'}) =>
      datasource.getTrailer(id, type: type);
}
