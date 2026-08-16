import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/env_config.dart';
import 'services/auth_service.dart';

class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;

  static User? get currentUser => client.auth.currentUser ?? AuthService.instance.getCurrentUser();

  static String? get currentUserId => client.auth.currentUser?.id ?? AuthService.instance.currentUserId;

  static bool get isLoggedIn => client.auth.currentSession != null || AuthService.instance.isLoggedIn();

  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  static Future<void> initialize() async {
    await EnvConfig.init();
    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabaseAnonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }
}
