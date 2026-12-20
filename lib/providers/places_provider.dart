import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/place_repository.dart';
import 'app_providers.dart';

/// Live list of places from Firebase.
/// Any change (by admin, or when the phone comes back online) arrives here
/// and every screen that watches this provider rebuilds by itself.
final placesProvider = StreamProvider<PlacesResult>((ref) {
  return ref.watch(placeRepositoryProvider).watchPlaces();
});
