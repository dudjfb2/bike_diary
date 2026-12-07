/// Налаштування Supabase Storage.
/// Заповніть значення зі свого проєкту Supabase:
/// Project Settings → API (Project URL та anon public key).
class SupabaseConfig {
  SupabaseConfig._();

  /// Наприклад: https://abcdefgh.supabase.co
  static const String url = 'https://decewncuvbqsierqxvjr.supabase.co';

  /// anon public key (Project Settings → API).
  static const String anonKey = 'sb_publishable_NESLMQcejXsdawQ-bxtvhg_-BFsSuXM';

  /// Назва публічного bucket.
  static const String bucket = 'images';

  static bool get isConfigured =>
      !url.contains('YOUR_PROJECT_ID') && !anonKey.contains('YOUR_SUPABASE');
}
