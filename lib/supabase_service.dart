import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  SupabaseService._();

  static SupabaseClient get client => Supabase.instance.client;

  static bool get isLoggedIn => client.auth.currentSession != null;

  static Future<void> signOut() async {
    await client.auth.signOut();
  }
}
