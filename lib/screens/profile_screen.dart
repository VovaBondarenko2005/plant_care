import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../core/state/profile_model.dart';
import '../core/state/settings_model.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final model = context.read<ProfileModel>();
    final success = await model.signOut();
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(model.errorMessage ?? 'Помилка виходу')),
      );
    }
    // AuthGate автоматично покаже LoginScreen.
  }

  Future<void> _testCrashlytics(BuildContext context) async {
    try {
      throw StateError('PlantCare Lab 4 - controlled test error');
    } catch (error, stackTrace) {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'Laboratory work 4: test non-fatal error',
        fatal: false,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Тестову помилку передано до Crashlytics'),
          ),
        );
      }
    }
  }

  Widget _avatar(User user) {
    final photo = user.photoURL;
    if (photo == null || !photo.startsWith('https://')) {
      return const CircleAvatar(
        radius: 48,
        backgroundColor: AppTheme.lightGreen,
        child: Icon(Icons.person, color: AppTheme.primary, size: 52),
      );
    }
    return ClipOval(
      child: Image.network(
        photo,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const CircleAvatar(radius: 48, child: Icon(Icons.person, size: 52)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>();
    final settings = context.watch<SettingsModel>();
    final user = profile.user;
    if (user == null) {
      return const Center(child: Text('Користувач не авторизований'));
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
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Text(user.email ?? '', textAlign: TextAlign.center),
        if (profile.isLoading) const LinearProgressIndicator(),
        const SizedBox(height: 30),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.edit_outlined,
                  color: AppTheme.primary,
                ),
                title: const Text('Редагувати профіль'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.lock_outline,
                  color: AppTheme.primary,
                ),
                title: const Text('Змінити пароль'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChangePasswordScreen(),
                  ),
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(
                  Icons.dark_mode_outlined,
                  color: AppTheme.primary,
                ),
                title: const Text('Темна тема'),
                value: settings.darkMode,
                onChanged: (value) =>
                    context.read<SettingsModel>().setDarkMode(value),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(
                  Icons.notifications_none,
                  color: AppTheme.primary,
                ),
                title: const Text('Показувати блок нагадування'),
                subtitle: const Text(
                  'Лише видимість блоку на головній сторінці',
                ),
                value: settings.showReminders,
                onChanged: (value) =>
                    context.read<SettingsModel>().setShowReminders(value),
              ),
              const Divider(height: 1),
              const ListTile(
                leading: Icon(Icons.language, color: AppTheme.primary),
                title: Text('Мова'),
                trailing: Text('Українська'),
              ),
            ],
          ),
        ),
        if (settings.errorMessage != null)
          Padding(
            padding: const EdgeInsets.all(8),
            child: Text(
              settings.errorMessage!,
              style: const TextStyle(color: Colors.red),
            ),
          ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: profile.isLoading ? null : () => _logout(context),
          icon: const Icon(Icons.logout),
          label: Text(profile.isLoading ? 'Зачекайте...' : 'Вийти з акаунта'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.red,
            minimumSize: const Size(double.infinity, 52),
          ),
        ),
        if (kDebugMode) ...[
          const SizedBox(height: 28),
          const Divider(),
          const Text(
            'Налагодження Crashlytics (із лабораторної №4)',
            textAlign: TextAlign.center,
          ),
          OutlinedButton.icon(
            onPressed: () => _testCrashlytics(context),
            icon: const Icon(Icons.bug_report_outlined),
            label: const Text('Надіслати тестову нефатальну помилку'),
          ),
          OutlinedButton.icon(
            onPressed: () => FirebaseCrashlytics.instance.crash(),
            icon: const Icon(Icons.warning_amber_outlined),
            label: const Text('Тестовий збій Crashlytics'),
          ),
        ],
      ],
    );
  }
}
