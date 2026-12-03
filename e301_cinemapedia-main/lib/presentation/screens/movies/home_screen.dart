import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/config/helpers/media_error_message.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/initial_loading_provider.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_provider.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_slideshow_provider.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/tv_shows_provider.dart';
import 'package:e301_cinemapedia/presentation/screens/movies/discover_screen.dart';
import 'package:e301_cinemapedia/presentation/screens/movies/favorites_screen.dart';
import 'package:e301_cinemapedia/presentation/screens/movies/search_screen.dart';
import 'package:e301_cinemapedia/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerStatefulWidget {
  static const name = 'home-screen';

  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    ref.read(nowPlayingMoviesProvider.notifier).loadNextPage();
    ref.read(popularMoviesProvider.notifier).loadNextPage();
    ref.read(topRatedMoviesProvider.notifier).loadNextPage();
    ref.read(upcomingMoviesProvider.notifier).loadNextPage();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _HomeFeed(),
      const SearchScreen(inTab: true),
      const DiscoverScreen(),
      const FavoritesScreen(inTab: true),
    ];
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: CustomBottomNavigation(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _HomeFeed extends ConsumerWidget {
  const _HomeFeed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(initialLoadingProvider)) return const FullScreenLoader();

    final nowPlaying = ref.watch(nowPlayingMoviesProvider);
    final popular = ref.watch(popularMoviesProvider);
    final topRated = ref.watch(topRatedMoviesProvider);
    final upcoming = ref.watch(upcomingMoviesProvider);
    final slideshow = ref.watch(moviesSlideshowProvider);
    final catalogError =
        ref.read(nowPlayingMoviesProvider.notifier).error ??
        ref.read(popularMoviesProvider.notifier).error ??
        ref.read(topRatedMoviesProvider.notifier).error ??
        ref.read(upcomingMoviesProvider.notifier).error;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          expandedHeight: 76,
          flexibleSpace: const FlexibleSpaceBar(title: CustomAppbar()),
        ),
        SliverToBoxAdapter(
          child: Column(
            children: [
              if (catalogError != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                  child: Text(
                    'Parte del catálogo no pudo cargarse. ${mediaErrorMessage(catalogError)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              MoviesSlideshow(movies: slideshow),
              MovieHorizontalListview(
                movies: nowPlaying,
                title: 'En cartelera',
                subtitle: 'Películas',
                loadNextPage: () =>
                    ref.read(nowPlayingMoviesProvider.notifier).loadNextPage(),
              ),
              MovieHorizontalListview(
                movies: popular,
                title: 'Películas populares',
                loadNextPage: () =>
                    ref.read(popularMoviesProvider.notifier).loadNextPage(),
              ),
              MovieHorizontalListview(
                movies: topRated,
                title: 'Favoritas del público',
                subtitle: 'Mejor valoradas',
                loadNextPage: () =>
                    ref.read(topRatedMoviesProvider.notifier).loadNextPage(),
              ),
              _TvSection(
                title: 'Series populares',
                movies: ref.watch(popularTvProvider),
              ),
              _TvSection(
                title: 'Series mejor valoradas',
                movies: ref.watch(topRatedTvProvider),
              ),
              MovieHorizontalListview(
                movies: upcoming,
                title: 'Próximamente',
                subtitle: 'Estrenos',
                loadNextPage: () =>
                    ref.read(upcomingMoviesProvider.notifier).loadNextPage(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TvSection extends StatelessWidget {
  final String title;
  final AsyncValue<List<Movie>> movies;

  const _TvSection({required this.title, required this.movies});

  @override
  Widget build(BuildContext context) {
    return movies.when(
      loading: () => const SizedBox(
        height: 190,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stackTrace) => Padding(
        padding: const EdgeInsets.all(20),
        child: Text(mediaErrorMessage(error)),
      ),
      data: (items) => MovieHorizontalListview(movies: items, title: title),
    );
  }
}
