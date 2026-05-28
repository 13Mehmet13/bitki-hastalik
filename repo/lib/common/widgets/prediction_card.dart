import 'package:flutter/material.dart';
import '../../core/models/prediction.dart';
import '../../core/services/plant_insight_service.dart';

class PredictionCard extends StatelessWidget {
  final int rank;
  final Prediction prediction;
  const PredictionCard({super.key, required this.rank, required this.prediction});

  @override
  Widget build(BuildContext context) {
    final pct = (prediction.confidence * 100).toStringAsFixed(1);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              CircleAvatar(radius: 14, child: Text('$rank')),
              const SizedBox(width: 8),
              Expanded(
                child: Text(PlantInsightService.labelToTurkish(prediction.label),
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Text('%$pct', style: Theme.of(context).textTheme.titleMedium),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(value: prediction.confidence),
            ),
          ],
        ),
      ),
    );
  }
}
