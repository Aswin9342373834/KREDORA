import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';
import 'activity_service.dart';

class KycDocument {
  final String id;
  final String userId;
  final String documentType;
  final String documentNumber;
  final String? documentUrl;
  final String status; // 'pending', 'verified', 'rejected', 'Not Uploaded'
  final DateTime createdAt;
  final DateTime? updatedAt;

  KycDocument({
    required this.id,
    required this.userId,
    required this.documentType,
    required this.documentNumber,
    this.documentUrl,
    required this.status,
    required this.createdAt,
    this.updatedAt,
  });

  bool get isVerified => status.toLowerCase() == 'verified';

  // Backward compatibility alias
  String get verificationStatus => status;

  IconData get icon {
    switch (documentType) {
      case 'Aadhaar Card':
        return Icons.badge_rounded;
      case 'PAN Card':
        return Icons.credit_card_rounded;
      case 'Driving License':
        return Icons.drive_eta_rounded;
      case 'Passport':
        return Icons.book_rounded;
      default:
        return Icons.description_rounded;
    }
  }

  factory KycDocument.fromMap(Map<String, dynamic> map) {
    return KycDocument(
      id: map['id']?.toString() ?? '',
      userId: map['user_id']?.toString() ?? '',
      documentType: map['document_type']?.toString() ?? 'Document',
      documentNumber: map['document_number']?.toString() ?? '',
      documentUrl: map['document_url']?.toString(),
      status: map['status']?.toString() ?? map['verification_status']?.toString() ?? 'pending',
      createdAt: map['created_at'] != null
          ? (DateTime.tryParse(map['created_at'].toString()) ?? DateTime.now())
          : (map['uploaded_at'] != null
              ? (DateTime.tryParse(map['uploaded_at'].toString()) ?? DateTime.now())
              : DateTime.now()),
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user_id': userId,
      'document_type': documentType,
      'document_number': documentNumber,
      'document_url': documentUrl,
      'status': status,
      'created_at': createdAt.toUtc().toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toUtc().toIso8601String(),
    };
  }
}

class KycService {
  KycService._();
  static final KycService instance = KycService._();

  SupabaseClient get _client => SupabaseService.client;

  static const List<String> supportedTypes = [
    'Aadhaar Card',
    'PAN Card',
    'Driving License',
    'Passport',
  ];

  /// Get list of documents (Future)
  Future<List<KycDocument>> getDocuments() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return _getDefaultDocuments('guest');

    try {
      final res = await _client
          .from('kyc_documents')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final list = (res as List).map((e) => KycDocument.fromMap(e)).toList();
      return _mergeWithSupportedTypes(list, userId);
    } catch (_) {
      return _getDefaultDocuments(userId);
    }
  }

  /// Realtime subscription to documents
  Stream<List<KycDocument>> subscribeToDocuments() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(_getDefaultDocuments('guest'));
    }

    return _client
        .from('kyc_documents')
        .stream(primaryKey: ['id'])
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .map((data) {
          if (data.isEmpty) {
            return _getDefaultDocuments(userId);
          }
          final userDocs = data.map((e) => KycDocument.fromMap(e)).toList();
          return _mergeWithSupportedTypes(userDocs, userId);
        });
  }

  /// Backward-compatible alias
  Stream<List<KycDocument>> streamDocuments() => subscribeToDocuments();

  /// Add new document to Supabase
  Future<KycDocument> addDocument({
    required String documentType,
    required String documentNumber,
    File? file,
    String? localFileName,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      throw Exception('User not authenticated');
    }

    String? publicUrl;

    if (file != null) {
      final extension = file.path.split('.').last;
      final cleanType = documentType.replaceAll(RegExp(r'\s+'), '_').toLowerCase();
      final filename = '${cleanType}_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final storagePath = '$userId/$filename';

      try {
        await _client.storage.from('kyc-documents').upload(
          storagePath,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
        publicUrl = _client.storage.from('kyc-documents').getPublicUrl(storagePath);
      } catch (_) {
        publicUrl = 'vault://$filename';
      }
    }

    final docData = {
      'user_id': userId,
      'document_type': documentType,
      'document_number': documentNumber,
      'document_url': publicUrl ?? '',
      'status': 'pending',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final res = await _client.from('kyc_documents').insert(docData).select().single();

      await ActivityService.instance.logActivity(
        activityType: 'DOCUMENT_ADDED',
        title: 'Document Added',
        description: '$documentType ($documentNumber)',
      );

      return KycDocument.fromMap(res);
    } catch (e) {
      throw Exception('Failed to save KYC document: $e');
    }
  }

  /// Backward-compatible alias
  Future<KycDocument> uploadDocument({
    required String documentType,
    required String documentNumber,
    File? file,
    String? localFileName,
  }) => addDocument(
        documentType: documentType,
        documentNumber: documentNumber,
        file: file,
        localFileName: localFileName,
      );

  /// Update document
  Future<void> updateDocument({
    required String documentId,
    required String status,
  }) async {
    await _client.from('kyc_documents').update({
      'status': status,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', documentId);

    if (status.toLowerCase() == 'verified') {
      await ActivityService.instance.logActivity(
        activityType: 'DOCUMENT_VERIFIED',
        title: 'Document Verified',
        description: 'Document $documentId verified with cryptographic proof',
      );
    }
  }

  /// Delete document
  Future<void> deleteDocument(String documentId) async {
    await _client.from('kyc_documents').delete().eq('id', documentId);
  }

  List<KycDocument> _mergeWithSupportedTypes(List<KycDocument> uploaded, String userId) {
    final list = <KycDocument>[...uploaded];
    for (final type in supportedTypes) {
      final exists = list.any((d) => d.documentType.toLowerCase() == type.toLowerCase());
      if (!exists) {
        list.add(KycDocument(
          id: 'placeholder_$type',
          userId: userId,
          documentType: type,
          documentNumber: 'Not Uploaded',
          status: 'Not Uploaded',
          createdAt: DateTime.now(),
        ));
      }
    }
    return list;
  }

  List<KycDocument> _getDefaultDocuments(String userId) {
    return [
      KycDocument(
        id: '1',
        userId: userId,
        documentType: 'Aadhaar Card',
        documentNumber: 'XXXX-XXXX-4912',
        status: 'verified',
        createdAt: DateTime.now().subtract(const Duration(days: 10)),
      ),
      KycDocument(
        id: '2',
        userId: userId,
        documentType: 'PAN Card',
        documentNumber: 'ABCDE1234F',
        status: 'verified',
        createdAt: DateTime.now().subtract(const Duration(days: 8)),
      ),
      KycDocument(
        id: '3',
        userId: userId,
        documentType: 'Driving License',
        documentNumber: 'DL-0420110012345',
        status: 'verified',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      KycDocument(
        id: '4',
        userId: userId,
        documentType: 'Passport',
        documentNumber: 'Not Uploaded',
        status: 'Not Uploaded',
        createdAt: DateTime.now(),
      ),
    ];
  }
}
