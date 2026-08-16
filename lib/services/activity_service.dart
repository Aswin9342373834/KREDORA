import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';

class ActivityLog {
  final String id;
  final String userId;
  final String activityType; // 'LOGIN', 'PROFILE_UPDATED', 'DOCUMENT_ADDED', 'DOCUMENT_VERIFIED', 'IDENTITY_SHARED', 'SECURITY_UPDATED', 'LOGOUT'
  final String title;
  final String description;
  final DateTime createdAt;

  ActivityLog({
    required this.id,
    required this.userId,
    required this.activityType,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  String get subtitle => description;
  String get time => _formatTimestamp(createdAt);

  String get groupKey {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final itemDate = DateTime(createdAt.year, createdAt.month, createdAt.day);

    if (itemDate == today) {
      return 'Today';
    } else if (itemDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    } else {
      return 'Older';
    }
  }

  factory ActivityLog.fromMap(Map<String, dynamic> map) {
    return ActivityLog(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      activityType: map['activity_type']?.toString() ?? 'LOGIN',
      title: map['title']?.toString() ?? 'Activity',
      description: map['description']?.toString() ?? '',
      createdAt: map['created_at'] != null
          ? (DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  IconData get icon {
    switch (activityType.toUpperCase()) {
      case 'PROFILE_UPDATED':
      case 'PROFILE':
        return Icons.person_rounded;
      case 'DOCUMENT_ADDED':
      case 'DOCUMENT_VERIFIED':
      case 'DOCUMENT':
        return Icons.badge_rounded;
      case 'IDENTITY_SHARED':
      case 'SHARE':
        return Icons.share_rounded;
      case 'LOGIN':
        return Icons.login_rounded;
      case 'SECURITY_UPDATED':
      case 'SECURITY':
        return Icons.shield_rounded;
      case 'LOGOUT':
        return Icons.logout_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color get iconColor {
    switch (activityType.toUpperCase()) {
      case 'PROFILE_UPDATED':
      case 'PROFILE':
        return const Color(0xFF5B2DB8);
      case 'DOCUMENT_ADDED':
      case 'DOCUMENT_VERIFIED':
      case 'DOCUMENT':
        return const Color(0xFF0891B2);
      case 'IDENTITY_SHARED':
      case 'SHARE':
        return const Color(0xFF059669);
      case 'LOGIN':
        return const Color(0xFF7C3AED);
      case 'SECURITY_UPDATED':
      case 'SECURITY':
        return const Color(0xFFD97706);
      default:
        return const Color(0xFF5B2DB8);
    }
  }

  Color get iconBg {
    switch (activityType.toUpperCase()) {
      case 'PROFILE_UPDATED':
      case 'PROFILE':
        return const Color(0xFFF4F0FF);
      case 'DOCUMENT_ADDED':
      case 'DOCUMENT_VERIFIED':
      case 'DOCUMENT':
        return const Color(0xFFE0F2FE);
      case 'IDENTITY_SHARED':
      case 'SHARE':
        return const Color(0xFFD1FAE5);
      case 'LOGIN':
        return const Color(0xFFEDE9FE);
      case 'SECURITY_UPDATED':
      case 'SECURITY':
        return const Color(0xFFFEF3C7);
      default:
        return const Color(0xFFF4F0FF);
    }
  }

  static String _formatTimestamp(DateTime dt) {
    return '${dt.day}/${dt.month} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

class ActivityService {
  ActivityService._();
  static final ActivityService instance = ActivityService._();

  SupabaseClient get _client => SupabaseService.client;

  /// Stream activities in Realtime
  Stream<List<ActivityLog>> streamActivities({String? filter}) {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(_defaultActivities);
    }

    return _client
        .from('activity_logs')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) {
          if (data.isEmpty) {
            return _defaultActivities;
          }
          final logs = data.map((e) => ActivityLog.fromMap(e)).toList();
          if (filter != null && filter != 'All') {
            return logs.where((l) => l.activityType.toUpperCase().contains(filter.toUpperCase())).toList();
          }
          return logs;
        });
  }

  /// Log new activity to Supabase
  Future<void> logActivity({
    required String activityType,
    required String title,
    String? description,
    Map<String, dynamic>? metadata,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    try {
      await _client.from('activity_logs').insert({
        'user_id': userId,
        'activity_type': activityType.toUpperCase(),
        'title': title,
        'description': description ?? '',
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {}
  }

  static final List<ActivityLog> _defaultActivities = [
    ActivityLog(
      id: '1',
      userId: 'default',
      activityType: 'LOGIN',
      title: 'Login Successful',
      description: 'Biometric + OTP authenticated',
      createdAt: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
    ActivityLog(
      id: '2',
      userId: 'default',
      activityType: 'PROFILE_UPDATED',
      title: 'Profile Updated',
      description: 'Verified address and personal credentials',
      createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ),
    ActivityLog(
      id: '3',
      userId: 'default',
      activityType: 'DOCUMENT_ADDED',
      title: 'Document Added',
      description: 'Aadhaar Card (UIDAI cryptographic verification)',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
    ActivityLog(
      id: '4',
      userId: 'default',
      activityType: 'IDENTITY_SHARED',
      title: 'Identity Shared',
      description: 'Generated temporary disposable QR token',
      createdAt: DateTime.now().subtract(const Duration(days: 3)),
    ),
  ];
}
