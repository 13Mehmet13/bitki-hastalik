import 'dart:io';
import 'dart:math';
import '../../../core/models/prediction.dart';
import '../../../core/services/prediction_service.dart';

class MockPredictionService implements PredictionService {
  final double unsureThreshold;
  final _rng = Random();

  MockPredictionService({this.unsureThreshold = 0.6});

  @override
  Future<PredictionResult> predict(File imageFile) async {
    await Future.delayed(const Duration(milliseconds: 600)); // loading simülasyonu

    final labels = [
      'Domates - Bakteriyel Leke',
      'Domates - Mozaik Virüsü',
      'Patates - Mildiyö',
      'Patates - Erken Yaprak Yanıklığı',
      'Sağlıklı Yaprak'
    ]..shuffle(_rng);

    var s1 = _rng.nextDouble() * 0.6 + 0.3;  // 0.3..0.9
    var s2 = (1 - s1) * _rng.nextDouble();
    var s3 = 1 - s1 - s2;
    final scores = [s1, s2, s3]..sort((a,b)=>b.compareTo(a));

    final top3 = List.generate(3,
        (i) => Prediction(label: labels[i], confidence: scores[i]));

    return PredictionResult(
      imagePath: imageFile.path,
      top3: top3,
      unsure: scores.first < unsureThreshold,
      createdAt: DateTime.now(),
    );
  }
}
