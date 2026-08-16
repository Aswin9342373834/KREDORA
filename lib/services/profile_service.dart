import 'dart:async';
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

  // Backward compatibility alias for verificationStatus
  String get verificationStatus => kycStatus;

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id']?.toString() ?? '',
      fullName: map['full_name']?.toString() ?? 'Aswin M',
      email: map['email']?.toString() ?? 'aswin@example.com',
      phone: map['phone']?.toString() ?? '+91 98765 43210',
      dateOfBirth: map['date_of_birth']?.toString() ?? '2004-05-24',
      gender: map['gender']?.toString() ?? 'Male',
      address: map['address']?.toString() ?? 'Chennai, Tamil Nadu, India',
      profileImageUrl: map['profile_image_url']?.toString() ?? map['profile_photo']?.toString(),
      kycStatus: map['kyc_status']?.toString() ?? map['verification_status']?.toString() ?? 'Verified',
      createdAt: map['created_at'] != null ? DateTime.tryParse(map['created_at'].toString()) : null,
      updatedAt: map['updated_at'] != null ? DateTime.tryParse(map['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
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

  static UserProfile defaultProfile(String? userId) {
    return UserProfile(
      id: userId ?? 'guest',
      fullName: 'Aswin M',
      email: 'aswin@example.com',
      phone: '+91 98765 43210',
      dateOfBirth: '2004-05-24',
      gender: 'Male',
      address: 'Chennai, Tamil Nadu, India',
      kycStatus: 'Verified',
    );
  }
}

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  SupabaseClient get _client => SupabaseService.client;

  /// Stream profile changes in Realtime
  Stream<UserProfile> streamProfile() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(UserProfile.defaultProfile(null));
    }

    return _client
        .from('profiles')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .map((data) {
          if (data.isNotEmpty) {
            return UserProfile.fromMap(data.first);
          }
          return UserProfile.defaultProfile(userId);
        });
  }

  /// Get current user profile
  Future<UserProfile> getProfile() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return UserProfile.defaultProfile(null);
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
      return UserProfile.defaultProfile(userId);
    } catch (e) {
      return UserProfile.defaultProfile(userId);
    }
  }

  /// Update profile in Supabase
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
      throw Exception('User not authenticated');
    }

    final updateData = <String, dynamic>{
      'id': userId,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'address': address,
      'date_of_birth': ?dateOfBirth,
      'gender': ?gender,
      'profile_image_url': ?profileImageUrl,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      await _client.from('profiles').upsert(updateData);

      // Log activity
      await ActivityService.instance.logActivity(
        activityType: 'PROFILE_UPDATED',
        title: 'Profile Updated',
        description: 'Updated personal identity information',
      );

      return await getProfile();
    } catch (e) {
      throw Exception('Failed to update profile: $e');
    }
  }
}
