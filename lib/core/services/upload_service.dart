import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as path;

class UploadService {
  final SupabaseClient _supabase;
  
  UploadService(this._supabase);

  Future<String> uploadCV({
    required File file,
    required String userId,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final filePath = 'cvs/$fileName';

      final bytes = await file.readAsBytes();
      
      final String uploadedPath = await _supabase.storage
          .from('interview-assets')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final String publicUrl = _supabase.storage
          .from('interview-assets')
          .getPublicUrl(filePath);

      if (kDebugMode) {
        debugPrint('✅ CV uploaded successfully: $publicUrl');
      }

      return publicUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading CV: $e');
      }
      throw UploadException('Failed to upload CV: ${e.toString()}');
    }
  }

  Future<String> uploadProfileImage({
    required File file,
    required String userId,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final fileName = '${userId}_profile_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final filePath = 'profile_images/$fileName';

      final bytes = await file.readAsBytes();
      
      await _supabase.storage
          .from('interview-assets')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: true,
            ),
          );

      final String publicUrl = _supabase.storage
          .from('interview-assets')
          .getPublicUrl(filePath);

      if (kDebugMode) {
        debugPrint('✅ Profile image uploaded successfully: $publicUrl');
      }

      return publicUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading profile image: $e');
      }
      throw UploadException('Failed to upload profile image: ${e.toString()}');
    }
  }

  Future<String> uploadAudioRecording({
    required File file,
    required String userId,
    required String interviewId,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final fileName = '${userId}_${interviewId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final filePath = 'audio_recordings/$fileName';

      final bytes = await file.readAsBytes();
      
      await _supabase.storage
          .from('interview-assets')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final String publicUrl = _supabase.storage
          .from('interview-assets')
          .getPublicUrl(filePath);

      if (kDebugMode) {
        debugPrint('✅ Audio recording uploaded successfully: $publicUrl');
      }

      return publicUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading audio recording: $e');
      }
      throw UploadException('Failed to upload audio recording: ${e.toString()}');
    }
  }

  Future<String> uploadPortfolioAsset({
    required File file,
    required String userId,
    required String portfolioId,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final fileName = '${portfolioId}_${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final filePath = 'portfolio/$userId/$fileName';

      final bytes = await file.readAsBytes();
      
      await _supabase.storage
          .from('interview-assets')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final String publicUrl = _supabase.storage
          .from('interview-assets')
          .getPublicUrl(filePath);

      if (kDebugMode) {
        debugPrint('✅ Portfolio asset uploaded successfully: $publicUrl');
      }

      return publicUrl;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading portfolio asset: $e');
      }
      throw UploadException('Failed to upload portfolio asset: ${e.toString()}');
    }
  }

  Future<bool> deleteFile(String filePath) async {
    try {
      await _supabase.storage
          .from('interview-assets')
          .remove([filePath]);

      if (kDebugMode) {
        debugPrint('✅ File deleted successfully: $filePath');
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error deleting file: $e');
      }
      return false;
    }
  }

  Future<List<String>> uploadMultipleFiles({
    required List<File> files,
    required String userId,
    required String folder,
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    final List<String> uploadedUrls = [];

    try {
      for (int i = 0; i < files.length; i++) {
        final file = files[i];
        final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}_$i${path.extension(file.path)}';
        final filePath = '$folder/$fileName';

        final bytes = await file.readAsBytes();
        
        await _supabase.storage
            .from('interview-assets')
            .uploadBinary(
              filePath,
              bytes,
              fileOptions: FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );

        final String publicUrl = _supabase.storage
            .from('interview-assets')
            .getPublicUrl(filePath);

        uploadedUrls.add(publicUrl);

        if (onProgress != null && files.length > 1) {
          final progress = ((i + 1) / files.length * 100).toInt();
          onProgress(progress, 100);
        }
      }

      if (kDebugMode) {
        debugPrint('✅ ${uploadedUrls.length} files uploaded successfully');
      }

      return uploadedUrls;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error uploading multiple files: $e');
      }
      throw UploadException('Failed to upload files: ${e.toString()}');
    }
  }

  String? extractFilePathFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      
      final storageIndex = segments.indexOf('storage');
      if (storageIndex != -1 && storageIndex + 3 < segments.length) {
        return segments.sublist(storageIndex + 3).join('/');
      }
      
      return null;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('❌ Error extracting file path from URL: $e');
      }
      return null;
    }
  }
}

class UploadException implements Exception {
  final String message;
  UploadException(this.message);

  @override
  String toString() => message;
}
