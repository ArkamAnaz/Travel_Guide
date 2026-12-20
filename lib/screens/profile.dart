import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../providers/places_provider.dart';
import '../widgets/common_widgets.dart';
import 'my_bookings.dart';

/// Profile: user details, online/offline status, theme switch, logout.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Log out',
      message: 'Do you want to log out?',
      confirmText: 'Log out',
    );
    if (!confirmed) return;
    await ref.read(localServiceProvider).logout();
    ref.invalidate(sessionProvider); // AuthGate goes back to Login
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);
    final name = session.when(
      data: (s) => s?.name ?? 'Traveller',
      loading: () => '',
      error: (error, stack) => 'Traveller',
    );
    final favoriteCount = ref.watch(favoritesProvider).length;
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;

    // Read the current places result (null while loading).
    final result = switch (ref.watch(placesProvider)) {
      AsyncData(:final value) => value,
      _ => null,
    };
    final isOffline = result?.isOffline ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 40,
              child: Text(
                name.isEmpty ? '?' : name[0].toUpperCase(),
                style: const TextStyle(fontSize: 32),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(name, style: Theme.of(context).textTheme.titleLarge),
          ),
          const Center(child: Text('Traveller')),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(
                    isOffline ? Icons.cloud_off : Icons.cloud_done,
                    color: isOffline ? Colors.orange : Colors.green,
                  ),
                  title: const Text('Connection'),
                  subtitle: Text(isOffline ? 'Offline' : 'Online'),
                ),
                ListTile(
                  leading: const Icon(Icons.sync),
                  title: const Text('Waiting to sync'),
                  subtitle: Text('${result?.pendingCount ?? 0} change(s)'),
                ),
                ListTile(
                  leading: const Icon(Icons.event_available),
                  title: const Text('My Bookings'),
                  subtitle: const Text('See booking status'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MyBookingsScreen()),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.favorite, color: Colors.red),
                  title: const Text('Favorite places'),
                  subtitle: Text('$favoriteCount saved'),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode),
                  title: const Text('Dark theme'),
                  value: isDark,
                  onChanged: (value) => ref
                      .read(themeProvider.notifier)
                      .setTheme(value ? ThemeMode.dark : ThemeMode.light),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _logout(context, ref),
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
          const SizedBox(height: 12),
          const Center(child: Text('Travel Guide v1.0  -  by Arkam')),
        ],
      ),
    );
  }
}
