import 'package:flutter/material.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../storage/secure_storage.dart';

// This class notifies the Router when the login state changes
class AuthStateNotifier extends ChangeNotifier {
  final SecureStorageService _storage;

  AuthStateNotifier(this._storage) {
    _init(); // 👈 important
  }

  bool _isAuthenticated = false;
  bool _isLoading = true;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;

  Future<void> _init() async {
    final token = await _storage.getToken();

    if (token != null && token.isNotEmpty) {
      _isAuthenticated = true;
    }

    _isLoading = false;
    notifyListeners(); // 🔥 triggers router refresh
  }

  void updateStatus(bool status) {
    _isAuthenticated = status;
    notifyListeners();
  }

  Future<void> logout() async {
    await _storage.deleteToken();
    _isAuthenticated = false;
    notifyListeners();
  }
}

final authStateProvider = ChangeNotifierProvider((ref) {
  final storage = ref.read(secureStorageProvider);
  return AuthStateNotifier(storage);
});