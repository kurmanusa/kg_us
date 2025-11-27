import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Service for handling file uploads to Supabase Storage
class SupabaseStorageService {
  static final SupabaseStorageService instance = SupabaseStorageService._internal();
  SupabaseStorageService._internal();

  final SupabaseClient _client = Supabase.instance.client;

  /// Upload a single image file to Supabase Storage
  /// 
  /// [file] - The file to upload
  /// [bucket] - The storage bucket name (default: 'post-images')
  /// [folder] - Optional folder path within the bucket
  /// Returns the public URL of the uploaded image
  Future<String> uploadImage({
    required File file,
    String bucket = 'post-images',
    String? folder,
  }) async {
    try {
      final currentUser = _client.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User must be authenticated to upload images');
      }

      // Generate unique filename
      final fileName = _generateFileName(file.path);
      final filePath = folder != null ? '$folder/$fileName' : fileName;

      // Read file bytes
      final fileBytes = await file.readAsBytes();

      // Upload to Supabase Storage
      await _client.storage.from(bucket).uploadBinary(
        filePath,
        fileBytes,
        fileOptions: const FileOptions(
          contentType: 'image/jpeg',
          upsert: true,
        ),
      );

      // Get public URL
      final publicUrl = _client.storage.from(bucket).getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      // Provide more helpful error messages
      final errorString = e.toString();
      if (errorString.contains('Bucket not found') || errorString.contains('404')) {
        throw Exception(
          'Storage bucket "$bucket" not found. Please create it in your Supabase dashboard. '
          'See docs/storage_setup.md for setup instructions.',
        );
      } else if (errorString.contains('permission') || errorString.contains('403')) {
        throw Exception(
          'Permission denied. Please check your Supabase Storage policies. '
          'See docs/storage_setup.md for setup instructions.',
        );
      } else {
        throw Exception('Failed to upload image: $e');
      }
    }
  }

  /// Upload multiple images to Supabase Storage
  /// 
  /// Returns a list of public URLs in the same order as input files
  Future<List<String>> uploadImages({
    required List<File> files,
    String bucket = 'post-images',
    String? folder,
  }) async {
    final urls = <String>[];
    
    for (final file in files) {
      final url = await uploadImage(
        file: file,
        bucket: bucket,
        folder: folder,
      );
      urls.add(url);
    }
    
    return urls;
  }

  /// Upload avatar image to Supabase Storage
  Future<String> uploadAvatar(File file, String userId) async {
    return uploadImage(
      file: file,
      bucket: 'avatars',
      folder: userId,
    );
  }

  /// Delete an image from Supabase Storage
  Future<void> deleteImage({
    required String url,
    String bucket = 'post-images',
  }) async {
    try {
      // Extract file path from URL
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;
      
      // Find bucket index and get path after it
      final bucketIndex = pathSegments.indexWhere((s) => s == bucket);
      if (bucketIndex == -1 || bucketIndex == pathSegments.length - 1) {
        throw Exception('Invalid image URL format');
      }
      
      final filePath = pathSegments.sublist(bucketIndex + 1).join('/');
      
      await _client.storage.from(bucket).remove([filePath]);
    } catch (e) {
      // Log error but don't throw - deletion failure is not critical
      debugPrint('Failed to delete image: $e');
    }
  }

  /// Generate a unique filename based on timestamp and original filename
  String _generateFileName(String originalPath) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    // Extract extension from path
    final extensionIndex = originalPath.lastIndexOf('.');
    final extension = extensionIndex != -1 ? originalPath.substring(extensionIndex) : '.jpg';
    
    // Extract base name without extension
    final pathSeparatorIndex = originalPath.lastIndexOf(Platform.pathSeparator);
    final baseNameWithExt = pathSeparatorIndex != -1 
        ? originalPath.substring(pathSeparatorIndex + 1) 
        : originalPath;
    final baseName = extensionIndex != -1 
        ? baseNameWithExt.substring(0, extensionIndex - (pathSeparatorIndex == -1 ? 0 : pathSeparatorIndex + 1))
        : baseNameWithExt;
    
    // Remove any special characters from filename
    final sanitizedName = baseName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
    return '${timestamp}_$sanitizedName$extension';
  }
}

