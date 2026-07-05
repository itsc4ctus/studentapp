import 'dart:convert';
import 'dart:io';

import 'package:cloudinary/cloudinary.dart';
import 'package:http/http.dart' as http;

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
  static const String _cloudName = 'YOUR_CLOUD_NAME'; // <-- fill this in, shown next to API key on dashboard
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
      // Note: since your "school" preset already sets asset folder to
      // samples/schools and is Signed, this signed upload (api key + secret)
      // works without needing to pass the preset name explicitly.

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
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    try {
      final request = http.MultipartRequest('POST', uri)
        ..fields['upload_preset'] = _uploadPreset
        ..fields['folder'] = folder
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['secure_url'] as String?;
      } else {
        print('Unsigned upload failed: ${response.body}');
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

    final uri = Uri.https(
      'api.cloudinary.com',
      '/v1_1/$_cloudName/resources/image',
      {
        'type': 'upload',
        'prefix': folder,
        'max_results': '$maxResults',
      },
    );

    try {
      final response = await http.get(
        uri,
        headers: {'Authorization': 'Basic $credentials'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final resources = data['resources'] as List<dynamic>? ?? [];
        return resources.cast<Map<String, dynamic>>();
      } else {
        print('Fetch failed: ${response.body}');
        return [];
      }
    } catch (e) {
      print('Fetch error: $e');
      return [];
    }
  }
}