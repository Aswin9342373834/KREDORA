import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/env_config.dart';

class SupabaseService {
  SupabaseService._();

  static SupabaseClient? _customClient;
  static set customClient(SupabaseClient? c) => _customClient = c;

  static SupabaseClient get client {
    if (_customClient != null) return _customClient!;
    return Supabase.instance.client;
  }

  static User? get currentUser {
    try {
      return client.auth.currentUser;
    } catch (_) {
      return null;
    }
  }

  static Session? get currentSession {
    try {
      return client.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  static String? get currentUserId {
    try {
      final fbUser = fb_auth.FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        return fbUser.uid;
      }
    } catch (_) {}
    return currentUser?.id;
  }

  static bool get isLoggedIn {
    try {
      if (fb_auth.FirebaseAuth.instance.currentUser != null) {
        return true;
      }
    } catch (_) {}
    return currentSession != null;
  }

  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;

  static Future<void> initialize() async {
    await EnvConfig.init();

    if (EnvConfig.supabaseUrl.isEmpty) {
      throw Exception('SUPABASE_URL is missing');
    }

    if (EnvConfig.supabasePublishableKey.isEmpty) {
      throw Exception('SUPABASE_PUBLISHABLE_KEY is missing');
    }

    await Supabase.initialize(
      url: EnvConfig.supabaseUrl,
      publishableKey: EnvConfig.supabasePublishableKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  }

  static Future<void> signOut() async {
    try {
      await fb_auth.FirebaseAuth.instance.signOut();
    } catch (_) {}
    try {
      await client.auth.signOut();
    } catch (_) {}
  }
}
