import 'package:e301_cinemapedia/presentation/screens/screens.dart';
import 'package:go_router/go_router.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      name: HomeScreen.name,
      builder: (context, state) => HomeScreen(),
    ),
    GoRoute(
      path: '/movie/:id',
      name: MovieScreen.name,
      builder: (context, state) {
        final movieId = state.pathParameters['id'] ?? 'no-id';
        return MovieScreen(movieId: movieId);
      },
    ),
    GoRoute(
      path: '/tv/:id',
      name: 'tv-screen',
      builder: (context, state) => MovieScreen(
        movieId: state.pathParameters['id'] ?? 'no-id',
        mediaType: 'tv',
      ),
    ),
    GoRoute(
      path: '/search',
      name: 'search-screen',
      builder: (context, state) => const SearchScreen(),
    ),
    GoRoute(
      path: '/login',
      name: 'auth-screen',
      builder: (context, state) => const AuthScreen(),
    ),
    GoRoute(
      path: '/actor/:id',
      name: 'actor-screen',
      builder: (context, state) => ActorScreen(
        actorId: state.pathParameters['id'] ?? 'no-id',
        actorName: state.uri.queryParameters['name'] ?? 'Filmografía',
      ),
    ),
  ],
);
