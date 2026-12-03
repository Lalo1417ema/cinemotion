import 'package:e301_cinemapedia/domain/entities/actor.dart';
import 'package:e301_cinemapedia/config/helpers/media_error_message.dart';
import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:e301_cinemapedia/domain/entities/media_search_results.dart';
import 'package:e301_cinemapedia/presentation/providers/movies/movies_repository_provider.dart';
import 'package:e301_cinemapedia/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final bool inTab;

  const SearchScreen({super.key, this.inTab = false});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _queryController = TextEditingController();
  String _type = 'all';
  bool _isLoading = false;
  String? _error;
  MediaSearchResults? _results;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _queryController.text.trim();
    if (query.isEmpty) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(movieRepositoryProvider)
          .search(query, type: _type);
      if (mounted) setState(() => _results = result);
    } catch (error) {
      if (mounted) {
        setState(() => _error = mediaErrorMessage(error));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.inTab)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'Buscar',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _queryController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  decoration: const InputDecoration(
                    hintText: 'Película, serie o actor',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _isLoading ? null : _search,
                icon: const Icon(Icons.arrow_forward),
                tooltip: 'Buscar',
              ),
            ],
          ),
        ),
        SizedBox(
          height: 48,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChip(
                label: 'Todo',
                value: 'all',
                selected: _type,
                onSelected: _selectType,
              ),
              _FilterChip(
                label: 'Películas',
                value: 'movie',
                selected: _type,
                onSelected: _selectType,
              ),
              _FilterChip(
                label: 'TV Shows',
                value: 'tv',
                selected: _type,
                onSelected: _selectType,
              ),
              _FilterChip(
                label: 'Actores',
                value: 'actor',
                selected: _type,
                onSelected: _selectType,
              ),
            ],
          ),
        ),
        if (_isLoading)
          const LinearProgressIndicator()
        else if (_error != null)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          )
        else if (_results == null)
          const Expanded(
            child: Center(
              child: Text('Busca entre películas, series y actores.'),
            ),
          )
        else if (_results!.media.isEmpty && _results!.actors.isEmpty)
          const Expanded(
            child: Center(child: Text('No encontramos resultados.')),
          )
        else
          Expanded(
            child: ListView(
              children: [
                if (_results!.actors.isNotEmpty) ...[
                  const _ResultHeader(title: 'Personas'),
                  ..._results!.actors.map(
                    (actor) => _ActorResult(actor: actor),
                  ),
                ],
                if (_results!.media.isNotEmpty) ...[
                  const _ResultHeader(title: 'Películas y series'),
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.68,
                    child: MediaGrid(items: _results!.media),
                  ),
                ],
              ],
            ),
          ),
      ],
    );

    if (widget.inTab) return SafeArea(child: content);
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar en CineMotion')),
      body: SafeArea(child: content),
    );
  }

  void _selectType(String type) {
    setState(() => _type = type);
    if (_queryController.text.trim().isNotEmpty) _search();
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onSelected;

  const _FilterChip({
    required this.label,
    required this.value,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: selected == value,
      onSelected: (_) => onSelected(value),
    ),
  );
}

class _ResultHeader extends StatelessWidget {
  final String title;

  const _ResultHeader({required this.title});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge),
  );
}

class _ActorResult extends StatelessWidget {
  final Actor actor;

  const _ActorResult({required this.actor});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: CircleAvatar(
      backgroundImage: actor.profilePath.isEmpty
          ? null
          : NetworkImage(actor.profilePath),
      child: actor.profilePath.isEmpty
          ? const Icon(Icons.person_outline)
          : null,
    ),
    title: Text(actor.name),
    subtitle: Text(actor.knownFor.isEmpty ? 'Actor / actriz' : actor.knownFor),
    trailing: const Icon(Icons.chevron_right),
    onTap: () => context.push(
      '/actor/${actor.id}?name=${Uri.encodeQueryComponent(actor.name)}',
    ),
  );
}

class ActorScreen extends ConsumerWidget {
  final String actorId;
  final String actorName;

  const ActorScreen({
    super.key,
    required this.actorId,
    required this.actorName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final creditsFuture = ref
        .read(movieRepositoryProvider)
        .getActorCredits(actorId);
    return Scaffold(
      appBar: AppBar(title: Text(actorName)),
      body: FutureBuilder<List<Movie>>(
        future: creditsFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(mediaErrorMessage(snapshot.error!)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return snapshot.data!.isEmpty
              ? const Center(
                  child: Text('No encontramos títulos relacionados.'),
                )
              : MediaGrid(items: snapshot.data!);
        },
      ),
    );
  }
}
