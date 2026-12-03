import 'package:e301_cinemapedia/presentation/providers/firebase_providers.dart';
import 'package:e301_cinemapedia/presentation/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class FavoritesScreen extends ConsumerWidget {
  final bool inTab;

  const FavoritesScreen({super.key, this.inTab = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).asData?.value;
    final content = user == null
        ? _SignInPrompt()
        : ref
              .watch(favoritesProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Text('No se pudieron cargar tus favoritos: $error'),
                ),
                data: (items) => items.isEmpty
                    ? const Center(
                        child: Text('Aún no tienes favoritos guardados.'),
                      )
                    : MediaGrid(items: items),
              );
    if (inTab) {
      return SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(
                'Mis favoritos',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            Expanded(child: content),
          ],
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Mis favoritos')),
      body: content,
    );
  }
}

class _SignInPrompt extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.favorite_border, size: 54),
          const SizedBox(height: 16),
          Text(
            'Inicia sesión para ver y sincronizar tus favoritos.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => context.push('/login'),
            icon: const Icon(Icons.login),
            label: const Text('Ingresar / crear cuenta'),
          ),
        ],
      ),
    ),
  );
}
