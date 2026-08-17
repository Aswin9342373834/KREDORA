import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';
import 'activity_service.dart';

class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String dateOfBirth;
  final String gender;
  final String address;
  final String? profileImageUrl;
  final String kycStatus;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.dateOfBirth,
    required this.gender,
    required this.address,
    this.profileImageUrl,
    required this.kycStatus,
    this.createdAt,
    this.updatedAt,
  });

  String get verificationStatus => kycStatus;

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? 'Kredora User',
      email: map['email']?.toString() ?? '',
      phone: map['phone']?.toString() ?? '',
      dateOfBirth: map['date_of_birth']?.toString() ?? '',
      gender: map['gender']?.toString() ?? 'Not Specified',
      address: map['address']?.toString() ?? '',
      profileImageUrl: map['profile_image_url']?.toString() ?? map['profile_photo']?.toString(),
      kycStatus: map['kyc_status']?.toString() ?? map['verification_status']?.toString() ?? 'pending',
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'date_of_birth': dateOfBirth,
      'gender': gender,
      'address': address,
      'profile_image_url': profileImageUrl,
      'kyc_status': kycStatus,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static UserProfile empty([String? userId]) {
    return UserProfile(
      id: userId ?? 'guest',
      fullName: 'Kredora User',
      email: '',
      phone: '',
      dateOfBirth: '',
      gender: 'Not Specified',
      address: '',
      kycStatus: 'pending',
    );
  }

  static UserProfile defaultProfile([String? userId]) => empty(userId);
}

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  SupabaseClient get _client => SupabaseService.client;

  /// Stream profile changes in Realtime
  Stream<UserProfile> streamProfile() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(UserProfile.empty(null));
    }

    try {
      return _client
          .from('profiles')
          .stream(primaryKey: ['id'])
          .eq('id', userId)
          .map((data) {
            if (data.isNotEmpty) {
              return UserProfile.fromMap(data.first);
            }
            return UserProfile.empty(userId);
          });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] Realtime stream error: $e');
      }
      return Stream.value(UserProfile.empty(userId));
    }
  }

  /// Get current user profile from Supabase
  Future<UserProfile> getProfile() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return UserProfile.empty(null);
    }

    try {
      final res = await _client
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (res != null) {
        return UserProfile.fromMap(res);
      }
      return await createProfile(userId: userId);
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] PostgrestException getting profile: ${e.code} - ${e.message}');
      }
      return UserProfile.empty(userId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] Error getting profile: $e');
      }
      return UserProfile.empty(userId);
    }
  }

  /// Create an initial profile in Supabase
  Future<UserProfile> createProfile({
    required String userId,
    String? fullName,
    String? email,
    String? phone,
  }) async {
    final currentUser = _client.auth.currentUser;
    final payload = {
      'id': userId,
      'full_name': fullName ?? currentUser?.userMetadata?['full_name'] ?? 'Kredora User',
      'email': email ?? currentUser?.email ?? '',
      'phone': phone ?? currentUser?.phone ?? '',
      'date_of_birth': '',
      'gender': 'Not Specified',
      'address': '',
      'kyc_status': 'pending',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final res = await _client.from('profiles').upsert(payload).select().single();
      return UserProfile.fromMap(res);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] Profile creation note: $e');
      }
      return UserProfile.fromMap(payload);
    }
  }

  /// Update profile in Supabase with friendly error handling
  Future<UserProfile> updateProfile({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    String? dateOfBirth,
    String? gender,
    String? profileImageUrl,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      throw Exception('User session expired. Please log in again.');
    }

    final updateData = <String, dynamic>{
      'id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'date_of_birth': dateOfBirth ?? '',
      'gender': gender ?? 'Not Specified',
      'profile_image_url': ?profileImageUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final res = await _client.from('profiles').upsert(updateData).select().single();

      // Log activity
      try {
        await ActivityService.instance.logActivity(
          activityType: 'PROFILE_UPDATED',
          title: 'Profile Updated',
          description: 'Updated personal identity information',
        );
      } catch (_) {}

      return UserProfile.fromMap(res);
    } on PostgrestException catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] updateProfile PostgrestException: ${e.code} - ${e.message}');
      }
      if (e.code == 'PGRST205' || e.message.contains('schema cache')) {
        throw Exception(
          'Profile storage table is not initialized. Please execute supabase_schema.sql in your Supabase SQL Editor.',
        );
      } else if (e.code == '42501' || e.message.toLowerCase().contains('policy') || e.message.toLowerCase().contains('permission')) {
        throw Exception('Permission denied. Please check your Supabase RLS security policies.');
      }
      throw Exception('Database error: ${e.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[ProfileService] updateProfile Error: $e');
      }
      final msg = e.toString().replaceAll('Exception: ', '').trim();
      throw Exception(msg.isNotEmpty ? msg : 'Failed to update profile. Please try again.');
    }
  }
}
