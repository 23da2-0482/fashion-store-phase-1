import 'dart:async';

import '../models/app_user.dart';

class MockAuthException implements Exception {
  const MockAuthException({required this.code, required this.message});

  final String code;
  final String message;

  @override
  String toString() => message;
}

class _StoredUser {
  _StoredUser({required this.user, required this.password});

  AppUser user;
  final String password;
}

class AuthService {
  final Map<String, _StoredUser> _usersByEmail = <String, _StoredUser>{};
  final StreamController<AppUser?> _authStateController =
      StreamController<AppUser?>.broadcast();

  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;

  Stream<AppUser?> get authStateChanges => _authStateController.stream;

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw const MockAuthException(
        code: 'invalid-email',
        message: 'The email address is invalid.',
      );
    }

    final _StoredUser? existingUser = _usersByEmail[normalizedEmail];
    if (existingUser == null) {
      throw const MockAuthException(
        code: 'user-not-found',
        message: 'No account found for this email.',
      );
    }

    if (existingUser.password != password) {
      throw const MockAuthException(
        code: 'wrong-password',
        message: 'Incorrect email or password.',
      );
    }

    _currentUser = existingUser.user;
    _authStateController.add(_currentUser);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty) {
      throw const MockAuthException(
        code: 'invalid-email',
        message: 'The email address is invalid.',
      );
    }

    if (_usersByEmail.containsKey(normalizedEmail)) {
      throw const MockAuthException(
        code: 'email-already-in-use',
        message: 'An account with this email already exists.',
      );
    }

    if (password.length < 6) {
      throw const MockAuthException(
        code: 'weak-password',
        message: 'Please choose a stronger password.',
      );
    }

    final AppUser user = AppUser(
      uid: 'user_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      phone: '',
      address: '',
    );

    _usersByEmail[normalizedEmail] = _StoredUser(user: user, password: password);
    _currentUser = user;
    _authStateController.add(_currentUser);
  }

  Future<void> signOut() async {
    _currentUser = null;
    _authStateController.add(null);
  }

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
    required String address,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    final String trimmedUid = uid.trim();

    _StoredUser? foundUser;
    String? foundKey;
    for (final MapEntry<String, _StoredUser> entry in _usersByEmail.entries) {
      if (entry.value.user.uid == trimmedUid) {
        foundUser = entry.value;
        foundKey = entry.key;
        break;
      }
    }

    if (foundUser == null || foundKey == null) {
      throw const MockAuthException(
        code: 'user-not-found',
        message: 'Unable to update profile for this account.',
      );
    }

    if (normalizedEmail != foundKey && _usersByEmail.containsKey(normalizedEmail)) {
      throw const MockAuthException(
        code: 'email-already-in-use',
        message: 'An account with this email already exists.',
      );
    }

    final AppUser updatedUser = foundUser.user.copyWith(
      name: name.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      address: address.trim(),
    );

    final _StoredUser updatedStored = _StoredUser(
      user: updatedUser,
      password: foundUser.password,
    );

    _usersByEmail.remove(foundKey);
    _usersByEmail[normalizedEmail] = updatedStored;

    if (_currentUser?.uid == trimmedUid) {
      _currentUser = updatedUser;
      _authStateController.add(_currentUser);
    }
  }

  Future<AppUser?> getUserByUid(String uid) async {
    final String trimmedUid = uid.trim();
    for (final _StoredUser user in _usersByEmail.values) {
      if (user.user.uid == trimmedUid) {
        return user.user;
      }
    }

    return null;
  }
}
