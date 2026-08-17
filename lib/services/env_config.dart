import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class EnvConfig {
  EnvConfig._();

  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? '';

  static String get supabasePublishableKey =>
      dotenv.env['SUPABASE_PUBLISHABLE_KEY'] ??
      dotenv.env['SUPABASE_ANON_KEY'] ??
      '';

  // Backward-compatible alias
  static String get supabaseAnonKey => supabasePublishableKey;

  static String get authMode =>
      dotenv.env['AUTH_MODE'] ?? 'demo';

  static bool get isDemoAuth => authMode.toLowerCase() == 'demo';

  static Future<void> init() async {
    try {
      await dotenv.load(fileName: '.env');
      if (kDebugMode) {
        debugPrint('SUPABASE_URL_FOUND=${supabaseUrl.isNotEmpty}');
        debugPrint('SUPABASE_KEY_FOUND=${supabasePublishableKey.isNotEmpty}');
      }
    } catch (_) {
      if (kDebugMode) {
        debugPrint('SUPABASE_URL_FOUND=false');
        debugPrint('SUPABASE_KEY_FOUND=false');
      }
    }
  }
}
