import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers.dart';
import '../../../core/image_processing/image_settings.dart';
import '../../../core/services/alarm_service.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _toneKey = 'standard';

  @override
  void initState() {
    super.initState();
    _loadTone();
  }

  Future<void> _loadTone() async {
    final tone = await AlarmService.instance.getSelectedToneKey();
    if (!mounted) return;
    setState(() => _toneKey = tone);
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(themeControllerProvider);
    final img = ref.watch(imageSettingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        children: [
          const ListTile(title: Text('Görünüm')),
          RadioListTile<ThemeMode>(
            title: const Text('Sistem Varsayılanı'),
            value: ThemeMode.system,
            groupValue: mode,
            onChanged: (v) =>
                ref.read(themeControllerProvider.notifier).set(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Açık Tema'),
            value: ThemeMode.light,
            groupValue: mode,
            onChanged: (v) =>
                ref.read(themeControllerProvider.notifier).set(v!),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Koyu Tema'),
            value: ThemeMode.dark,
            groupValue: mode,
            onChanged: (v) =>
                ref.read(themeControllerProvider.notifier).set(v!),
          ),
          const Divider(),
          const ListTile(title: Text('Görsel İşleme')),
          SwitchListTile(
            title: const Text('Görsel işleme açık'),
            value: img.enabled,
            onChanged: (v) => ref
                .read(imageSettingsProvider.notifier)
                .update(img.copyWith(enabled: v)),
          ),
          SwitchListTile(
            title: const Text('Otomatik iyileştirme'),
            value: img.autoEnhance,
            onChanged: (v) => ref
                .read(imageSettingsProvider.notifier)
                .update(img.copyWith(autoEnhance: v)),
          ),
          SwitchListTile(
            title: const Text('Kare kırpma'),
            value: img.cropSquare,
            onChanged: (v) => ref
                .read(imageSettingsProvider.notifier)
                .update(img.copyWith(cropSquare: v)),
          ),
          ListTile(
            title: const Text('Görüntü çözünürlüğü'),
            subtitle: Text('${img.displayMaxPx}px'),
            trailing: DropdownButton<int>(
              value: img.displayMaxPx,
              items: const [720, 1080, 1440]
                  .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                  .toList(),
              onChanged: (v) => ref
                  .read(imageSettingsProvider.notifier)
                  .update(img.copyWith(displayMaxPx: v!)),
            ),
          ),
          ListTile(
            title: const Text('Model girişi boyutu'),
            subtitle: Text('${img.modelSize}x${img.modelSize}'),
            trailing: DropdownButton<int>(
              value: img.modelSize,
              items: const [224, 256, 299]
                  .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                  .toList(),
              onChanged: (v) => ref
                  .read(imageSettingsProvider.notifier)
                  .update(img.copyWith(modelSize: v!)),
            ),
          ),
          ListTile(
            title: const Text('JPEG kalitesi'),
            subtitle: Text('${img.jpegQuality}'),
            trailing: DropdownButton<int>(
              value: img.jpegQuality,
              items: const [70, 80, 85, 90, 95]
                  .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                  .toList(),
              onChanged: (v) => ref
                  .read(imageSettingsProvider.notifier)
                  .update(img.copyWith(jpegQuality: v!)),
            ),
          ),
          const Divider(),
          const ListTile(title: Text('Alarm')),
          ListTile(
            title: const Text('Alarm sesi'),
            subtitle: const Text('Çalacak alarm tonunu seçin'),
            trailing: DropdownButton<String>(
              value: _toneKey,
              items: const [
                DropdownMenuItem(value: 'standard', child: Text('Standart')),
                DropdownMenuItem(value: 'soft', child: Text('Yumuşak')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await AlarmService.instance.setSelectedToneKey(v);
                if (!mounted) return;
                setState(() => _toneKey = v);
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Alarm sesi güncellendi.')),
                );
              },
            ),
          ),
          ListTile(
            leading: const Icon(Icons.play_circle_outline),
            title: const Text('Alarm sesini dinle'),
            subtitle: const Text('Seçili sesi 2 sn içinde çalar'),
            onTap: () async {
              await AlarmService.instance.scheduleDemoAlarmInSeconds(2);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Önizleme alarmı kuruldu.')),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.fullscreen),
            title: const Text('Tam ekran alarm izni'),
            subtitle: const Text('Android 14+ için açılması önerilir'),
            onTap: () async {
              await AlarmService.instance.openFullScreenIntentSettings();
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Geçmişi Temizle'),
            leading: const Icon(Icons.delete_outline),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Onay'),
                  content: const Text('Tüm geçmiş kayıtları silinsin mi?'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Vazgeç')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Sil')),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(historyControllerProvider.notifier).clear();
                // ignore: use_build_context_synchronously
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Geçmiş temizlendi.')),
                );
              }
            },
          ),
          const Divider(),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'Bitki Hastalık Tespiti',
            applicationVersion: '1.0.0',
            child: Text('Hakkında'),
          ),
        ],
      ),
    );
  }
}
