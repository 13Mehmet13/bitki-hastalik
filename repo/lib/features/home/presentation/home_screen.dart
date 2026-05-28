import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/providers.dart';
import '../../../core/image_processing/image_settings.dart';
import '../../../core/image_processing/image_processor.dart';
import '../../../core/services/plant_insight_service.dart';
import '../../../core/models/plant_alarm.dart';
import '../../../core/services/plant_alarm_storage.dart';
import '../../result/presentation/result_screen.dart';
import '../../history/presentation/history_screen.dart';
import '../../care/presentation/care_planner_screen.dart';
import '../../care/presentation/alarm_management_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _busy = false;
  List<PlantAlarm> _alarms = [];

  @override
  void initState() {
    super.initState();
    _loadAlarms();
  }

  Future<void> _loadAlarms() async {
    final data = await PlantAlarmStorage.load();
    if (!mounted) return;
    setState(() => _alarms = data);
  }

  Future<void> _handlePick(ImageSource source) async {
    try {
      setState(() => _busy = true);
      final xfile = await _picker.pickImage(source: source, imageQuality: 90);
      if (xfile == null) return;

      final service = ref.read(predictionServiceProvider);
      final imgSettings = ref.read(imageSettingsProvider);
      final docs = await getApplicationDocumentsDirectory();
      File input = File(xfile.path);
      final stableDir = Directory('${docs.path}/captured');
      if (!stableDir.existsSync()) {
        stableDir.createSync(recursive: true);
      }
      final stablePath =
          '${stableDir.path}/img_${DateTime.now().millisecondsSinceEpoch}.jpg';
      input = await input.copy(stablePath);
      try {
        if (imgSettings.enabled) {
          final processed =
              await processImageFile(input, imgSettings, docs.path);
          input = File(processed.displayPath);
        }
      } catch (_) {}
      final result = await service.predict(input);
      await ref.read(historyControllerProvider.notifier).add(result);

      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Görsel alınamadı: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final historyState = ref.watch(historyControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('PlantCare Pro'),
        actions: [
          IconButton(
            tooltip: 'Geçmiş',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HistoryScreen()),
            ),
            icon: const Icon(Icons.history),
          ),
          IconButton(
            tooltip: 'Ayarlar',
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListView(
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [cs.primaryContainer, cs.tertiaryContainer],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Anlık Teşhis Paneli',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Fotoğraf çek, türü ve hastalığı algıla, bakım planını otomatik oluştur.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: cs.surface.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text('Canlı model bağlantısı aktif'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _handlePick(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt),
                        label: const Text('Kamera'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _busy
                            ? null
                            : () => _handlePick(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library),
                        label: const Text('Galeri'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 1,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 2.8,
                  children: [
                    _QuickPanel(
                      icon: Icons.calendar_month_outlined,
                      title: 'Sulama Planı',
                      subtitle: 'Takvim ve rutin',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CarePlannerScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  child: ListTile(
                    leading: Icon(Icons.alarm, color: cs.primary),
                    title: const Text('Alarımlarım'),
                    subtitle: _alarms.isEmpty
                        ? const Text('Henüz alarm yok')
                        : Text(
                            _alarms
                                .where((a) => a.enabled)
                                .map((a) => a.plantName)
                                .take(3)
                                .join(' • '),
                          ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AlarmManagementScreen(),
                        ),
                      );
                      await _loadAlarms();
                    },
                  ),
                ),
                const SizedBox(height: 10),
                historyState.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, __) => const SizedBox.shrink(),
                  data: (items) {
                    if (items.isEmpty) {
                      return Card(
                        child: ListTile(
                          leading: Icon(Icons.history, color: cs.primary),
                          title: const Text('Henüz analiz kaydı yok'),
                          subtitle: const Text(
                              'İlk fotoğrafı göndererek rapor üret.'),
                        ),
                      );
                    }
                    final last = items.first;
                    return Card(
                      child: ListTile(
                        leading:
                            Icon(Icons.insights_outlined, color: cs.primary),
                        title: Text(
                            'Son Tahmin: ${PlantInsightService.labelToTurkish(last.best.label)}'),
                        subtitle: Text(
                          'Güven: %${(last.best.confidence * 100).toStringAsFixed(1)}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ResultScreen(result: last)),
                        ),
                      ),
                    );
                  },
                ),
                if (_busy)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon),
              const SizedBox(height: 10),
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
