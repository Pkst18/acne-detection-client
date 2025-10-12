// lib/services/api_service.dart
import 'dart:convert';
import 'dart:typed_data';
import 'dart:io' show File; 
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

class ApiService {
  final String baseUrl;
  ApiService(this.baseUrl);

  // Mobile (Android/iOS)
  Future<Map<String, dynamic>> scanImageFile(File imageFile, {String userId = 'demo-user'}) async {
    final url = Uri.parse('$baseUrl/api/v1/scan');
    final req = http.MultipartRequest('POST', url)
      ..fields['user_id'] = userId
      ..files.add(await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
        filename: p.basename(imageFile.path),
      ));
    final resp = await http.Response.fromStream(await req.send());
    if (resp.statusCode != 200) {
      throw Exception('Scan failed: ${resp.body}');
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }

  // Web
  Future<Map<String, dynamic>> scanImageBytes(Uint8List bytes,
      {required String filename, String userId = 'demo-user'}) async {
    final url = Uri.parse('$baseUrl/api/v1/scan');
    final req = http.MultipartRequest('POST', url)
      ..fields['user_id'] = userId
      ..files.add(http.MultipartFile.fromBytes('image', bytes, filename: filename));
    final resp = await http.Response.fromStream(await req.send());
    if (resp.statusCode != 200) {
      throw Exception('Scan failed: ${resp.body}');
    }
    return jsonDecode(resp.body) as Map<String, dynamic>;
  }
}
