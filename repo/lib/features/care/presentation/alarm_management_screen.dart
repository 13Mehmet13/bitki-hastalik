import 'package:flutter/material.dart';

import '../../../core/models/plant_alarm.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/services/plant_alarm_storage.dart';

class AlarmManagementScreen extends StatefulWidget {
  const AlarmManagementScreen({super.key});

  @override
  State<AlarmManagementScreen> createState() => _AlarmManagementScreenState();
}

class _AlarmManagementScreenState extends State<AlarmManagementScreen> {
  static const Map<int, String> _dayMap = {
    1: 'Pzt',
    2: 'Sal',
    3: 'Çar',
    4: 'Per',
    5: 'Cum',
    6: 'Cmt',
    7: 'Paz',
  };

  bool _loading = true;
  List<PlantAlarm> _alarms = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final alarms = await PlantAlarmStorage.load();
    if (!mounted) return;
    setState(() {
      _alarms = alarms;
      _loading = false;
    });
  }

  Future<void> _persist() async {
    await PlantAlarmStorage.save(_alarms);
    await AlarmService.instance.syncPlantAlarms(_alarms);
  }

  String _fmtTime(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  String _fmtDays(List<int> d) {
    final s = [...d]..sort();
    return s.map((e) => _dayMap[e] ?? '').join(', ');
  }

  Future<void> _toggle(PlantAlarm alarm, bool value) async {
    setState(() {
      _alarms = _alarms
          .map((e) => e.id == alarm.id ? e.copyWith(enabled: value) : e)
          .toList();
    });
    await _persist();
  }

  Future<void> _delete(PlantAlarm alarm) async {
    await AlarmService.instance.cancelAlarm(alarm.id);
    setState(() {
      _alarms = _alarms.where((e) => e.id != alarm.id).toList();
    });
    await _persist();
  }

  Future<void> _edit(PlantAlarm alarm) async {
    final nameCtrl = TextEditingController(text: alarm.plantName);
    final msgCtrl = TextEditingController(text: alarm.alarmMessage);
    var time = TimeOfDay(hour: alarm.hour, minute: alarm.minute);
    final days = alarm.weekdays.toSet();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setInner) => AlertDialog(
          title: const Text('Alarm Düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Bitki adı'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: msgCtrl,
                  decoration: const InputDecoration(labelText: 'Alarm mesajı'),
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Saat'),
                  subtitle: Text(_fmtTime(time.hour, time.minute)),
                  trailing: const Icon(Icons.schedule),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: ctx,
                      initialTime: time,
                    );
                    if (picked != null) {
                      setInner(() => time = picked);
                    }
                  },
                ),
                Wrap(
                  spacing: 6,
                  children: _dayMap.entries
                      .map(
                        (e) => FilterChip(
                          label: Text(e.value),
                          selected: days.contains(e.key),
                          onSelected: (v) {
                            setInner(() {
                              if (v) {
                                days.add(e.key);
                              } else {
                                days.remove(e.key);
                              }
                            });
                          },
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );

    if (ok != true) return;
    final updated = alarm.copyWith(
      plantName:
          nameCtrl.text.trim().isEmpty ? alarm.plantName : nameCtrl.text.trim(),
      alarmMessage: msgCtrl.text.trim().isEmpty
          ? alarm.alarmMessage
          : msgCtrl.text.trim(),
      hour: time.hour,
      minute: time.minute,
      weekdays: days.toList(),
    );

    setState(() {
      _alarms = _alarms.map((e) => e.id == alarm.id ? updated : e).toList();
    });
    await _persist();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Alarımlar')),
      body: _alarms.isEmpty
          ? const Center(child: Text('Henüz alarm yok'))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final a = _alarms[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.alarm),
                    title: Text(a.plantName),
                    subtitle: Text(
                      '${_fmtTime(a.hour, a.minute)} • ${_fmtDays(a.weekdays)}\n${a.alarmMessage}',
                    ),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: a.enabled,
                          onChanged: (v) => _toggle(a, v),
                        ),
                        IconButton(
                          tooltip: 'Düzenle',
                          onPressed: () => _edit(a),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Sil',
                          onPressed: () => _delete(a),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemCount: _alarms.length,
            ),
    );
  }
}
