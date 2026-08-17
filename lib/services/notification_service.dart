import 'dart:async';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';

class AppNotification {
  final String id;
  final String userId;
  final String title;
  final String message;
  final String type; // 'kyc', 'security', 'share', 'system'
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromMap(Map<String, dynamic> map) {
    return AppNotification(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      title: map['title']?.toString() ?? 'Notification',
      message: map['message']?.toString() ?? '',
      type: map['type']?.toString() ?? 'system',
      isRead: map['is_read'] == true,
      createdAt: map['created_at'] != null
          ? (DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now())
          : DateTime.now(),
    );
  }
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  SupabaseClient get _client => SupabaseService.client;

  /// Stream notifications in Realtime
  Stream<List<AppNotification>> streamNotifications() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(_defaultNotifications);
    }

    return _client
        .from('notifications')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) {
          if (data.isEmpty) return _defaultNotifications;
          return data.map((e) => AppNotification.fromMap(e)).toList();
        });
  }

  /// Create a notification in Supabase
  Future<void> createNotification({
    required String title,
    required String message,
    String type = 'system',
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    try {
      await _client.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        'is_read': false,
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {}
  }

  /// Mark all notifications as read
  Future<void> markAllAsRead() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return;

    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', userId);
    } catch (_) {}
  }

  static final List<AppNotification> _defaultNotifications = [
    AppNotification(
      id: '1',
      userId: 'default',
      title: 'Identity Verified',
      message: 'Your Aadhaar and PAN documents are verified.',
      type: 'kyc',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(minutes: 10)),
    ),
    AppNotification(
      id: '2',
      userId: 'default',
      title: 'Security Alert',
      message: 'Login detected from registered device.',
      type: 'security',
      isRead: false,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    AppNotification(
      id: '3',
      userId: 'default',
      title: 'Share Created',
      message: 'Temporary identity proof generated.',
      type: 'share',
      isRead: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];
}
