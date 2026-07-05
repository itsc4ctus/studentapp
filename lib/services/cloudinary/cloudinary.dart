import 'dart:convert';
import 'dart:io';

import 'package:cloudinary/cloudinary.dart';
import 'package:dio/dio.dart';

/// Cloudinary service for uploading, deleting, and listing college images.
///
/// SECURITY NOTE:
/// - Uploading can safely be done from the app using an *unsigned* upload
///   preset (no secret required).
/// - Deleting and listing (Admin API) require your API SECRET. Do NOT ship
///   the secret inside a public Flutter app — anyone can extract it from the
///   compiled APK/IPA. In production, move deleteImage() and fetchAllImages()
///   behind your own backend/cloud function, and have the app call that
///   backend instead of Cloudinary directly.
///
/// This file is written so it works standalone for development/testing,
/// but treat _apiSecret as a placeholder you must NOT commit or release.
class CloudinaryService {
  CloudinaryService._internal();
  static final CloudinaryService instance = CloudinaryService._internal();

  // ---- Required config ----
  static const String _cloudName = 'dfl9i0jet'; // <-- fill this in, shown next to API key on dashboard
  static const String _apiKey = '341642956291845';
  static const String _apiSecret = '6-VMFqiafZE2xW66zm9qKP8vq8Y'; // needed for signed upload, delete, and fetch

  // Your "school" preset is SIGNED (not unsigned), asset folder samples/schools.
  // Because it's signed, uploadImageUnsigned() below won't work with it as-is —
  // use uploadImage() (signed) instead, or switch the preset to "Unsigned" mode
  // in the dashboard if you want to upload safely straight from the app later.
  static const String _uploadPreset = 'school';
  static const String _defaultFolder = 'samples/schools';

  final Cloudinary _cloudinary = Cloudinary.signedConfig(
    apiKey: _apiKey,
    apiSecret: _apiSecret,
    cloudName: _cloudName,
  );

  // ---------------------------------------------------------------------
  // UPLOAD (signed — uses api key + secret, fine for admin/dev tools only)
  // ---------------------------------------------------------------------
  Future<String?> uploadImage(
    String filePath, {
    String folder = _defaultFolder,
  }) async {
    try {
      final response = await _cloudinary.upload(
        file: filePath,
        resourceType: CloudinaryResourceType.image,
        folder: folder,
        fileName: DateTime.now().millisecondsSinceEpoch.toString(),
      );

      if (response.isSuccessful) {
        return response.secureUrl;
      } else {
        print('Cloudinary upload failed: ${response.error}');
        return null;
      }
    } catch (e) {
      print('Cloudinary upload error: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------
  // UPLOAD (unsigned — SAFE to call directly from a Flutter app)
  // Requires an unsigned upload preset created in the Cloudinary dashboard:
  // Settings -> Upload -> Upload presets -> Add upload preset -> Signing mode: Unsigned
  // ---------------------------------------------------------------------
  Future<String?> uploadImageUnsigned(
    File imageFile, {
    String folder = _defaultFolder,
  }) async {
    final dio = Dio();
    
    try {
      final formData = FormData.fromMap({
        'upload_preset': _uploadPreset,
        'folder': folder,
        'file': await MultipartFile.fromFile(imageFile.path),
      });

      final response = await dio.post(
        'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
        data: formData,
        options: Options(
          validateStatus: (status) => true, // Don't throw exception on non-200
        ),
      );

      if (response.statusCode == 200) {
        return response.data['secure_url'] as String?;
      } else {
        print('Unsigned upload failed: ${response.data}');
        return null;
      }
    } catch (e) {
      print('Unsigned upload error: $e');
      return null;
    }
  }

  // ---------------------------------------------------------------------
  // DELETE (requires api secret — call from backend in production)
  // publicId is the Cloudinary public_id returned/derivable from upload,
  // e.g. "college_images/1720123456789"
  // ---------------------------------------------------------------------
  Future<bool> deleteImage(String publicId) async {
    try {
      final response = await _cloudinary.destroy(
        publicId,
        resourceType: CloudinaryResourceType.image,
      );
      return response.isSuccessful;
    } catch (e) {
      print('Cloudinary delete error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------
  // FETCH ALL IMAGES (Admin API — requires api secret, backend only in prod)
  // Returns a list of resource maps (each has public_id, secure_url, etc.)
  // ---------------------------------------------------------------------
  Future<List<Map<String, dynamic>>> fetchAllImages({
    String folder = _defaultFolder,
    int maxResults = 100,
  }) async {
    final credentials = base64Encode(utf8.encode('$_apiKey:$_apiSecret'));
    final dio = Dio();

    try {
      final response = await dio.get(
        'https://api.cloudinary.com/v1_1/$_cloudName/resources/image',
        queryParameters: {
          'type': 'upload',
          'prefix': folder,
          'max_results': maxResults,
        },
        options: Options(
          headers: {'Authorization': 'Basic $credentials'},
          validateStatus: (status) => true,
        ),
      );

      if (response.statusCode == 200) {
        final resources = response.data['resources'] as List<dynamic>? ?? [];
        return resources.cast<Map<String, dynamic>>();
      } else {
        print('Fetch failed: ${response.data}');
        return [];
      }
    } catch (e) {
      print('Fetch error: $e');
      return [];
    }
  }
}