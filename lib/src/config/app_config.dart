abstract final class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: '',
  );

  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: '',
  );

  static const userId = String.fromEnvironment(
    'FEED_USER_ID',
    defaultValue: 'user_123',
  );

  static const pageSize = 10;

  static const likeDebounceMs = 350;
  static const likeRetryDebounceMs = 120;

  static bool get isSupabaseConfigured {
    return supabaseUrl.startsWith('https://') && supabaseAnonKey.isNotEmpty;
  }
}
