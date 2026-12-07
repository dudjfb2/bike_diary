import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

/// Контракт репозиторію для роботи з медіафайлами у хмарному сховищі.
abstract class MediaRepository {
  /// Завантажує фото велосипеда та повертає публічне посилання (download URL).
  Future<String> uploadBikePhoto({
    required String bikeId,
    required Uint8List data,
    String contentType,
    void Function(double progress)? onProgress,
  });

  Future<void> deleteByUrl(String url);
}

/// Реалізація на базі Firebase Storage: `users/{uid}/bikes/{bikeId}/{ts}.jpg`.
class FirebaseMediaRepository implements MediaRepository {
  FirebaseMediaRepository({FirebaseStorage? storage, FirebaseAuth? auth})
      : _storageOverride = storage,
        _authOverride = auth;

  final FirebaseStorage? _storageOverride;
  final FirebaseAuth? _authOverride;

  FirebaseStorage get _storage => _storageOverride ?? FirebaseStorage.instance;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  @override
  Future<String> uploadBikePhoto({
    required String bikeId,
    required Uint8List data,
    String contentType = 'image/jpeg',
    void Function(double progress)? onProgress,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('Користувач не авторизований');
    }
    // Посилання має вказувати на вкладений шлях, а не на корінь bucket.
    final ref = _storage.ref().child(
        'users/${user.uid}/bikes/$bikeId/${DateTime.now().millisecondsSinceEpoch}.jpg');

    final task = ref.putData(data, SettableMetadata(contentType: contentType));
    task.snapshotEvents.listen((s) {
      if (s.totalBytes > 0) {
        onProgress?.call(s.bytesTransferred / s.totalBytes);
      }
    });
    await task;
    return ref.getDownloadURL();
  }

  @override
  Future<void> deleteByUrl(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } on FirebaseException {
      // Файл може бути зовнішнім посиланням або вже видаленим — ігноруємо.
    }
  }
}
