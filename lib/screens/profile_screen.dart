
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import '../core/theme/app_theme.dart';
import '../core/repositories/auth_repository.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _loading = false;

  Future<void> _logout() async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      await AuthRepository.instance.signOut();
      // AuthGate автоматично поверне екран входу.
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authErrorMessage(error))),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _testCrashlytics() async {
    try {
      throw StateError(
        'PlantCare Lab 4 - controlled test error',
      );
    } catch (error, stackTrace) {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'Laboratory work 4: test non-fatal error',
        fatal: false,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Тестову помилку передано до Crashlytics',
          ),
        ),
      );
    }
  }

  Widget _avatar(User user) {
    final photo = user.photoURL;

    if (photo == null || !photo.startsWith('https://')) {
      return const CircleAvatar(
        radius: 48,
        backgroundColor: AppTheme.lightGreen,
        child: Icon(
          Icons.person,
          color: AppTheme.primary,
          size: 52,
        ),
      );
    }

    return ClipOval(
      child: Image.network(
        photo,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) {
          return const CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.lightGreen,
            child: Icon(Icons.person, size: 52),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: AuthRepository.instance.userChanges(),
      builder: (context, snapshot) {
        final user =
            snapshot.data ?? AuthRepository.instance.currentUser;

        if (user == null) {
          return const Center(
            child: Text('Користувач не авторизований'),
          );
        }

        final name = (user.displayName ?? '').trim();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 12),
            Center(child: _avatar(user)),
            const SizedBox(height: 16),
            Text(
              name.isEmpty ? 'Користувач PlantCare' : name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              user.email ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            Card(
              color: Colors.white,
              elevation: 0,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.edit_outlined,
                      color: AppTheme.primary,
                    ),
                    title: const Text('Редагувати профіль'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const EditProfileScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.lock_outline,
                      color: AppTheme.primary,
                    ),
                    title: const Text('Змінити пароль'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const ChangePasswordScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(
                      Icons.language,
                      color: AppTheme.primary,
                    ),
                    title: Text('Мова'),
                    trailing: Text('Українська'),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: Icon(
                      Icons.palette_outlined,
                      color: AppTheme.primary,
                    ),
                    title: Text('Тема'),
                    trailing: Text('Світла'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: _loading ? null : _logout,
              icon: const Icon(Icons.logout),
              label: Text(
                _loading ? 'Вихід...' : 'Вийти з акаунта',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 28),
              const Divider(),
              const Text(
                'Налагодження лабораторної №4',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _testCrashlytics,
                icon: const Icon(Icons.bug_report_outlined),
                label: const Text(
                  'Надіслати тестову помилку',
                ),
              ),
              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: () {
                  FirebaseCrashlytics.instance.crash();
                },
                icon: const Icon(Icons.warning_amber_outlined),
                label: const Text('Тестовий збій Crashlytics'),
              ),
            ],
          ],
        );
      },
    );
  }
}
