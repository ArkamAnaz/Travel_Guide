import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/helpers.dart';
import '../data/place_model.dart';
import '../providers/app_providers.dart';
import 'place_image.dart';

/// CUSTOM COMPONENT: one place in the grid (Photo + Name + Price + Heart).
/// Used in Home and Favorites screens.
class PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;

  const PlaceCard({super.key, required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                PlaceImage(
                    url: place.imageUrl, height: 120, width: double.infinity),
                Positioned(
                  top: 4,
                  right: 4,
                  child: FavoriteButton(placeId: place.id),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    place.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    priceText(place.ticketPrice),
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// CUSTOM COMPONENT: round heart button. Reads and changes favoritesProvider.
class FavoriteButton extends ConsumerWidget {
  final String placeId;

  const FavoriteButton({super.key, required this.placeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(placeId);

    return CircleAvatar(
      radius: 18,
      backgroundColor: Colors.white,
      child: IconButton(
        padding: EdgeInsets.zero,
        iconSize: 20,
        tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
        icon: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          color: Colors.red,
        ),
        onPressed: () => ref.read(favoritesProvider.notifier).toggle(placeId),
      ),
    );
  }
}

/// CUSTOM COMPONENT: small coloured label, e.g. "Not synced".
class InfoTag extends StatelessWidget {
  final String text;
  final Color color;

  const InfoTag({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}
