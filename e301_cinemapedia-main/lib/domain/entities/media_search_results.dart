import 'package:cinemotion/domain/entities/actor.dart';
import 'package:cinemotion/domain/entities/movie.dart';

class MediaSearchResults {
  final List<Movie> media;
  final List<Actor> actors;

  const MediaSearchResults({required this.media, required this.actors});
}
