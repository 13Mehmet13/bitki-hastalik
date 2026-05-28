import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/prediction.dart';
import 'prediction_service.dart';
import 'api_config.dart';
import 'auth_service.dart';

class BackendPredictionService implements PredictionService {
  final double unsureThreshold;

  BackendPredictionService({required this.unsureThreshold});

  @override
  Future<PredictionResult> predict(File imageFile) async {
    final uri = Uri.parse("${ApiConfig.baseUrl}/predict");

    final req = http.MultipartRequest("POST", uri);
    final token = await AuthService.instance.accessToken();
    if (token != null) {
      req.headers['Authorization'] = 'Bearer $token';
    }
    req.files.add(await http.MultipartFile.fromPath("file", imageFile.path));

    final streamed = await req.send();
    final resp = await http.Response.fromStream(streamed);

    if (resp.statusCode != 200) {
      throw Exception("API hata ${resp.statusCode}: ${resp.body}");
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;

    // Backend: top1 + top5
    final top1 = data["top1"] as Map<String, dynamic>;
    final top1Conf = (top1["confidence"] as num).toDouble();

    final top5 = (data["top5"] as List)
        .cast<Map<String, dynamic>>()
        .map((e) => Prediction(
              label: e["class_name"] as String,
              confidence: (e["confidence"] as num).toDouble(),
            ))
        .toList();

    // Senin model: top3 istiyor
    final top3 = top5.take(3).toList();

    return PredictionResult(
      imagePath: imageFile.path,
      top3: top3,
      unsure: top1Conf < unsureThreshold,
      createdAt: DateTime.now(),
    );
  }
}
