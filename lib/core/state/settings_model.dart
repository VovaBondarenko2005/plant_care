import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Локальні налаштування пристрою, без зберігання паролів чи токенів.
class SettingsModel extends ChangeNotifier {
  final SharedPreferencesAsync _storage = SharedPreferencesAsync();
  bool darkMode = false;
  bool showReminders = true;
  String? errorMessage;

  Future<void> load() async {
    try {
      darkMode = await _storage.getBool('plantcare_dark_mode') ?? false;
      showReminders =
          await _storage.getBool('plantcare_show_reminders') ?? true;
      errorMessage = null;
    } catch (_) {
      errorMessage = 'Не вдалося прочитати локальні налаштування';
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    final previous = darkMode;
    darkMode = value;
    notifyListeners();
    try {
      await _storage.setBool('plantcare_dark_mode', value);
      errorMessage = null;
      notifyListeners();
    } catch (_) {
      darkMode = previous;
      errorMessage = 'Не вдалося зберегти тему';
      notifyListeners();
    }
  }

  Future<void> setShowReminders(bool value) async {
    final previous = showReminders;
    showReminders = value;
    notifyListeners();
    try {
      await _storage.setBool('plantcare_show_reminders', value);
      errorMessage = null;
      notifyListeners();
    } catch (_) {
      showReminders = previous;
      errorMessage = 'Не вдалося зберегти налаштування';
      notifyListeners();
    }
  }
}
