import 'package:dio/dio.dart';
import 'package:e301_cinemapedia/config/constants/environment.dart';
import 'package:e301_cinemapedia/domain/datasources/movies_datasource.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/domain/entities/media_search_results.dart';
import 'package:e301_cinemapedia/infrastructure/models/moviedb/credits_response.dart';

class MoviedbDatasource extends MoviesDatasource {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.themoviedb.org/3',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      queryParameters: {
        'api_key': Environment.theMovieDbKey,
        'language': 'es-MX',
      },
    ),
  );

  @override
  Future<List<Movie>> getNowPlaying({int page = 1}) async {
    final response = await dio.get(
      '/movie/now_playing',
      queryParameters: {'page': page},
    );

    return _jsonToMediaList(response.data);
  }

  @override
  Future<List<Movie>> getPopular({int page = 1}) async {
    final response = await dio.get(
      '/movie/popular',
      queryParameters: {'page': page},
    );

    return _jsonToMediaList(response.data);
  }

  @override
  Future<List<Movie>> getTopRated({int page = 1}) async {
    final response = await dio.get(
      '/movie/top_rated',
      queryParameters: {'page': page},
    );

    return _jsonToMediaList(response.data);
  }

  @override
  Future<List<Movie>> getUpcoming({int page = 1}) async {
    final response = await dio.get(
      '/movie/upcoming',
      queryParameters: {'page': page},
    );

    return _jsonToMediaList(response.data);
  }

  @override
  Future<List<Movie>> getPopularTv({int page = 1}) =>
      _getTvCategory('/tv/popular', page);

  @override
  Future<List<Movie>> getTopRatedTv({int page = 1}) =>
      _getTvCategory('/tv/top_rated', page);

  @override
  Future<List<Movie>> getOnTheAirTv({int page = 1}) =>
      _getTvCategory('/tv/on_the_air', page);

  @override
  Future<List<Movie>> getAiringTodayTv({int page = 1}) =>
      _getTvCategory('/tv/airing_today', page);

  Future<List<Movie>> _getTvCategory(String path, int page) async {
    final response = await dio.get(path, queryParameters: {'page': page});
    return _jsonToMediaList(response.data, defaultType: 'tv');
  }

  List<Movie> _jsonToMediaList(
    Map<String, dynamic> json, {
    String defaultType = 'movie',
  }) {
    final results = json['results'] as List<dynamic>? ?? [];
    return results
        .map((item) => item as Map<String, dynamic>)
        .where((item) => (item['poster_path'] as String? ?? '').isNotEmpty)
        .map(
          (item) => _mediaFromJson(
            item,
            type: item['media_type'] as String? ?? defaultType,
          ),
        )
        .toList();
  }

  @override
  Future<Movie> getMovieById(String id) async {
    final response = await dio.get('/movie/$id');
    if (response.statusCode != 200) {
      throw Exception('Movie with id: $id not found!!');
    }

    return _mediaFromJson(response.data, type: 'movie');
  }

  @override
  Future<List<Actor>> getMovieCast(String movieId) async {
    final response = await dio.get('/movie/$movieId/credits');
    return _jsonToCast(response.data);
  }

  @override
  Future<Movie> getTvById(String id) async {
    final response = await dio.get('/tv/$id');
    return _mediaFromJson(response.data, type: 'tv');
  }

  @override
  Future<List<Actor>> getTvCast(String tvId) async {
    final response = await dio.get('/tv/$tvId/credits');
    return _jsonToCast(response.data);
  }

  List<Actor> _jsonToCast(Map<String, dynamic> json) {
    final credits = CreditsResponse.fromJson(json);
    return credits.cast
        .where((member) => member.profilePath != null)
        .map(
          (member) => Actor(
            id: member.id,
            name: member.name,
            character: member.character,
            profilePath: 'https://image.tmdb.org/t/p/w500${member.profilePath}',
          ),
        )
        .toList();
  }

  @override
  Future<MediaSearchResults> search(String query, {String type = 'all'}) async {
    final path = switch (type) {
      'movie' => '/search/movie',
      'tv' => '/search/tv',
      'actor' => '/search/person',
      _ => '/search/multi',
    };
    final response = await dio.get(
      path,
      queryParameters: {'query': query, 'include_adult': false},
    );
    final results = response.data['results'] as List<dynamic>? ?? [];
    final media = <Movie>[];
    final actors = <Actor>[];
    for (final item in results) {
      final json = item as Map<String, dynamic>;
      final kind = json['media_type'] as String? ?? type;
      if (kind == 'person' || type == 'actor') {
        final knownFor = (json['known_for'] as List<dynamic>? ?? [])
            .map((work) => work['title'] ?? work['name'])
            .whereType<String>()
            .take(3)
            .join(', ');
        actors.add(
          Actor(
            id: json['id'] as int? ?? 0,
            name: json['name'] as String? ?? '',
            character: '',
            profilePath: _imageUrl(json['profile_path'] as String?),
            knownFor: knownFor,
          ),
        );
      } else if (kind == 'movie' || kind == 'tv') {
        media.add(_mediaFromJson(json, type: kind));
      }
    }
    return MediaSearchResults(media: media, actors: actors);
  }

  @override
  Future<List<Movie>> getActorCredits(String actorId) async {
    final response = await dio.get('/person/$actorId/combined_credits');
    final credits = response.data['cast'] as List<dynamic>? ?? [];
    return credits
        .where(
          (item) => item['media_type'] == 'movie' || item['media_type'] == 'tv',
        )
        .map(
          (item) => _mediaFromJson(
            item as Map<String, dynamic>,
            type: item['media_type'] as String,
          ),
        )
        .where((media) => media.posterPath.isNotEmpty)
        .toList();
  }

  @override
  Future<String?> getTrailer(String id, {String type = 'movie'}) async {
    final response = await dio.get('/$type/$id/videos');
    final videos = response.data['results'] as List<dynamic>? ?? [];
    final candidates = videos.where(
      (video) =>
          video['site'] == 'YouTube' &&
          (video['type'] == 'Trailer' || video['type'] == 'Teaser'),
    );
    final selected = candidates.cast<Map<String, dynamic>>().firstOrNull;
    final key = selected?['key'] as String?;
    return key == null ? null : 'https://www.youtube.com/watch?v=$key';
  }

  Movie _mediaFromJson(Map<String, dynamic> json, {required String type}) {
    final genres =
        json['genres'] as List<dynamic>? ??
        json['genre_ids'] as List<dynamic>? ??
        [];
    final dateText =
        (type == 'tv'
                ? json['first_air_date'] ?? json['release_date']
                : json['release_date'])
            as String? ??
        '';
    final parsedDate = DateTime.tryParse(dateText) ?? DateTime(1900);
    return Movie(
      adult: json['adult'] as bool? ?? false,
      backdropPath: _imageUrl(json['backdrop_path'] as String?, size: 'w780'),
      genreIds: genres
          .map(
            (genre) => genre is Map<String, dynamic>
                ? genre['name'].toString()
                : genre.toString(),
          )
          .toList(),
      id: json['id'] as int? ?? 0,
      originalLanguage: json['original_language'] as String? ?? '',
      originalTitle:
          (type == 'tv'
                  ? json['original_name'] ?? json['name']
                  : json['original_title'] ?? json['title'])
              as String? ??
          '',
      overview: json['overview'] as String? ?? '',
      popularity: (json['popularity'] as num?)?.toDouble() ?? 0,
      posterPath: _imageUrl(json['poster_path'] as String?),
      releaseDate: parsedDate,
      title:
          (type == 'tv'
                  ? json['name'] ?? json['title']
                  : json['title'] ?? json['name'])
              as String? ??
          'Sin título',
      video: json['video'] as bool? ?? false,
      voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0,
      voteCount: json['vote_count'] as int? ?? 0,
      mediaType: type,
    );
  }

  String _imageUrl(String? path, {String size = 'w500'}) =>
      path == null || path.isEmpty
      ? ''
      : 'https://image.tmdb.org/t/p/$size$path';
}
