import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/presentation/providers/providers.dart';
import 'package:flutter_riverpod/legacy.dart';

final actorsByMovieProvider =
    StateNotifierProvider<ActorsByMovieNotifier, Map<String, List<Actor>>>((
      ref,
    ) {
      final movieRepository = ref.watch(movieRepositoryProvider);
      return ActorsByMovieNotifier(
        getMediaCast: (id, type) => type == 'tv'
            ? movieRepository.getTvCast(id)
            : movieRepository.getMovieCast(id),
      );
    });

typedef GetMediaCastCallback =
    Future<List<Actor>> Function(String mediaId, String type);

class ActorsByMovieNotifier extends StateNotifier<Map<String, List<Actor>>> {
  final GetMediaCastCallback getMediaCast;

  ActorsByMovieNotifier({required this.getMediaCast}) : super({});

  String key(String id, String type) => '$type:$id';

  Future<void> loadCast(String mediaId, {String type = 'movie'}) async {
    final mediaKey = key(mediaId, type);
    if (state[mediaKey] != null) return;
    try {
      final cast = await getMediaCast(mediaId, type);
      state = {...state, mediaKey: cast};
    } catch (_) {
      state = {...state, mediaKey: const <Actor>[]};
    }
  }
}
