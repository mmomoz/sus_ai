import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/user_session_provider.dart';
import 'core/storage/session_storage.dart';
import 'core/storage/user_mode_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/accessible/screens/accessible_welcome_screen.dart';
import 'features/auth/screens/welcome_screen.dart';
import 'features/mode/screens/role_selector_screen.dart';
import 'features/public/screens/public_home_screen.dart';
import 'features/users/data/models/user_model.dart';

class SusBoliviaApp extends StatelessWidget {
  const SusBoliviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SUS Bolivia',
      theme: AppTheme.light,
      debugShowCheckedModeBanner: false,
      home: const _AppEntry(),
    );
  }
}

class _AppEntry extends ConsumerStatefulWidget {
  const _AppEntry();

  @override
  ConsumerState<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends ConsumerState<_AppEntry> {
  Widget? _home;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  Future<void> _resolve() async {
    Widget screen;
    try {
      final savedUid = await SessionStorage.load();
      if (savedUid != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(savedUid)
            .get();
        if (doc.exists) {
          final user = UserModel.fromFirestore(doc);
          ref.read(userSessionProvider.notifier).setUser(user);
          final mode = await UserModeStorage.load();
          if (mode == UserMode.accessible) {
            screen = const AccessibleWelcomeScreen();
          } else if (mode == UserMode.general) {
            screen = const PublicHomeScreen();
          } else {
            // Logged in but no mode saved → show role selector
            screen = const RoleSelectorScreen();
          }
        } else {
          // Saved UID no longer exists in Firestore → clear stale session
          await SessionStorage.clear();
          screen = const WelcomeScreen();
        }
      } else {
        // No saved session → always go to login first
        screen = const WelcomeScreen();
      }
    } catch (_) {
      screen = const WelcomeScreen();
    }
    if (!mounted) return;
    setState(() => _home = screen);
  }

  @override
  Widget build(BuildContext context) {
    if (_home == null) {
      return const Scaffold(
        backgroundColor: Color(0xFFFFFDF7),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF005A9C)),
        ),
      );
    }
    return _home!;
  }
}
