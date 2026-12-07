import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../services/analytics_service.dart';
import '../services/crashlytics_service.dart';

/// Репозиторій для роботи з Firebase Authentication.
///
/// Інкапсулює всю бізнес-логіку автентифікації, реєстрації,
/// відновлення доступу, зміни пароля та керування профілем
/// користувача через офіційні хмарні сервери Google Firebase.
class AuthRepository {
  AuthRepository._();

  static final AuthRepository instance = AuthRepository._();

  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;

  // ── Streams & Getters ────────────────────────────────────────────────

  /// Потік змін стану авторизації (вхід, вихід, автоматичне відновлення сеансу).
  Stream<User?> get authStateChanges {
    try {
      return _firebaseAuth.authStateChanges();
    } catch (_) {
      // Захист на випадок ізольованих unit/widget-тестів без ініціалізації Firebase
      return const Stream.empty();
    }
  }

  /// Поточний авторизований користувач Firebase (null, якщо користувач не увійшов).
  User? get currentUser {
    try {
      return _firebaseAuth.currentUser;
    } catch (_) {
      return null;
    }
  }

  /// Чи авторизований користувач у системі.
  bool get isSignedIn => currentUser != null;

  // ── Email / Password ─────────────────────────────────────────────────

  /// Реєструє нового користувача з [email] та [password], встановлює [displayName].
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(displayName.trim());
      await user.reload();
      await CrashlyticsService.instance.setUserId(user.uid);
      await AnalyticsService.instance.setUserId(user.uid);
    }
    await AnalyticsService.instance.logSignUp('email');
  }

  /// Авторизує існуючого користувача за допомогою [email] та [password].
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user != null) {
      await CrashlyticsService.instance.setUserId(user.uid);
      await AnalyticsService.instance.setUserId(user.uid);
    }
    await AnalyticsService.instance.logLogin('email');
  }

  // ── Google Sign-In ───────────────────────────────────────────────────

  /// Авторизація через обліковий запис Google з прив'язкою до Firebase.
  Future<void> signInWithGoogle() async {
    UserCredential userCredential;
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      userCredential = await _firebaseAuth.signInWithPopup(provider);
    } else {
      await GoogleSignIn.instance.initialize();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      userCredential = await _firebaseAuth.signInWithCredential(credential);
    }

    final user = userCredential.user;
    if (user != null) {
      await CrashlyticsService.instance.setUserId(user.uid);
      await AnalyticsService.instance.setUserId(user.uid);
    }
    await AnalyticsService.instance.logLogin('google');
  }

  // ── Password Management ──────────────────────────────────────────────

  /// Відправляє лист для скидання пароля на вказаний [email].
  Future<void> resetPassword({required String email}) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
    await AnalyticsService.instance.logEvent(
      name: 'password_reset_sent',
      parameters: {'email_domain': email.split('@').last},
    );
  }

  /// Повторна автентифікація поточного користувача через [password].
  ///
  /// Необхідна перед виконанням критичних операцій (наприклад, зміною пароля),
  /// щоб запобігти помилці `requires-recent-login`.
  Future<void> reauthenticate({required String password}) async {
    final user = currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Користувач не авторизований.',
      );
    }

    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: password,
    );
    await user.reauthenticateWithCredential(credential);
  }

  /// Змінює пароль поточного користувача з обов'язковою повторною автентифікацією.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = currentUser;
    if (user == null || user.email == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Користувач не авторизований.',
      );
    }

    // Спочатку виконуємо ре-автентифікацію поточним паролем
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);

    await AnalyticsService.instance.logEvent(name: 'password_changed');
  }

  // ── Profile Management ───────────────────────────────────────────────

  /// Оновлює ім'я користувача (displayName) у профілі Firebase.
  Future<void> updateDisplayName(String displayName) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Користувач не авторизований.',
      );
    }
    await user.updateDisplayName(displayName.trim());
    await user.reload();
    await AnalyticsService.instance.logEvent(
      name: 'profile_updated',
      parameters: {'field': 'displayName'},
    );
  }

  /// Оновлює посилання на фотографію профілю (photoURL) у Firebase.
  Future<void> updatePhotoUrl(String photoUrl) async {
    final user = currentUser;
    if (user == null) {
      throw FirebaseAuthException(
        code: 'no-user',
        message: 'Користувач не авторизований.',
      );
    }
    await user.updatePhotoURL(photoUrl.trim());
    await user.reload();
    await AnalyticsService.instance.logEvent(
      name: 'profile_updated',
      parameters: {'field': 'photoURL'},
    );
  }

  // ── Sign Out ─────────────────────────────────────────────────────────

  /// Завершує сеанс користувача у Firebase та Google Sign-In.
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
    await _firebaseAuth.signOut();
    await AnalyticsService.instance.logEvent(name: 'sign_out');
  }

  // ── Error Message Mapping ────────────────────────────────────────────

  /// Перетворює коди помилок Firebase Authentication на зрозумілі повідомлення українською.
  static String mapFirebaseError(dynamic error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'Ця електронна пошта вже зареєстрована.';
        case 'invalid-email':
          return 'Невірний формат електронної пошти.';
        case 'weak-password':
          return 'Пароль занадто слабкий. Має містити не менше 6-8 символів.';
        case 'user-not-found':
          return 'Користувача з такою електронною поштою не знайдено.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Невірний логін або пароль.';
        case 'user-disabled':
          return 'Цей обліковий запис було заблоковано.';
        case 'too-many-requests':
          return 'Забагато невдалих спроб. Будь ласка, зачекайте та спробуйте пізніше.';
        case 'requires-recent-login':
          return 'Для виконання цієї дії потрібен свіжий сеанс. Будь ласка, увійдіть повторно.';
        case 'network-request-failed':
          return 'Помилка мережі. Будь ласка, перевірте з\'єднання з інтернетом.';
        case 'credential-already-in-use':
          return 'Цей спосіб авторизації вже зв\'язаний з іншим акаунтом.';
        case 'operation-not-allowed':
          return 'Цей метод авторизації не активовано в налаштуваннях Firebase.';
        case 'no-user':
          return 'Користувач не авторизований у системі.';
        default:
          return error.message != null && error.message!.isNotEmpty
              ? 'Помилка авторизації: ${error.message}'
              : 'Помилка (${error.code}). Спробуйте ще раз.';
      }
    }
    return 'Виникла непередбачена помилка: ${error.toString()}';
  }
}
