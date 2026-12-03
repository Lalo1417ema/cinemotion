import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/config/helpers/media_error_message.dart';
import 'package:e301_cinemapedia/domain/entities/media_comment.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/infrastructure/repositories/user_media_repository.dart';
import 'package:e301_cinemapedia/presentation/providers/firebase_providers.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_repository_provider.dart';
import 'package:e301_cinemapedia/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

class MovieScreen extends ConsumerStatefulWidget {
  static const name = 'movie-screen';

  final String movieId;
  final String mediaType;

  const MovieScreen({
    super.key,
    required this.movieId,
    this.mediaType = 'movie',
  });

  @override
  ConsumerState<MovieScreen> createState() => _MovieScreenState();
}

class _MovieScreenState extends ConsumerState<MovieScreen> {
  late final Future<Movie> _mediaFuture;
  late final Future<List<Actor>> _castFuture;

  @override
  void initState() {
    super.initState();
    final repository = ref.read(movieRepositoryProvider);
    _mediaFuture = widget.mediaType == 'tv'
        ? repository.getTvById(widget.movieId)
        : repository.getMovieById(widget.movieId);
    _castFuture = widget.mediaType == 'tv'
        ? repository.getTvCast(widget.movieId)
        : repository.getMovieCast(widget.movieId);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Movie>(
      future: _mediaFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(mediaErrorMessage(snapshot.error!)),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return FutureBuilder<List<Actor>>(
          future: _castFuture,
          builder: (context, castSnapshot) => Scaffold(
            body: CustomScrollView(
              slivers: [
                _MediaSliverAppBar(media: snapshot.data!),
                SliverToBoxAdapter(
                  child: _MediaDetail(
                    media: snapshot.data!,
                    cast: castSnapshot.data ?? const [],
                    castError: castSnapshot.error,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MediaSliverAppBar extends StatelessWidget {
  final Movie media;

  const _MediaSliverAppBar({required this.media});

  @override
  Widget build(BuildContext context) {
    final image = media.backdropPath.isNotEmpty
        ? media.backdropPath
        : media.posterPath;
    return SliverAppBar(
      expandedHeight: MediaQuery.sizeOf(context).height * 0.48,
      pinned: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          media.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(shadows: [Shadow(blurRadius: 12)]),
        ),
        background: Stack(
          fit: StackFit.expand,
          children: [
            if (image.isNotEmpty)
              Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const _MediaPlaceholder(),
              )
            else
              const _MediaPlaceholder(),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black12,
                    Colors.transparent,
                    Color(0xee0c1118),
                  ],
                  stops: [0, 0.45, 1],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaDetail extends ConsumerWidget {
  final Movie media;
  final List<Actor> cast;
  final Object? castError;

  const _MediaDetail({
    required this.media,
    required this.cast,
    required this.castError,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textStyle = Theme.of(context).textTheme;
    final favoriteState = ref.watch(isFavoriteProvider(media));
    final user = ref.watch(firebaseAuthProvider)?.currentUser;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(media.title, style: textStyle.headlineSmall),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xffffc857)),
              const SizedBox(width: 4),
              Text(media.voteAverage.toStringAsFixed(1)),
              const SizedBox(width: 14),
              Text(
                media.releaseDate.year > 1900
                    ? '${media.releaseDate.year}'
                    : 'Fecha no disponible',
              ),
              const SizedBox(width: 12),
              Chip(
                label: Text(media.mediaType == 'tv' ? 'TV SHOW' : 'PELÍCULA'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (media.genreIds.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: media.genreIds
                  .map((genre) => Chip(label: Text(genre)))
                  .toList(),
            ),
          const SizedBox(height: 10),
          Text(
            media.overview.isEmpty
                ? 'Sin sinopsis disponible.'
                : media.overview,
            style: textStyle.bodyLarge?.copyWith(height: 1.5),
          ),
          if (castError != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'No se pudo cargar el reparto. ${mediaErrorMessage(castError!)}',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => _openTrailer(context, ref),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Ver tráiler'),
              ),
              OutlinedButton.icon(
                onPressed: () => _toggleFavorite(context, ref, user != null),
                icon: Icon(
                  favoriteState.asData?.value == true
                      ? Icons.favorite
                      : Icons.favorite_border,
                ),
                label: Text(
                  favoriteState.asData?.value == true
                      ? 'En favoritos'
                      : 'Agregar a favoritos',
                ),
              ),
            ],
          ),
          if (favoriteState.hasError)
            Text(
              'No se pudo consultar favoritos: ${favoriteState.error}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (cast.isNotEmpty) ...[
            const SizedBox(height: 26),
            Text('Reparto', style: textStyle.titleLarge),
            SizedBox(
              height: 280,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: cast.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) => ActorCard(actor: cast[index]),
              ),
            ),
          ],
          const SizedBox(height: 16),
          _CommentsSection(media: media),
        ],
      ),
    );
  }

  Future<void> _openTrailer(BuildContext context, WidgetRef ref) async {
    try {
      final url = await ref
          .read(movieRepositoryProvider)
          .getTrailer(media.id.toString(), type: media.mediaType);
      if (!context.mounted) return;
      if (url == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No hay tráiler disponible para este título.'),
          ),
        );
        return;
      }
      final launched = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        throw StateError('No se pudo abrir el tráiler.');
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(mediaErrorMessage(error))));
      }
    }
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    WidgetRef ref,
    bool signedIn,
  ) async {
    if (!signedIn) {
      context.push('/login');
      return;
    }
    try {
      final repository = UserMediaRepository(
        auth: ref.read(firebaseAuthProvider),
        firestore: ref.read(firestoreProvider),
      );
      await repository.toggleFavorite(media);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo actualizar favoritos: $error')),
        );
      }
    }
  }
}

class _CommentsSection extends ConsumerStatefulWidget {
  final Movie media;

  const _CommentsSection({required this.media});

  @override
  ConsumerState<_CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<_CommentsSection> {
  final _commentController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(firebaseAuthProvider)?.currentUser;
    final commentState = ref.watch(
      mediaCommentsProvider(mediaDocumentId(widget.media)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Comentarios', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        if (user == null)
          TextButton.icon(
            onPressed: () => context.push('/login'),
            icon: const Icon(Icons.login),
            label: const Text('Inicia sesión para dejar un comentario'),
          )
        else
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _commentController,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    hintText: 'Comparte tu opinión…',
                    counterText: '',
                  ),
                ),
              ),
              IconButton(
                onPressed: _isSending ? null : _sendComment,
                icon: _isSending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.send),
              ),
            ],
          ),
        const SizedBox(height: 8),
        commentState.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) =>
              Text('No se pudieron cargar comentarios: $error'),
          data: (comments) => comments.isEmpty
              ? const Text('Sé la primera persona en comentar.')
              : Column(
                  children: comments
                      .map((comment) => _CommentTile(comment: comment))
                      .toList(),
                ),
        ),
      ],
    );
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    setState(() => _isSending = true);
    try {
      await UserMediaRepository(
        auth: ref.read(firebaseAuthProvider),
        firestore: ref.read(firestoreProvider),
      ).addComment(widget.media, text);
      _commentController.clear();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo publicar el comentario: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
}

class _CommentTile extends StatelessWidget {
  final MediaComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
      title: Text(comment.userName),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(comment.text),
      ),
      trailing: Text(
        DateFormat.MMMd('es').format(comment.createdAt),
        style: Theme.of(context).textTheme.labelSmall,
      ),
    ),
  );
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    alignment: Alignment.center,
    child: const Icon(Icons.movie_outlined, size: 60),
  );
}
