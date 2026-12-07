import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repositories/cloud_repository.dart';

/// Стан останньої операції створення / редагування / видалення.
enum SaveStatus { idle, saving, success, error }

/// Базовий менеджер стану для колекцій, синхронізованих із Cloud Firestore.
///
/// - підписується на потік репозиторію (синхронізація в реальному часі);
/// - виконує оптимістичне оновлення локального списку та відкочує його
///   у разі помилки запису;
/// - надає [saveStatus] / [errorMessage] для відображення стану в UI.
abstract class CloudListProvider<T> extends ChangeNotifier {
  CloudListProvider(this.repository) {
    _subscribe();
  }

  final CloudRepository<T> repository;
  final List<T> store = [];

  StreamSubscription<List<T>>? _subscription;
  bool _isLoading = true;
  bool _disposed = false;
  SaveStatus _saveStatus = SaveStatus.idle;
  String? _errorMessage;

  /// Ідентифікатор елемента (потрібен для оптимістичних оновлень).
  String idOf(T item);

  bool get isLoading => _isLoading;
  SaveStatus get saveStatus => _saveStatus;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _saveStatus == SaveStatus.saving;

  void _subscribe() {
    try {
      _subscription = repository.watchAll().listen(
        (data) {
          store
            ..clear()
            ..addAll(data);
          _isLoading = false;
          _safeNotify();
        },
        onError: (Object e) {
          _isLoading = false;
          _errorMessage = 'Помилка синхронізації: $e';
          _safeNotify();
        },
      );
    } catch (e) {
      // Firebase може бути не ініціалізований (наприклад, у тестах).
      _isLoading = false;
      debugPrint('CloudListProvider: sync unavailable: $e');
    }
  }

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  /// Скидає статус операції в [SaveStatus.idle].
  void resetStatus() {
    _saveStatus = SaveStatus.idle;
    _errorMessage = null;
    _safeNotify();
  }

  /// Створення елемента (Create).
  Future<bool> createItem(T item) => _mutate(
        () => store.insert(0, item),
        () => repository.add(item),
      );

  /// Оновлення елемента (Update).
  Future<bool> updateItem(T item) {
    final i = store.indexWhere((e) => idOf(e) == idOf(item));
    return _mutate(
      () {
        if (i != -1) store[i] = item;
      },
      () => repository.update(item),
    );
  }

  /// Видалення елемента (Delete).
  Future<bool> deleteItem(String id) => _mutate(
        () => store.removeWhere((e) => idOf(e) == id),
        () => repository.delete(id),
      );

  Future<bool> _mutate(
    void Function() optimistic,
    Future<void> Function() remote,
  ) async {
    final backup = List<T>.of(store);
    optimistic();
    _saveStatus = SaveStatus.saving;
    _errorMessage = null;
    _safeNotify();
    try {
      await remote();
      _saveStatus = SaveStatus.success;
      _safeNotify();
      return true;
    } catch (e) {
      store
        ..clear()
        ..addAll(backup);
      _saveStatus = SaveStatus.error;
      _errorMessage = 'Не вдалося зберегти зміни: $e';
      _safeNotify();
      return false;
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
