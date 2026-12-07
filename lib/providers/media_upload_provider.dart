import 'package:flutter/foundation.dart';

import '../data/repositories/media_repository.dart';
import '../data/repositories/supabase_media_repository.dart';

enum UploadStatus { idle, uploading, success, error }

/// Менеджер стану завантаження медіафайлів у хмарне сховище (Firebase Storage).
class MediaUploadProvider extends ChangeNotifier {
  MediaUploadProvider({MediaRepository? repository})
      : _repository = repository ?? SupabaseMediaRepository();

  final MediaRepository _repository;

  UploadStatus _status = UploadStatus.idle;
  double _progress = 0;
  String? _downloadUrl;
  String? _errorMessage;

  UploadStatus get status => _status;
  bool get isUploading => _status == UploadStatus.uploading;
  double get progress => _progress;
  String? get downloadUrl => _downloadUrl;
  String? get errorMessage => _errorMessage;

  /// Завантажує фото велосипеда і повертає посилання (або null при помилці).
  Future<String?> uploadBikePhoto(String bikeId, Uint8List data) async {
    _status = UploadStatus.uploading;
    _progress = 0;
    _errorMessage = null;
    notifyListeners();
    try {
      final url = await _repository.uploadBikePhoto(
        bikeId: bikeId,
        data: data,
        onProgress: (p) {
          _progress = p;
          notifyListeners();
        },
      );
      _downloadUrl = url;
      _status = UploadStatus.success;
      notifyListeners();
      return url;
    } catch (e) {
      _status = UploadStatus.error;
      _errorMessage = 'Не вдалося завантажити файл: $e';
      notifyListeners();
      return null;
    }
  }

  void reset() {
    _status = UploadStatus.idle;
    _progress = 0;
    _downloadUrl = null;
    _errorMessage = null;
    notifyListeners();
  }
}
