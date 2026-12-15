import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/cloudinary_config.dart';

/// رفع صورة إلى Cloudinary وإرجاع رابطها الآمن.
class CloudinaryUploader {
  const CloudinaryUploader();

  Future<String> uploadImage({
    required File file,
    required String publicIdPrefix,
  }) async {
    if (!CloudinaryConfig.isConfigured) {
      throw StateError('إعدادات رفع الصور مش مكتملة');
    }
    final request = http.MultipartRequest('POST', CloudinaryConfig.uploadUri)
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = CloudinaryConfig.folder
      ..fields['public_id'] =
          '${publicIdPrefix}_${DateTime.now().millisecondsSinceEpoch}'
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    final body = jsonDecode(response.body);
    if (response.statusCode >= 300 || body is! Map) {
      throw StateError('فشل رفع الصورة (${response.statusCode})');
    }
    final url = body['secure_url'];
    if (url is! String || url.isEmpty) {
      final message = body['error'] is Map
          ? (body['error']['message']?.toString() ?? '')
          : '';
      throw StateError('فشل رفع الصورة${message.isEmpty ? '' : ': $message'}');
    }
    return url;
  }
}
