import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

class ProfileModel extends ChangeNotifier {
  StreamSubscription<User?>? _subscription;
  User? user;
  bool isLoading = false;
  String? errorMessage;

  ProfileModel() {
    user = AuthRepository.instance.currentUser;
    _subscription = AuthRepository.instance.userChanges().listen((value) {
      user = value;
      notifyListeners();
    });
  }

  Future<void> refresh() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await AuthRepository.instance.currentUser?.reload();
      user = AuthRepository.instance.currentUser;
    } catch (error) {
      errorMessage = authErrorMessage(error);
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> save({required String name, required String photoUrl}) async {
    if (isLoading) return false;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await AuthRepository.instance.updateProfile(
        name: name,
        photoUrl: photoUrl,
      );
      user = AuthRepository.instance.currentUser;
      notifyListeners();
      return true;
    } catch (error) {
      errorMessage = authErrorMessage(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signOut() async {
    if (isLoading) return false;
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      await AuthRepository.instance.signOut();
      return true;
    } catch (error) {
      errorMessage = authErrorMessage(error);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
