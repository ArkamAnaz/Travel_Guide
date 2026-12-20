import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_theme.dart';
import '../providers/app_providers.dart';

/// Left side of the app bar: switch to Light theme.
class LightThemeButton extends ConsumerWidget {
  const LightThemeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLight = ref.watch(themeProvider) == ThemeMode.light;
    return IconButton(
      tooltip: 'Light theme',
      icon: const Icon(Icons.light_mode),
      color: isLight ? AppTheme.orange : null,
      onPressed: () =>
          ref.read(themeProvider.notifier).setTheme(ThemeMode.light),
    );
  }
}

/// Right side of the app bar: switch to Dark theme.
class DarkThemeButton extends ConsumerWidget {
  const DarkThemeButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    return IconButton(
      tooltip: 'Dark theme',
      icon: const Icon(Icons.dark_mode),
      color: isDark ? AppTheme.orange : null,
      onPressed: () =>
          ref.read(themeProvider.notifier).setTheme(ThemeMode.dark),
    );
  }
}
