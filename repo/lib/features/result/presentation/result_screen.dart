import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/models/prediction.dart';
import '../../history/presentation/history_screen.dart';
import '../../../core/services/plant_insight_service.dart';

class ResultScreen extends StatelessWidget {
  final PredictionResult result;
  const ResultScreen({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final species = PlantInsightService.speciesFromLabel(result.best.label);
    final condition = PlantInsightService.conditionFromLabel(result.best.label);
    final care = PlantInsightService.careFor(result.best.label);
    final treatment = PlantInsightService.treatmentAdvice(result.best.label);
    final confidence = (result.best.confidence * 100).toStringAsFixed(1);
    final cs = Theme.of(context).colorScheme;
    final imageFile = File(result.imagePath);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analiz Raporu'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: imageFile.existsSync()
                ? Image.file(
                    imageFile,
                    fit: BoxFit.cover,
                    height: 250,
                    errorBuilder: (_, __, ___) => _missingImage(),
                  )
                : _missingImage(),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cs.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tespit Edilen Tür', style: Theme.of(context).textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  species,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Durum: $condition'),
                const SizedBox(height: 6),
                Text('Güven: %$confidence'),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Bakım Önerileri', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('Işık: ${care.sunlight}'),
                  Text('Sulama: ${care.watering}'),
                  Text('Hatırlatma: ${care.reminderEveryDays} günde bir'),
                  const SizedBox(height: 8),
                  Text(care.note),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hastalığın Geçmesi İçin Öneri',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(treatment),
                ],
              ),
            ),
          ),
          if (result.unsure) ...[
            const SizedBox(height: 10),
            Card(
              color: cs.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: cs.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Güven düşük. Daha net ve yakın bir fotoğrafla tekrar deneyin.',
                        style: TextStyle(color: cs.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.add_a_photo),
            label: const Text('Yeni Analiz'),
          ),
        ],
      ),
    );
  }
}

Widget _missingImage() => Container(
      height: 250,
      color: const Color(0xFFE5E7EB),
      child: const Center(
        child: Icon(Icons.image_not_supported_outlined, size: 34),
      ),
    );
