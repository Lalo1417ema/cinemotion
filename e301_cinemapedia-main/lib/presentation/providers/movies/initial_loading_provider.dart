import 'package:e301_cinemapedia/presentation/providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final initialLoadingProvider = Provider<bool>((ref) {
  ref.watch(nowPlayingMoviesProvider);
  ref.watch(popularMoviesProvider);
  ref.watch(topRatedMoviesProvider);
  ref.watch(upcomingMoviesProvider);

  return !ref.read(nowPlayingMoviesProvider.notifier).hasLoaded ||
      !ref.read(popularMoviesProvider.notifier).hasLoaded ||
      !ref.read(topRatedMoviesProvider.notifier).hasLoaded ||
      !ref.read(upcomingMoviesProvider.notifier).hasLoaded;
});
