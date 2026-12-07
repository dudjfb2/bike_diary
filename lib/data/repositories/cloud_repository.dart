import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Базовий контракт репозиторію для роботи з колекцією даних користувача.
abstract class CloudRepository<T> {
  /// Потік усіх елементів колекції (синхронізація в реальному часі).
  Stream<List<T>> watchAll();

  /// Посторінкове завантаження елементів (page починається з 0).
  Future<List<T>> getPage(int page, int perPage);

  Future<void> add(T item);
  Future<void> update(T item);
  Future<void> delete(String id);
}

/// Універсальна реалізація репозиторію на базі Cloud Firestore.
/// Дані зберігаються у підколекції `users/{uid}/{collection}`.
class FirestoreUserCollection<T> implements CloudRepository<T> {
  FirestoreUserCollection({
    required this.collection,
    required this.fromMap,
    required this.toMap,
    required this.idOf,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestoreOverride = firestore,
        _authOverride = auth;

  final String collection;
  final T Function(String id, Map<String, dynamic> data) fromMap;
  final Map<String, dynamic> Function(T item) toMap;
  final String Function(T item) idOf;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  FirebaseFirestore get _db => _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection(collection);

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Користувач не авторизований');
    }
    return user.uid;
  }

  List<T> _mapSnapshot(QuerySnapshot<Map<String, dynamic>> snap) =>
      snap.docs.map((d) => fromMap(d.id, d.data())).toList();

  @override
  Stream<List<T>> watchAll() {
    return _auth.authStateChanges().asyncExpand((user) {
      if (user == null) return Stream.value(<T>[]);
      return _col(user.uid)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(_mapSnapshot);
    });
  }

  @override
  Future<List<T>> getPage(int page, int perPage) async {
    final snap = await _col(_uid)
        .orderBy('createdAt', descending: true)
        .limit((page + 1) * perPage)
        .get();
    final all = _mapSnapshot(snap);
    final start = page * perPage;
    if (start >= all.length) return <T>[];
    return all.sublist(start);
  }

  @override
  Future<void> add(T item) {
    return _col(_uid).doc(idOf(item)).set({
      ...toMap(item),
      'createdAt': DateTime.now().millisecondsSinceEpoch,
    });
  }

  @override
  Future<void> update(T item) {
    // merge: зберігає незмінне поле createdAt
    return _col(_uid)
        .doc(idOf(item))
        .set(toMap(item), SetOptions(merge: true));
  }

  @override
  Future<void> delete(String id) => _col(_uid).doc(id).delete();
}

/// Локальна in-memory реалізація (для тестів і режиму без Firebase).
class InMemoryRepository<T> implements CloudRepository<T> {
  InMemoryRepository({required this.idOf, List<T> initial = const []})
      : _items = List<T>.of(initial);

  final String Function(T item) idOf;
  final List<T> _items;
  final StreamController<List<T>> _controller =
      StreamController<List<T>>.broadcast();

  void _emit() => _controller.add(List.unmodifiable(_items));

  @override
  Stream<List<T>> watchAll() async* {
    yield List.unmodifiable(_items);
    yield* _controller.stream;
  }

  @override
  Future<List<T>> getPage(int page, int perPage) async {
    final start = page * perPage;
    if (start >= _items.length) return <T>[];
    final end = (start + perPage).clamp(0, _items.length);
    return _items.sublist(start, end);
  }

  @override
  Future<void> add(T item) async {
    _items.insert(0, item);
    _emit();
  }

  @override
  Future<void> update(T item) async {
    final i = _items.indexWhere((e) => idOf(e) == idOf(item));
    if (i != -1) {
      _items[i] = item;
      _emit();
    }
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((e) => idOf(e) == id);
    _emit();
  }
}
