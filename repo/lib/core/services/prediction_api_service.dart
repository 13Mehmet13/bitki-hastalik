import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/prediction_result.dart';
import 'api_config.dart';
import 'auth_service.dart';

class PredictionApiService {
  static Future<PredictionResult> predict(String imagePath) async {
    final uri = Uri.parse("${ApiConfig.baseUrl}/predict");
    final req = http.MultipartRequest("POST", uri);
    final token = await AuthService.instance.accessToken();
    if (token != null) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.files.add(await http.MultipartFile.fromPath("file", imagePath));

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode != 200) {
      throw Exception("API hata ${resp.statusCode}: ${resp.body}");
    }

    return PredictionResult.fromJson(jsonDecode(resp.body));
  }

  static Future<bool> health() async {
    final uri = Uri.parse("${ApiConfig.baseUrl}/health");
    final token = await AuthService.instance.accessToken();
    final resp = await http.get(
      uri,
      headers: token == null ? null : {'Authorization': 'Bearer $token'},
    );
    return resp.statusCode == 200;
  }
}
