
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  AuthRepository._();

  static final AuthRepository instance = AuthRepository._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> userChanges() => _auth.userChanges();

  Future<void> _track(String event) async {
    try {
      await _analytics.logEvent(name: event);
    } catch (_) {
      // Збій аналітики не повинен блокувати авторизацію.
    }
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await credential.user?.updateDisplayName(name.trim());
    await credential.user?.reload();

    await _track('plantcare_signup');
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await _track('plantcare_login');
  }


  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );

      debugPrint('PASSWORD RESET: запит виконано');
    } on FirebaseAuthException catch (error) {
      debugPrint(
        'PASSWORD RESET ERROR: ${error.code}',
      );
      rethrow;
    }
  }


  Future<void> updateProfile({
    required String name,
    required String photoUrl,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Користувач не авторизований');
    }

    final url = photoUrl.trim();

    await user.updateDisplayName(name.trim());
    await user.updatePhotoURL(url.isEmpty ? null : url);
    await user.reload();

    await _track('plantcare_profile_updated');
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _auth.currentUser;

    if (user == null || user.email == null) {
      throw StateError('Увійдіть в обліковий запис');
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );

    // Повторно перевіряємо особу користувача.
    await user.reauthenticateWithCredential(credential);

    // Змінюємо пароль у Firebase.
    await user.updatePassword(newPassword);

    await _track('plantcare_password_changed');
  }

  Future<void> signOut() async {
    await _track('plantcare_logout');
    await _auth.signOut();
  }
}

// Перетворення технічних помилок Firebase
// на зрозумілі українські повідомлення.
String authErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'Некоректна електронна пошта.';
      case 'email-already-in-use':
        return 'Цю електронну пошту вже зареєстровано.';
      case 'weak-password':
        return 'Пароль занадто слабкий.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Неправильна пошта або пароль.';
      case 'user-disabled':
        return 'Цей обліковий запис заблоковано.';
      case 'too-many-requests':
        return 'Забагато спроб. Спробуйте пізніше.';
      case 'network-request-failed':
        return 'Перевірте підключення до інтернету.';
      case 'requires-recent-login':
        return 'Для цієї дії потрібно повторно увійти.';
      case 'operation-not-allowed':
        return 'Цей спосіб входу не увімкнений у Firebase.';
      case 'invalid-password':
        return 'Введено неправильний пароль.';
      default:
        return 'Помилка Firebase. Спробуйте ще раз.';
    }
  }

  return 'Не вдалося виконати дію. Спробуйте ще раз.';
}
