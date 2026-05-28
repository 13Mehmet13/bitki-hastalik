import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/services/plant_insight_service.dart';
import '../../result/presentation/result_screen.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Geçmiş'),
        actions: [
          IconButton(
            tooltip: 'Temizle',
            onPressed: () async {
              await ref.read(historyControllerProvider.notifier).clear();
            },
            icon: const Icon(Icons.delete_outline),
          )
        ],
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Hata: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Henüz bir kayıt yok.'));
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = items[i];
              final imageFile = File(r.imagePath);
              return ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageFile.existsSync()
                      ? Image.file(
                          imageFile,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _missingThumb(),
                        )
                      : _missingThumb(),
                ),
                title: Text(PlantInsightService.labelToTurkish(r.best.label)),
                subtitle: Text(
                  '%${(r.best.confidence * 100).toStringAsFixed(1)} • '
                  '${r.createdAt.toLocal()}'.split('.').first),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ResultScreen(result: r)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Widget _missingThumb() => Container(
      width: 56,
      height: 56,
      color: const Color(0xFFE5E7EB),
      child: const Icon(Icons.image_not_supported_outlined, size: 18),
    );
