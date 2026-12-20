import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/helpers.dart';
import '../data/place_model.dart';
import '../providers/app_providers.dart';
import '../widgets/place_image.dart';

/// Details: the place is PASSED from Home/Favorites through the constructor.
class PlaceDetailsScreen extends ConsumerWidget {
  final Place place;

  const PlaceDetailsScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isFavorite = ref.watch(favoritesProvider).contains(place.id);

    return Scaffold(
      appBar: AppBar(title: Text(place.name)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          ref.read(favoritesProvider.notifier).toggle(place.id);
          showMessage(
            context,
            isFavorite
                ? '${place.name} removed from favorites'
                : '${place.name} added to favorites',
          );
        },
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: Colors.red,
        ),
        label: Text(isFavorite ? 'Saved' : 'Add to favorites'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          PlaceImage(url: place.imageUrl, height: 250, width: double.infinity),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  place.name,
                  style: textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.location_on_outlined, size: 18),
                    const SizedBox(width: 4),
                    Text(place.location),
                  ],
                ),
                const SizedBox(height: 16),
                Text('About', style: textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(place.description, style: textTheme.bodyLarge),
                const SizedBox(height: 16),
                _InfoTile(
                  icon: Icons.confirmation_number_outlined,
                  title: 'Ticket price',
                  value: priceText(place.ticketPrice),
                ),
                _InfoTile(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Best time to visit',
                  value: place.bestTime,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
