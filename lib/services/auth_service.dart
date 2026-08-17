import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  fb_auth.FirebaseAuth? get _fbAuth {
    try {
      return fb_auth.FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  SupabaseClient get _client => SupabaseService.client;

  bool isLoggedIn() {
    try {
      if (_fbAuth?.currentUser != null) return true;
    } catch (_) {}
    try {
      return _client.auth.currentSession != null ||
          _client.auth.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  fb_auth.User? get currentFirebaseUser {
    try {
      return _fbAuth?.currentUser;
    } catch (_) {
      return null;
    }
  }

  String? get currentUserId {
    try {
      final uid = _fbAuth?.currentUser?.uid;
      if (uid != null && uid.isNotEmpty) return uid;
    } catch (_) {}
    try {
      return _client.auth.currentUser?.id ?? SupabaseService.currentUserId;
    } catch (_) {
      return null;
    }
  }

  String? get currentPhoneNumber {
    try {
      final phone = _fbAuth?.currentUser?.phoneNumber;
      if (phone != null && phone.isNotEmpty) return phone;
    } catch (_) {}
    try {
      return _client.auth.currentUser?.phone;
    } catch (_) {
      return null;
    }
  }

  /// Send Phone OTP via Firebase Phone Authentication
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(String errorMessage) onVerificationFailed,
    Function(fb_auth.PhoneAuthCredential credential)? onVerificationCompleted,
    Function(String verificationId)? onCodeAutoRetrievalTimeout,
    int? forceResendingToken,
    Duration timeout = const Duration(seconds: 60),
  }) async {
    final cleaned = phoneNumber.trim();
    if (cleaned.isEmpty) {
      onVerificationFailed('Please enter a valid mobile number.');
      return;
    }

    final fb = _fbAuth;
    if (fb == null) {
      onVerificationFailed('Firebase Authentication is not initialized.');
      return;
    }

    try {
      await fb.verifyPhoneNumber(
        phoneNumber: cleaned,
        timeout: timeout,
        forceResendingToken: forceResendingToken,
        verificationCompleted: (fb_auth.PhoneAuthCredential credential) async {
          try {
            final userCredential = await fb.signInWithCredential(credential);
            if (userCredential.user != null) {
              await _ensureProfileExists(
                cleaned,
                userCredential.user!.uid,
              );
            }
            if (onVerificationCompleted != null) {
              onVerificationCompleted(credential);
            }
          } catch (e) {
            onVerificationFailed(getFriendlyErrorMessage(e));
          }
        },
        verificationFailed: (fb_auth.FirebaseAuthException e) {
          onVerificationFailed(getFriendlyErrorMessage(e));
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          if (onCodeAutoRetrievalTimeout != null) {
            onCodeAutoRetrievalTimeout(verificationId);
          }
        },
      );
    } catch (e) {
      onVerificationFailed(getFriendlyErrorMessage(e));
    }
  }

  /// Verify OTP using Firebase Phone Auth Credential
  Future<fb_auth.UserCredential> verifyPhoneOtp({
    required String verificationId,
    required String otp,
    required String phoneNumber,
  }) async {
    final cleanedOtp = otp.trim();
    if (cleanedOtp.length != 6) {
      throw Exception('Please enter a valid 6-digit OTP code.');
    }

    final fb = _fbAuth;
    if (fb == null) {
      throw Exception('Firebase Authentication is not initialized.');
    }

    try {
      final fb_auth.PhoneAuthCredential credential =
          fb_auth.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: cleanedOtp,
      );

      final userCredential = await fb.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        await _ensureProfileExists(phoneNumber, user.uid);
      }

      return userCredential;
    } catch (e) {
      throw Exception(getFriendlyErrorMessage(e));
    }
  }

  /// Ensure user profile and login activity exist in Supabase
  Future<void> _ensureProfileExists(String phone, String userId) async {
    try {
      final existing = await _client
          .from('profiles')
          .select('id')
          .eq('id', userId)
          .maybeSingle();

      if (existing == null) {
        await _client.from('profiles').upsert({
          'id': userId,
          'full_name': 'Kredora User',
          'phone': phone,
          'email': '',
          'address': '',
          'gender': 'Not Specified',
          'kyc_status': 'verified',
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        });
      }

      await _client.from('activity_logs').insert({
        'user_id': userId,
        'activity_type': 'LOGIN',
        'title': 'Login Successful',
        'description': 'Authenticated via Firebase SMS OTP',
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // Supabase record creation handled gracefully
    }
  }

  /// User-friendly error message parser
  static String getFriendlyErrorMessage(dynamic error) {
    if (error is fb_auth.FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-phone-number':
          return 'The mobile number entered is invalid. Please check and try again.';
        case 'invalid-verification-code':
          return 'Invalid OTP. Please check the code and try again.';
        case 'invalid-verification-id':
        case 'session-expired':
          return 'OTP session has expired. Please request a new OTP.';
        case 'too-many-requests':
          return 'Too many requests. Please wait a few moments and try again.';
        case 'quota-exceeded':
          return 'SMS quota exceeded. Please try again later or use a test number.';
        case 'network-request-failed':
          return 'Network error. Please check your internet connection and try again.';
        case 'app-not-authorized':
        case 'appVerificationFailed':
          return 'App verification failed. Please ensure Firebase configuration and SHA-1 fingerprints are registered.';
        case 'user-disabled':
          return 'This user account has been disabled.';
        case 'operation-not-allowed':
          return 'Phone authentication is not enabled in Firebase Console.';
        default:
          return error.message ?? 'Authentication error occurred (${error.code}).';
      }
    }

    final errStr = error.toString().replaceAll('Exception: ', '').trim();
    if (errStr.isEmpty) {
      return 'An unexpected error occurred. Please try again.';
    }
    return errStr;
  }

  /// Sign out from Firebase and Supabase
  Future<void> signOut() async {
    try {
      await _fbAuth?.signOut();
    } catch (_) {}
    try {
      await _client.auth.signOut();
    } catch (_) {}
  }
}
