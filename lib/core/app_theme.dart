import 'package:material_ui/material_ui.dart';

/// App colours come from the Travel Guide logo (teal + orange).
class AppTheme {
  static const Color teal = Color(0xFF0E8A85);
  static const Color orange = Color(0xFFF7962F);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          secondary: orange,
        ),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          secondary: orange,
          brightness: Brightness.dark,
        ),
      );
}
