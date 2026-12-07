import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../services/supabase_config.dart';
import 'media_repository.dart';

/// Реалізація [MediaRepository] на базі Supabase Storage (REST API).
/// Файли зберігаються у публічному bucket: `users/{uid}/bikes/{bikeId}/{ts}.jpg`.
class SupabaseMediaRepository implements MediaRepository {
  SupabaseMediaRepository({http.Client? client, FirebaseAuth? auth})
      : _client = client ?? http.Client(),
        _authOverride = auth;

  final http.Client _client;
  final FirebaseAuth? _authOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  // Publishable-ключі (sb_publishable_...) не є JWT, тому передаються лише в apikey.
  Map<String, String> get _headers => {
        'apikey': SupabaseConfig.anonKey,
        if (!SupabaseConfig.anonKey.startsWith('sb_'))
          'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
      };

  String _publicUrl(String path) =>
      '${SupabaseConfig.url}/storage/v1/object/public/${SupabaseConfig.bucket}/$path';

  @override
  Future<String> uploadBikePhoto({
    required String bikeId,
    required Uint8List data,
    String contentType = 'image/jpeg',
    void Function(double progress)? onProgress,
  }) async {
    if (!SupabaseConfig.isConfigured) {
      throw StateError(
          'Supabase не налаштовано (lib/data/services/supabase_config.dart)');
    }
    final uid = _auth.currentUser?.uid ?? 'anonymous';
    final path =
        'users/$uid/bikes/$bikeId/${DateTime.now().millisecondsSinceEpoch}.jpg';

    onProgress?.call(0.1);
    final response = await _client.post(
      Uri.parse(
          '${SupabaseConfig.url}/storage/v1/object/${SupabaseConfig.bucket}/$path'),
      headers: {..._headers, 'Content-Type': contentType, 'x-upsert': 'true'},
      body: data,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Supabase ${response.statusCode}: ${response.body}');
    }
    onProgress?.call(1.0);
    return _publicUrl(path);
  }

  @override
  Future<void> deleteByUrl(String url) async {
    final prefix = _publicUrl('');
    if (!url.startsWith(prefix)) return;
    final path = url.substring(prefix.length);
    await _client.delete(
      Uri.parse(
          '${SupabaseConfig.url}/storage/v1/object/${SupabaseConfig.bucket}/$path'),
      headers: _headers,
    );
  }
}
