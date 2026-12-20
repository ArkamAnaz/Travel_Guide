import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'firebase_options.dart'; // made by "flutterfire configure"
import 'providers/app_providers.dart';
import 'screens/admin_manage.dart';
import 'screens/login.dart';
import 'screens/user_main.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Connect the app to our Firebase project.
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // 2. Keep a copy of the data on the phone so the app works offline.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  // 3. ProviderScope keeps the state of every Riverpod provider.
  runApp(const ProviderScope(child: TravelGuideApp()));
}

class TravelGuideApp extends ConsumerWidget {
  const TravelGuideApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // When the theme changes, MaterialApp rebuilds with the new theme.
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      home: const AuthGate(),
    );
  }
}

/// Chooses the first screen:
/// nobody logged in -> Login, admin -> Admin screen, user -> User tabs.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider);

    return session.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => const LoginScreen(),
      data: (user) {
        if (user == null) return const LoginScreen();
        if (user.isAdmin) return const AdminManageScreen();
        return const UserMainScreen();
      },
    );
  }
}
