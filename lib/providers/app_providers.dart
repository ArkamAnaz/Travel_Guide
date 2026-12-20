import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local_service.dart';
import '../data/place_repository.dart';

// ---------- Services: one object shared by the whole app ----------

final localServiceProvider = Provider<LocalService>((ref) => LocalService());

final placeRepositoryProvider = Provider<PlaceRepository>((ref) {
  return PlaceRepository(FirebaseFirestore.instance);
});

// ---------- Login session (null = nobody logged in) ----------

final sessionProvider = FutureProvider<Session?>((ref) {
  return ref.watch(localServiceProvider).getSession();
});

// ---------- Light / Dark theme ----------

final themeProvider =
    NotifierProvider<ThemeNotifier, ThemeMode>(ThemeNotifier.new);

class ThemeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    _loadSavedTheme();
    return ThemeMode.light;
  }

  Future<void> _loadSavedTheme() async {
    final isDark = await ref.read(localServiceProvider).getIsDark();
    state = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await ref.read(localServiceProvider).saveIsDark(mode == ThemeMode.dark);
  }
}

// ---------- Favorites (set of place ids, saved on the phone) ----------

final favoritesProvider =
    NotifierProvider<FavoritesNotifier, Set<String>>(FavoritesNotifier.new);

class FavoritesNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    _loadSavedFavorites();
    return <String>{};
  }

  Future<void> _loadSavedFavorites() async {
    final ids = await ref.read(localServiceProvider).getFavoriteIds();
    state = ids.toSet();
  }

  /// Adds the place if it is not a favorite, removes it if it is.
  Future<void> toggle(String placeId) async {
    final updated = {...state};
    if (updated.contains(placeId)) {
      updated.remove(placeId);
    } else {
      updated.add(placeId);
    }
    state = updated;
    await ref.read(localServiceProvider).saveFavoriteIds(updated.toList());
  }
}
