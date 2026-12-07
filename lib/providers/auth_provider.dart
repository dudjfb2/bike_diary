import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../data/repositories/auth_repository.dart';

/// Провайдер стану авторизації та керування профілем користувача (Provider pattern).
/// Задовольняє вимоги ЛР №5 (п. 3.1 та 3.2).
class AuthProvider extends ChangeNotifier {
  AuthProvider({AuthRepository? authRepository})
      : _authRepository = authRepository ?? AuthRepository.instance {
    _initAuthListener();
  }

  final AuthRepository _authRepository;
  StreamSubscription<User?>? _authSubscription;

  User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  User? get currentUser => _currentUser ?? _authRepository.currentUser;
  bool get isAuthenticated => currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void _initAuthListener() {
    _currentUser = _authRepository.currentUser;
    _authSubscription = _authRepository.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Авторизація за email та паролем.
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.signIn(email: email, password: password);
      _currentUser = _authRepository.currentUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Реєстрація нового користувача.
  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.signUp(
        email: email,
        password: password,
        displayName: displayName,
      );
      _currentUser = _authRepository.currentUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Вхід через обліковий запис Google.
  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.signInWithGoogle();
      _currentUser = _authRepository.currentUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Оновлення імені користувача в профілі.
  Future<bool> updateDisplayName(String newName) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.updateDisplayName(newName);
      _currentUser = _authRepository.currentUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Оновлення фотографії профілю.
  Future<bool> updatePhotoUrl(String photoUrl) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.updatePhotoUrl(photoUrl);
      _currentUser = _authRepository.currentUser;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Скидання пароля через email.
  Future<bool> resetPassword(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.resetPassword(email: email);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Зміна пароля з обов'язковою ре-автентифікацією.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = AuthRepository.mapFirebaseError(e);
      _setLoading(false);
      return false;
    }
  }

  /// Вихід з облікового запису.
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authRepository.signOut();
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }
}

