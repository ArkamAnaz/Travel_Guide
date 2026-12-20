import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/helpers.dart';
import '../data/place_model.dart';
import '../providers/app_providers.dart';
import '../providers/places_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/place_card.dart';
import '../widgets/place_image.dart';
import '../widgets/theme_buttons.dart';
import 'add_edit_place.dart';
import 'admin_bookings.dart';

/// ADMIN: see all places, add (+), edit (pencil), delete (bin).
class AdminManageScreen extends ConsumerWidget {
  const AdminManageScreen({super.key});

  void _openForm(BuildContext context, {Place? place}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditPlaceScreen(place: place)),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, Place place) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete place',
      message: 'Are you sure you want to delete ${place.name}?',
    );
    if (!confirmed) return;

    try {
      // DELETE
      final online = await ref.read(placeRepositoryProvider).deletePlace(place);
      if (!context.mounted) return;
      showMessage(
        context,
        online
            ? '${place.name} deleted'
            : 'Offline: ${place.name} will be deleted when you are online',
      );
    } catch (error) {
      if (context.mounted) showMessage(context, error.toString());
    }
  }

  Future<void> _addSamples(BuildContext context, WidgetRef ref) async {
    try {
      final online = await ref.read(placeRepositoryProvider).addSamplePlaces();
      if (!context.mounted) return;
      showMessage(
        context,
        online
            ? '6 sample places added. Use Edit to add image links.'
            : 'Offline: sample places will upload when you are online',
      );
    } catch (error) {
      if (context.mounted) showMessage(context, error.toString());
    }
  }

  Future<void> _logout(WidgetRef ref) async {
    await ref.read(localServiceProvider).logout();
    ref.invalidate(sessionProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const LightThemeButton(),
        title: const Text('Admin - Manage Places'),
        actions: [
          const DarkThemeButton(),
          IconButton(
            tooltip: 'Bookings',
            icon: const Icon(Icons.receipt_long),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminBookingsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add place'),
      ),
      body: placesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.invalidate(placesProvider),
        ),
        data: (result) => Column(
          children: [
            if (result.isOffline)
              OfflineBanner(pendingCount: result.pendingCount),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Text('Total places: ${result.places.length}'),
                  const Spacer(),
                  if (result.pendingCount > 0)
                    InfoTag(
                      text: '${result.pendingCount} waiting to sync',
                      color: Colors.orange,
                    ),
                ],
              ),
            ),
            Expanded(
              child: result.places.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const EmptyView(
                            icon: Icons.add_location_alt_outlined,
                            message: 'No places yet.',
                          ),
                          FilledButton.tonalIcon(
                            onPressed: () => _addSamples(context, ref),
                            icon: const Icon(Icons.auto_awesome),
                            label: const Text('Add 6 sample places'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 88),
                      itemCount: result.places.length,
                      itemBuilder: (context, index) {
                        final place = result.places[index];
                        return Card(
                          child: ListTile(
                            leading: PlaceImage(
                              url: place.imageUrl,
                              height: 56,
                              width: 56,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            title: Text(place.name),
                            subtitle: Text(
                              place.isPending
                                  ? 'Waiting to sync'
                                  : '${place.location}  -  '
                                      '${priceText(place.ticketPrice)}',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Edit',
                                  icon: const Icon(Icons.edit),
                                  onPressed: () =>
                                      _openForm(context, place: place),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () =>
                                      _delete(context, ref, place),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
