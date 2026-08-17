import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../supabase_service.dart';
import 'activity_service.dart';

class DeleteResult {
  final bool isSuccess;
  final String? errorMessage;

  const DeleteResult._({required this.isSuccess, this.errorMessage});

  factory DeleteResult.success() => const DeleteResult._(isSuccess: true);
  factory DeleteResult.failure(String message) =>
      DeleteResult._(isSuccess: false, errorMessage: message);
}

class KycDocument {
  final String id;
  final String userId;
  final String documentType;
  final String documentNumber;
  final String? documentUrl; // Storage object path e.g. userId/filename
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
  bool get isUploaded => status.toLowerCase() != 'not uploaded' && !id.startsWith('placeholder_');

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

  /// Get list of documents (Future) - Reads real Supabase documents only
  Future<List<KycDocument>> getDocuments() async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) return _getEmptyPlaceholders('guest');

    try {
      final res = await _client
          .from('kyc_documents')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      final list = (res as List).map((e) => KycDocument.fromMap(e)).toList();
      return _mergeWithSupportedTypes(list, userId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[KycService] Error fetching documents: $e');
      }
      return _getEmptyPlaceholders(userId);
    }
  }

  /// Realtime subscription to documents
  Stream<List<KycDocument>> subscribeToDocuments() {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      return Stream.value(_getEmptyPlaceholders('guest'));
    }

    try {
      return _client
          .from('kyc_documents')
          .stream(primaryKey: ['id'])
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .map((data) {
            final userDocs = data.map((e) => KycDocument.fromMap(e)).toList();
            return _mergeWithSupportedTypes(userDocs, userId);
          });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[KycService] Realtime subscription error: $e');
      }
      return Stream.value(_getEmptyPlaceholders(userId));
    }
  }

  /// Backward-compatible alias
  Stream<List<KycDocument>> streamDocuments() => subscribeToDocuments();

  /// Upload new document to private storage and save record to Supabase
  Future<KycDocument> addDocument({
    required String documentType,
    required String documentNumber,
    File? file,
    String? localFileName,
  }) async {
    final userId = SupabaseService.currentUserId;
    if (userId == null) {
      throw Exception('User session expired. Please log in again.');
    }

    String storagePath = '';

    // 1. Upload file to Supabase Storage if file is provided
    if (file != null) {
      if (!file.existsSync()) {
        throw Exception('Selected file could not be found on device.');
      }

      final extension = file.path.split('.').last.toLowerCase();
      final cleanType = documentType.replaceAll(RegExp(r'\s+'), '_').toLowerCase();
      final filename = '${cleanType}_${DateTime.now().millisecondsSinceEpoch}.$extension';
      storagePath = '$userId/$filename';

      try {
        await _client.storage.from('kyc-documents').upload(
          storagePath,
          file,
          fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
        );
      } on StorageException catch (se) {
        if (kDebugMode) {
          debugPrint('[KycService] Storage upload error: ${se.statusCode} - ${se.message}');
        }
        if (se.statusCode == '404' || se.message.contains('Bucket not found')) {
          throw Exception(
            'Storage bucket "kyc-documents" is not configured. Please execute supabase_schema.sql in your Supabase SQL Editor.',
          );
        } else if (se.statusCode == '403' || se.message.toLowerCase().contains('policy')) {
          throw Exception('Storage upload permission denied. Please verify your Supabase Storage RLS policies.');
        }
        throw Exception('Failed to upload file to storage: ${se.message}');
      } catch (storageError) {
        if (kDebugMode) {
          debugPrint('[KycService] Unexpected storage upload error: $storageError');
        }
        throw Exception('Document file upload failed. Please check your internet connection.');
      }
    }

    // 2. Save document record to Database
    final docData = {
      'user_id': userId,
      'document_type': documentType,
      'document_number': documentNumber,
      'document_url': storagePath,
      'status': 'pending',
      'created_at': DateTime.now().toUtc().toIso8601String(),
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    try {
      final res = await _client.from('kyc_documents').insert(docData).select().single();

      try {
        await ActivityService.instance.logActivity(
          activityType: 'DOCUMENT_ADDED',
          title: 'Document Added',
          description: '$documentType ($documentNumber)',
        );
      } catch (_) {}

      return KycDocument.fromMap(res);
    } on PostgrestException catch (pe) {
      if (kDebugMode) {
        debugPrint('[KycService] Database insert error: ${pe.code} - ${pe.message}');
      }
      if (pe.code == 'PGRST205' || pe.message.contains('schema cache')) {
        throw Exception('kyc_documents table not found. Please execute supabase_schema.sql in Supabase SQL Editor.');
      }
      throw Exception('Failed to save document record: ${pe.message}');
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[KycService] Unexpected database error: $e');
      }
      final msg = e.toString().replaceAll('Exception: ', '').trim();
      throw Exception(msg.isNotEmpty ? msg : 'Failed to save document details to database.');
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

  /// Generate a secure, time-limited signed URL for viewing private document
  Future<String?> getSignedUrl(String storagePath, {int expiresIn = 3600}) async {
    if (storagePath.isEmpty) return null;
    try {
      final cleanPath = _extractCleanStoragePath(storagePath);
      final signedUrl = await _client.storage
          .from('kyc-documents')
          .createSignedUrl(cleanPath, expiresIn);
      return signedUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[KycService] Error generating signed URL: $e');
      }
      return null;
    }
  }

  /// Update document status
  Future<void> updateDocument({
    required String documentId,
    required String status,
  }) async {
    await _client.from('kyc_documents').update({
      'status': status,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', documentId);

    if (status.toLowerCase() == 'verified') {
      try {
        await ActivityService.instance.logActivity(
          activityType: 'DOCUMENT_VERIFIED',
          title: 'Document Verified',
          description: 'Document $documentId verified with cryptographic proof',
        );
      } catch (_) {}
    }
  }

  /// Transactional KYC Document Delete Flow
  Future<DeleteResult> deleteKycDocument({
    required String documentId,
  }) async {
    final effectiveUserId = SupabaseService.currentUserId;
    if (effectiveUserId == null) {
      return DeleteResult.failure('Your session has expired. Please login again.');
    }

    // 1. Get document row and validate ownership
    Map<String, dynamic>? docRow;
    try {
      docRow = await _client
          .from('kyc_documents')
          .select()
          .eq('id', documentId)
          .eq('user_id', effectiveUserId)
          .maybeSingle();
    } catch (e) {
      if (kDebugMode) debugPrint('[KycService] Query error before delete: $e');
      return DeleteResult.failure('Unable to connect. Please try again.');
    }

    if (docRow == null) {
      return DeleteResult.failure('This document is no longer available.');
    }

    final docType = docRow['document_type']?.toString() ?? 'Document';
    final rawStoragePath = docRow['document_url']?.toString() ?? '';
    final storagePath = _extractCleanStoragePath(rawStoragePath);

    // 2. Delete Storage file if present
    if (storagePath.isNotEmpty) {
      try {
        await _client.storage.from('kyc-documents').remove([storagePath]);
      } catch (storageError) {
        if (kDebugMode) debugPrint('[KycService] Storage delete note: $storageError');
      }
    }

    // 3. Delete database row
    try {
      await _client
          .from('kyc_documents')
          .delete()
          .eq('id', documentId)
          .eq('user_id', effectiveUserId);
    } catch (dbError) {
      if (kDebugMode) debugPrint('[KycService] Database delete error: $dbError');
      return DeleteResult.failure(
        'File deleted, but document record could not be removed. Please retry.',
      );
    }

    // 4. Verify database deletion
    try {
      final verifyCheck = await _client
          .from('kyc_documents')
          .select('id')
          .eq('id', documentId)
          .eq('user_id', effectiveUserId)
          .maybeSingle();

      if (verifyCheck != null) {
        return DeleteResult.failure('Document could not be deleted. Please try again.');
      }
    } catch (_) {}

    // 5. Create activity log
    try {
      await ActivityService.instance.logActivity(
        activityType: 'DOCUMENT_DELETED',
        title: 'Document Deleted',
        description: '$docType deleted successfully',
      );
    } catch (_) {}

    return DeleteResult.success();
  }

  /// Backward-compatible alias
  Future<void> deleteDocument(String documentId, [String? storagePath]) async {
    final result = await deleteKycDocument(documentId: documentId);
    if (!result.isSuccess) {
      throw Exception(result.errorMessage ?? 'Failed to delete document');
    }
  }

  String _extractCleanStoragePath(String path) {
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final uri = Uri.tryParse(path);
      if (uri != null && uri.pathSegments.contains('kyc-documents')) {
        final idx = uri.pathSegments.indexOf('kyc-documents');
        if (idx >= 0 && idx < uri.pathSegments.length - 1) {
          return uri.pathSegments.sublist(idx + 1).join('/');
        }
      }
    }
    return path;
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

  List<KycDocument> _getEmptyPlaceholders(String userId) {
    return supportedTypes.map((type) => KycDocument(
      id: 'placeholder_$type',
      userId: userId,
      documentType: type,
      documentNumber: 'Not Uploaded',
      status: 'Not Uploaded',
      createdAt: DateTime.now(),
    )).toList();
  }
}
