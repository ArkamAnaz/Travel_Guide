import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants.dart';
import '../core/helpers.dart';
import '../providers/app_providers.dart';

/// Login: choose User or Admin.
/// User only types a name. Admin needs username + password.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  String _role = AppConstants.roleUser;
  bool _hidePassword = true;

  bool get _isAdmin => _role == AppConstants.roleAdmin;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    // 1. Check the form (runs every validator).
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();

    // 2. Admin must use the correct username and password.
    if (_isAdmin &&
        (name != AppConstants.adminUsername ||
            _passwordController.text != AppConstants.adminPassword)) {
      showMessage(context, 'Wrong admin username or password');
      return;
    }

    // 3. Save the session on the phone. AuthGate then opens the right screen.
    await ref.read(localServiceProvider).saveSession(name, _role);
    ref.invalidate(sessionProvider);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Image.asset('assets/logo.png', height: 130),
                  const SizedBox(height: 12),
                  Text(
                    AppConstants.appName,
                    style: textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Explore the best places in Sri Lanka',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),

                  // User / Admin selector
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: AppConstants.roleUser,
                        label: Text('User'),
                        icon: Icon(Icons.person),
                      ),
                      ButtonSegment(
                        value: AppConstants.roleAdmin,
                        label: Text('Admin'),
                        icon: Icon(Icons.admin_panel_settings),
                      ),
                    ],
                    selected: {_role},
                    onSelectionChanged: (selected) {
                      setState(() => _role = selected.first);
                    },
                  ),
                  const SizedBox(height: 20),

                  TextFormField(
                    controller: _nameController,
                    textInputAction:
                        _isAdmin ? TextInputAction.next : TextInputAction.done,
                    decoration: InputDecoration(
                      labelText: _isAdmin ? 'Admin username' : 'Your name',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a name';
                      }
                      if (value.trim().length < 3) {
                        return 'Name must have at least 3 letters';
                      }
                      return null;
                    },
                  ),

                  // Password box only for Admin
                  if (_isAdmin) ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _hidePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          icon: Icon(_hidePassword
                              ? Icons.visibility
                              : Icons.visibility_off),
                          onPressed: () =>
                              setState(() => _hidePassword = !_hidePassword),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter the password';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _login,
                      icon: const Icon(Icons.login),
                      label: Text(_isAdmin ? 'Login as Admin' : 'Start exploring'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
