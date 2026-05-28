class TopPrediction {
  final int classId;
  final String className;
  final double confidence;

  TopPrediction({
    required this.classId,
    required this.className,
    required this.confidence,
  });

  factory TopPrediction.fromJson(Map<String, dynamic> json) {
    return TopPrediction(
      classId: json["class_id"] as int,
      className: json["class_name"] as String,
      confidence: (json["confidence"] as num).toDouble(),
    );
  }
}

class PredictionResult {
  final TopPrediction top1;
  final List<TopPrediction> top5;

  PredictionResult({required this.top1, required this.top5});

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      top1: TopPrediction.fromJson(json["top1"] as Map<String, dynamic>),
      top5: (json["top5"] as List)
          .map((e) => TopPrediction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
