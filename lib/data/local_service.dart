import 'package:shared_preferences/shared_preferences.dart';

/// Who is logged in.
class Session {
  final String name;
  final String role; // 'user' or 'admin'
  const Session({required this.name, required this.role});

  bool get isAdmin => role == 'admin';
}

/// Saves small things on the phone with shared_preferences (works offline):
/// login session, favorite place ids and the theme.
class LocalService {
  static const String _favoritesKey = 'favorite_ids';
  static const String _darkThemeKey = 'dark_theme';
  static const String _nameKey = 'session_name';
  static const String _roleKey = 'session_role';

  // ---------- Favorites (only the place ids are saved) ----------

  Future<List<String>> getFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_favoritesKey) ?? [];
  }

  Future<void> saveFavoriteIds(List<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_favoritesKey, ids);
  }

  // ---------- Theme ----------

  Future<bool> getIsDark() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkThemeKey) ?? false;
  }

  Future<void> saveIsDark(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkThemeKey, isDark);
  }

  // ---------- Login session ----------

  Future<void> saveSession(String name, String role) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nameKey, name);
    await prefs.setString(_roleKey, role);
  }

  Future<Session?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString(_nameKey);
    final role = prefs.getString(_roleKey);
    if (name == null || role == null) return null;
    return Session(name: name, role: role);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_nameKey);
    await prefs.remove(_roleKey);
  }
}
