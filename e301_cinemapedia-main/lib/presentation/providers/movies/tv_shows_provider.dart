import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_repository_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final popularTvProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).getPopularTv(),
);

final topRatedTvProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).getTopRatedTv(),
);

final onTheAirTvProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).getOnTheAirTv(),
);

final airingTodayTvProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).getAiringTodayTv(),
);
