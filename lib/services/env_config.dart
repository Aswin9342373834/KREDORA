import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static const String defaultSupabaseUrl = 'https://aisrfvmjfzdsrobwzyeq.supabase.co';
  static const String defaultSupabaseAnonKey = 'sb_publishable_cyfOTp1_p9sn44lEV1cBaw_viHMn8YM';

  static Future<void> init() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Fallback gracefully if .env asset is not present
    }
  }

  static String get supabaseUrl {
    return dotenv.env['SUPABASE_URL'] ?? defaultSupabaseUrl;
  }

  static String get supabaseAnonKey {
    return dotenv.env['SUPABASE_ANON_KEY'] ?? defaultSupabaseAnonKey;
  }

  static String get authMode {
    return dotenv.env['AUTH_MODE'] ?? 'demo';
  }

  static bool get isDemoAuth => authMode.toLowerCase() == 'demo';
}
