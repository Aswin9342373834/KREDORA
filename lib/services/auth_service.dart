import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';
import 'env_config.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  SupabaseClient get _client => SupabaseService.client;
  static String? _demoUserId;
  static bool _demoLoggedIn = false;

  Future<void> initialize() async {
    await SupabaseService.initialize();
  }

  bool isLoggedIn() =>
      _client.auth.currentSession != null ||
      _client.auth.currentUser != null ||
      _demoLoggedIn;

  User? getCurrentUser() => _client.auth.currentUser;

  String? get currentUserId =>
      _client.auth.currentUser?.id ?? _demoUserId ?? SupabaseService.currentUserId;

  /// Send OTP to user's phone number
  Future<void> sendOtp(String phone) async {
    try {
      await _client.auth.signInWithOtp(
        phone: phone,
      );
    } catch (e) {
      if (!EnvConfig.isDemoAuth) {
        rethrow;
      }
      // Demo mode: OTP 123456 is always ready
    }
  }

  /// Backward-compatible alias
  Future<void> sendPhoneOtp(String phone) => sendOtp(phone);

  /// Verify OTP token
  Future<AuthResponse> verifyOtp(String phone, String otp) async {
    // 1. Demo Mode Bypass / Provisioning
    if (EnvConfig.isDemoAuth && otp == '123456') {
      final cleanDigits = phone.replaceAll(RegExp(r'[^0-9]'), '');
      final demoEmail = 'user_${cleanDigits.isNotEmpty ? cleanDigits : "9342373834"}@kredora.io';
      const demoPass = 'KredoraSecure@2026';

      // First attempt: Sign in with demo email credentials
      try {
        final signInRes = await _client.auth.signInWithPassword(
          email: demoEmail,
          password: demoPass,
        );
        if (signInRes.session != null || signInRes.user != null) {
          _demoLoggedIn = true;
          _demoUserId = signInRes.user?.id;
          await _ensureProfileExists(phone, signInRes.user?.id);
          return signInRes;
        }
      } catch (_) {}

      // Second attempt: Sign up with demo email credentials (without phone root param so no SMS gateway required)
      try {
        final signUpRes = await _client.auth.signUp(
          email: demoEmail,
          password: demoPass,
          data: {
            'full_name': 'Aswin M',
            'phone': phone,
          },
        );
        if (signUpRes.session != null || signUpRes.user != null) {
          _demoLoggedIn = true;
          _demoUserId = signUpRes.user?.id;
          await _ensureProfileExists(phone, signUpRes.user?.id);
          return signUpRes;
        }
      } catch (_) {}

      // Third attempt: Standard Phone OTP in Supabase if configured
      try {
        final response = await _client.auth.verifyOTP(
          phone: phone,
          token: otp,
          type: OtpType.sms,
        );
        if (response.session != null || response.user != null) {
          _demoLoggedIn = true;
          _demoUserId = response.user?.id;
          await _ensureProfileExists(phone, response.user?.id);
          return response;
        }
      } catch (_) {}

      // Fallback: Set demo session active
      _demoLoggedIn = true;
      _demoUserId = '00000000-0000-0000-0000-000000000001';
      await _ensureProfileExists(phone, _demoUserId);

      return AuthResponse(
        user: User(
          id: _demoUserId!,
          appMetadata: {},
          userMetadata: {'full_name': 'Aswin M', 'phone': phone},
          aud: 'authenticated',
          createdAt: DateTime.now().toIso8601String(),
        ),
      );
    }

    // 2. Production verification
    final response = await _client.auth.verifyOTP(
      phone: phone,
      token: otp,
      type: OtpType.sms,
    );

    if (response.session != null || response.user != null) {
      await _ensureProfileExists(phone, response.user?.id);
    }

    return response;
  }

  /// Backward-compatible alias
  Future<AuthResponse> verifyPhoneOtp({
    required String phoneNumber,
    required String otp,
  }) => verifyOtp(phoneNumber, otp);

  Future<void> _ensureProfileExists(String phone, [String? userId]) async {
    final effectiveId = userId ?? _client.auth.currentUser?.id ?? _demoUserId;
    if (effectiveId == null) return;

    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('id', effectiveId)
          .maybeSingle();

      if (existing == null) {
        await _client.from('profiles').upsert({
          'id': effectiveId,
          'full_name': 'Aswin M',
          'phone': phone,
          'email': 'aswin@kredora.io',
          'address': 'Chennai, Tamil Nadu, India',
          'gender': 'Male',
          'kyc_status': 'verified',
        });

        await _client.from('activity_logs').insert({
          'user_id': effectiveId,
          'activity_type': 'LOGIN',
          'title': 'Login Successful',
          'description': 'Authenticated via KREDORA Secure OTP',
        });
      }
    } catch (_) {}
  }

  /// Sign out
  Future<void> signOut() async {
    _demoLoggedIn = false;
    _demoUserId = null;
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }
}
