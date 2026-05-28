class Prediction {
  final String label;
  final double confidence; // 0..1
  const Prediction({required this.label, required this.confidence});

  Map<String, dynamic> toJson() => {
        'label': label,
        'confidence': confidence,
      };

  factory Prediction.fromJson(Map<String, dynamic> json) => Prediction(
        label: json['label'] as String,
        confidence: (json['confidence'] as num).toDouble(),
      );
}

class PredictionResult {
  final String imagePath;
  final List<Prediction> top3;
  final bool unsure;
  final DateTime createdAt;

  const PredictionResult({
    required this.imagePath,
    required this.top3,
    required this.unsure,
    required this.createdAt,
  });

  Prediction get best =>
      top3.isNotEmpty ? top3.first : const Prediction(label: '-', confidence: 0);

  Map<String, dynamic> toJson() => {
        'imagePath': imagePath,
        'top3': top3.map((e) => e.toJson()).toList(),
        'unsure': unsure,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PredictionResult.fromJson(Map<String, dynamic> json) => PredictionResult(
        imagePath: json['imagePath'] as String,
        top3: (json['top3'] as List<dynamic>)
            .map((e) => Prediction.fromJson(e as Map<String, dynamic>))
            .toList(),
        unsure: json['unsure'] as bool,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
