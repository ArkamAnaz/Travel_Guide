import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../data/place_model.dart';
import '../providers/places_provider.dart';
import '../widgets/common_widgets.dart';
import '../widgets/place_card.dart';
import '../widgets/theme_buttons.dart';
import 'place_details.dart';

/// Home: all places in a grid (Photo + Name + Price) with search.
/// App bar: Light theme on the left, Dark theme on the right.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _search = '';

  void _openDetails(Place place) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PlaceDetailsScreen(place: place)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(placesProvider);

    return Scaffold(
      appBar: AppBar(
        leading: const LightThemeButton(),
        title: const Text(AppConstants.appName),
        centerTitle: true,
        actions: const [DarkThemeButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search places',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onChanged: (value) {
                // setState: only this screen needs the search text.
                setState(() => _search = value.trim().toLowerCase());
              },
            ),
          ),
          Expanded(
            child: placesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => ErrorView(
                message: error.toString(),
                onRetry: () => ref.invalidate(placesProvider),
              ),
              data: (result) {
                final places = result.places.where((place) {
                  return place.name.toLowerCase().contains(_search) ||
                      place.location.toLowerCase().contains(_search);
                }).toList();

                return Column(
                  children: [
                    if (result.isOffline) const OfflineBanner(),
                    Expanded(
                      child: places.isEmpty
                          ? const Center(
                              child: EmptyView(
                                icon: Icons.travel_explore,
                                message: 'No places found.',
                              ),
                            )
                          : GridView.builder(
                              padding: const EdgeInsets.all(12),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.74,
                              ),
                              itemCount: places.length,
                              itemBuilder: (context, index) {
                                final place = places[index];
                                return PlaceCard(
                                  place: place,
                                  onTap: () => _openDetails(place),
                                );
                              },
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
