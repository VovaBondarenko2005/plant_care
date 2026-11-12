import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

class AuthUiModel extends ChangeNotifier {
  bool isLoading = false;
  String? errorMessage;

  Future<bool> _perform(Future<void> Function() operation) async {
    if (isLoading) return false;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await operation();
      return true;
    } catch (error) {
      errorMessage = authErrorMessage(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) => _perform(
    () => AuthRepository.instance.signIn(email: email, password: password),
  );

  Future<bool> signUp(String name, String email, String password) => _perform(
    () => AuthRepository.instance.signUp(
      name: name,
      email: email,
      password: password,
    ),
  );
}
