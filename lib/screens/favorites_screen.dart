import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../providers/navigation_provider.dart';
import '../providers/places_provider.dart';
import '../providers/user_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/place_cards.dart';

/// Screen 11 – saved places. Swipe or tap the heart to remove.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ids = context.select<UserProvider, List<String>>((u) => u.favoriteIds);
    final favorites = context.watch<PlacesProvider>().placesByIds(ids);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
            child: Text('Favorites', style: text.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Text(
              favorites.isEmpty
                  ? 'Your saved spots will appear here'
                  : '${favorites.length} saved ${favorites.length == 1 ? 'place' : 'places'}',
              style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: favorites.isEmpty
                ? EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'No favorites yet',
                    message: 'Tap the heart on any restaurant or café to save it for your next outing.',
                    actionLabel: 'Explore places',
                    onAction: () => context.read<NavigationProvider>().goTo(AppTab.explore),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    itemCount: favorites.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _DismissibleFavorite(place: favorites[i]),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DismissibleFavorite extends StatelessWidget {
  const _DismissibleFavorite({required this.place});

  final Place place;

  void _remove(BuildContext context) {
    final user = context.read<UserProvider>();
    final messenger = ScaffoldMessenger.of(context);
    user.removeFavorite(place.id);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${place.name}'),
          // Since Flutter 3.29 a SnackBar with an action stays until it is
          // dismissed. Let the Undo bar close by itself after 4 seconds.
          duration: const Duration(seconds: 4),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            textColor: AppColors.lavender,
            onPressed: () => user.toggleFavorite(place.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey('fav-${place.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _remove(context),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
      ),
      child: PlaceListTile(
        place: place,
        trailing: IconButton(
          tooltip: 'Remove from favorites',
          onPressed: () => _remove(context),
          icon: const Icon(Icons.favorite_rounded, color: Color(0xFFD9667F)),
        ),
      ),
    );
  }
}
