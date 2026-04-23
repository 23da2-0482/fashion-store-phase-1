import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Exposes authentication state and auth actions to the widget tree.
class AuthProvider extends ChangeNotifier {
  AuthProvider({required AuthService authService})
    : _authService = authService {
    _authStateSubscription = _authService.authStateChanges.listen((AppUser? user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthService _authService;
  late final StreamSubscription<AppUser?> _authStateSubscription;

  AppUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AppUser? get currentUser => _currentUser ?? _authService.currentUser;

  bool get isAuthenticated => currentUser != null;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  Future<bool> signIn({required String email, required String password}) async {
    return _runAuthAction(() async {
      await _authService.signIn(email: email, password: password);
    });
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    return _runAuthAction(() async {
      await _authService.register(name: name, email: email, password: password);
    });
  }

  Future<void> signOut() async {
    _setLoading(true);

    try {
      await _authService.signOut();
      _errorMessage = null;
    } catch (error) {
      _errorMessage = _mapAuthError(error);
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    return _runAuthAction(() async {
      await _authService.updateProfile(
        uid: uid,
        name: name,
        email: email,
        phone: phone,
        address: address,
      );
    });
  }

  void clearError() {
    if (_errorMessage == null) {
      return;
    }

    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _runAuthAction(Future<void> Function() action) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await action();
      return true;
    } catch (error) {
      _errorMessage = _mapAuthError(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    if (_isLoading == value) {
      return;
    }

    _isLoading = value;
    notifyListeners();
  }

  String _mapAuthError(Object error) {
    if (error is MockAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'The email address is invalid.';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account with this email already exists.';
        case 'weak-password':
          return 'Please choose a stronger password.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return error.message;
      }
    }

    return 'Something went wrong. Please try again.';
  }

  @override
  void dispose() {
    _authStateSubscription.cancel();
    super.dispose();
  }
}
