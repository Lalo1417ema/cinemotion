import 'package:e301_cinemapedia/domain/entities/movie.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MediaGrid extends StatelessWidget {
  final List<Movie> items;

  const MediaGrid({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.57,
        crossAxisSpacing: 14,
        mainAxisSpacing: 18,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.push(
            '/${item.mediaType == 'tv' ? 'tv' : 'movie'}/${item.id}',
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: item.posterPath.isEmpty
                        ? const _PosterPlaceholder()
                        : Image.network(
                            item.posterPath,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const _PosterPlaceholder(),
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xffffc857),
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(item.voteAverage.toStringAsFixed(1)),
                  const Spacer(),
                  Text(
                    item.mediaType == 'tv' ? 'SERIE' : 'PELÍCULA',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    alignment: Alignment.center,
    child: const Icon(Icons.movie_outlined, size: 42),
  );
}
