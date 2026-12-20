import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../providers/places_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/place_card.dart';
import 'place_details.dart';

/// Favorites: places the user saved with the heart button.
/// Works OFFLINE because the ids and the places are saved on the phone.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoritesProvider);
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Favorites')),
      body: placesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(placesProvider),
        ),
        data: (result) {
          final favorites = result.places
              .where((place) => favoriteIds.contains(place.id))
              .toList();

          if (favorites.isEmpty) {
            return const Center(
              child: EmptyView(
                icon: Icons.favorite_border,
                message: 'No favorites yet.\n'
                    'Tap the heart on a place to save it here.',
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.74,
            ),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final place = favorites[index];
              return PlaceCard(
                place: place,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PlaceDetailsScreen(place: place),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
