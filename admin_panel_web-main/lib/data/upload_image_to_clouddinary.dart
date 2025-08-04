import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

Future<String?> uploadToCloudinary(Uint8List fileBytes, String fileName) async {
  const cloudName = 'YOUR_CLOUD_NAME'; // ← thay bằng cloud của bạn
  const uploadPreset = 'YOUR_UPLOAD_PRESET'; // ← thay bằng preset unsigned

  final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  final request = http.MultipartRequest('POST', url)
    ..fields['upload_preset'] = uploadPreset
    ..files.add(http.MultipartFile.fromBytes('file', fileBytes, filename: fileName));

  final response = await request.send();

  if (response.statusCode == 200) {
    final res = await http.Response.fromStream(response);
    final data = jsonDecode(res.body);
    return data['secure_url'];
  } else {
    print('❌ Upload thất bại: ${response.statusCode}');
    return null;
  }
}
