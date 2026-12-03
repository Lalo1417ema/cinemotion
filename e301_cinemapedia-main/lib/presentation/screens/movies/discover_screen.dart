import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/config/helpers/media_error_message.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_provider.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/tv_shows_provider.dart';
import 'package:e301_cinemapedia/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  const DiscoverScreen({super.key});

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  bool _isTv = false;
  int _categoryIndex = 0;

  @override
  Widget build(BuildContext context) {
    final categories = _isTv
        ? ['Populares', 'Mejor valoradas', 'En emisión', 'Hoy']
        : ['Populares', 'Mejor valoradas', 'En cartelera', 'Próximamente'];
    final movies = _loadCategory();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Text(
              'Sugerencias',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              'Encuentra tu próxima película o TV Show.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Películas')),
                ButtonSegment(value: true, label: Text('TV Shows')),
              ],
              selected: {_isTv},
              onSelectionChanged: (selection) => setState(() {
                _isTv = selection.first;
                _categoryIndex = 0;
              }),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) => ChoiceChip(
                label: Text(categories[index]),
                selected: _categoryIndex == index,
                onSelected: (_) => setState(() => _categoryIndex = index),
              ),
            ),
          ),
          Expanded(
            child: movies.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text(mediaErrorMessage(error))),
              data: (items) => items.isEmpty
                  ? const Center(child: Text('No hay títulos para mostrar.'))
                  : MediaGrid(items: items),
            ),
          ),
        ],
      ),
    );
  }

  AsyncValue<List<Movie>> _loadCategory() {
    if (_isTv) {
      return switch (_categoryIndex) {
        1 => ref.watch(topRatedTvProvider),
        2 => ref.watch(onTheAirTvProvider),
        3 => ref.watch(airingTodayTvProvider),
        _ => ref.watch(popularTvProvider),
      };
    }

    switch (_categoryIndex) {
      case 1:
        final items = ref.watch(topRatedMoviesProvider);
        final notifier = ref.read(topRatedMoviesProvider.notifier);
        return _moviesResult(items, notifier);
      case 2:
        final items = ref.watch(nowPlayingMoviesProvider);
        final notifier = ref.read(nowPlayingMoviesProvider.notifier);
        return _moviesResult(items, notifier);
      case 3:
        final items = ref.watch(upcomingMoviesProvider);
        final notifier = ref.read(upcomingMoviesProvider.notifier);
        return _moviesResult(items, notifier);
      default:
        final items = ref.watch(popularMoviesProvider);
        final notifier = ref.read(popularMoviesProvider.notifier);
        return _moviesResult(items, notifier);
    }
  }

  AsyncValue<List<Movie>> _moviesResult(
    List<Movie> items,
    MoviesNotifier notifier,
  ) {
    if (items.isEmpty && notifier.error != null) {
      return AsyncError(notifier.error!, StackTrace.current);
    }
    if (items.isEmpty && !notifier.hasLoaded) {
      notifier.loadNextPage();
      return const AsyncLoading();
    }
    return AsyncData(items);
  }
}
