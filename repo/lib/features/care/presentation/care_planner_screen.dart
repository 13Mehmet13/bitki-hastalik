import 'package:flutter/material.dart';
import '../../../core/models/plant_alarm.dart';
import '../../../core/services/alarm_service.dart';
import '../../../core/services/plant_alarm_storage.dart';

class CarePlannerScreen extends StatefulWidget {
  const CarePlannerScreen({super.key});

  @override
  State<CarePlannerScreen> createState() => _CarePlannerScreenState();
}

class _CarePlannerScreenState extends State<CarePlannerScreen> {
  static const Map<int, String> _dayMap = {
    1: 'Pzt',
    2: 'Sal',
    3: 'Çar',
    4: 'Per',
    5: 'Cum',
    6: 'Cmt',
    7: 'Paz',
  };

  final TextEditingController _plantNameCtrl = TextEditingController();
  final TextEditingController _alarmMessageCtrl = TextEditingController(
    text: 'Bitkiyi sulama zamanı.',
  );
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  final Set<int> _days = {1, 3, 5};
  bool _enabled = true;
  List<PlantAlarm> _alarms = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _plantNameCtrl.dispose();
    _alarmMessageCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final data = await PlantAlarmStorage.load();
    setState(() {
      _alarms = data;
      _loading = false;
    });
  }

  Future<void> _persistAndSchedule() async {
    await PlantAlarmStorage.save(_alarms);
    await AlarmService.instance.syncPlantAlarms(_alarms);
  }

  String _fmtTime(int h, int m) =>
      '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';

  String _fmtDaySet(List<int> d) {
    final s = [...d]..sort();
    return s.map((e) => _dayMap[e] ?? '').join(', ');
  }

  Future<void> _addAlarm() async {
    final name = _plantNameCtrl.text.trim();
    final message = _alarmMessageCtrl.text.trim();
    if (name.isEmpty || _days.isEmpty) return;
    final id = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final alarm = PlantAlarm(
      id: id,
      plantName: name,
      alarmMessage: message.isEmpty ? '$name için sulama zamanı.' : message,
      hour: _time.hour,
      minute: _time.minute,
      weekdays: _days.toList(),
      enabled: _enabled,
    );
    setState(() => _alarms = [..._alarms, alarm]);
    _plantNameCtrl.clear();
    _alarmMessageCtrl.text = 'Bitkiyi sulama zamanı.';
    await _persistAndSchedule();
    if (!mounted) return;
    final now = DateTime.now();
    final todaySelected = _days.contains(now.weekday);
    final selectedMinutes = (_time.hour * 60) + _time.minute;
    final nowMinutes = (now.hour * 60) + now.minute;
    final willRunToday = todaySelected && selectedMinutes > nowMinutes;
    final info = willRunToday
        ? 'Alarm oluşturuldu. Bugün saat ${_fmtTime(_time.hour, _time.minute)} için aktif.'
        : 'Alarm oluşturuldu. Bir sonraki seçili günde çalışacak.';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(info)),
    );
  }

  Future<void> _toggleAlarm(PlantAlarm alarm, bool v) async {
    setState(() {
      _alarms = _alarms
          .map((e) => e.id == alarm.id ? e.copyWith(enabled: v) : e)
          .toList();
    });
    await _persistAndSchedule();
  }

  Future<void> _deleteAlarm(int id) async {
    await AlarmService.instance.cancelAlarm(id);
    setState(() => _alarms = _alarms.where((e) => e.id != id).toList());
    await _persistAndSchedule();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Hatırlatma Menüsü')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Yeni Bitki Alarmı',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _plantNameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Bitki adı',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _alarmMessageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alarm mesajı',
                      hintText: 'Örn: Elma için sula zamanı',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.schedule),
                    title: const Text('Alarm Saati'),
                    subtitle: Text(_fmtTime(_time.hour, _time.minute)),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _time,
                      );
                      if (picked == null) return;
                      setState(() => _time = picked);
                    },
                  ),
                  const SizedBox(height: 6),
                  const Text('Alarm Günleri'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _dayMap.entries.map((entry) {
                      final selected = _days.contains(entry.key);
                      return FilterChip(
                        label: Text(entry.value),
                        selected: selected,
                        onSelected: (v) {
                          setState(() {
                            if (v) {
                              _days.add(entry.key);
                            } else {
                              _days.remove(entry.key);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: _enabled,
                    onChanged: (v) => setState(() => _enabled = v),
                    title: const Text('Alarm aktif başlasın'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _addAlarm,
                    icon: const Icon(Icons.add_alarm),
                    label: const Text('Alarm Oluştur'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await AlarmService.instance.scheduleDemoAlarmInSeconds(1);
                      if (!mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(
                            content: Text('Anlık alarm tetiklendi.')),
                      );
                    },
                    icon: const Icon(Icons.notifications_active_outlined),
                    label: const Text('Anlık Alarm Çal'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await AlarmService.instance
                          .scheduleDemoAlarmInSeconds(10);
                      final count =
                          (await AlarmService.instance.getActiveAlarms())
                              .length;
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Anlık bildirim gönderildi. 10 sn sonra alarm testi gelecek. Planlı alarm sayısı: $count',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.bolt),
                    label: const Text('Bildirim ve Alarm Testi'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      await AlarmService.instance
                          .scheduleDemoAlarmInSeconds(60);
                      final count =
                          (await AlarmService.instance.getActiveAlarms())
                              .length;
                      if (!mounted) return;
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            '60 saniye sonrası için demo alarm kuruldu. Planlı alarm sayısı: $count',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.timer_outlined),
                    label: const Text('60 Sn Demo Alarmı Kur'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final canExact =
                          await AlarmService.instance.canScheduleExactAlarm();
                      if (canExact) {
                        messenger.showSnackBar(
                          const SnackBar(
                              content: Text('Exact alarm izni aktif.')),
                        );
                        return;
                      }
                      await AlarmService.instance.openExactAlarmSettings();
                    },
                    icon: const Icon(Icons.security_outlined),
                    label: const Text('Exact Alarm İznini Kontrol Et'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await AlarmService.instance
                          .openBatteryOptimizationSettings();
                    },
                    icon: const Icon(Icons.battery_alert_outlined),
                    label: const Text('Pil Optimizasyon Ayarını Aç'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await AlarmService.instance.stopAllRinging();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Aktif alarm durduruldu.')),
                      );
                    },
                    icon: const Icon(Icons.stop_circle_outlined),
                    label: const Text('Aktif Alarmı Durdur'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Not: Bazı Android cihazlarda pil optimizasyonu açıkken planlı alarmlar gecikebilir. Demo öncesi uygulama için pil tasarrufunu kapatın.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text('Alarımlarım', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_alarms.isEmpty)
            const Card(
              child: ListTile(
                leading: Icon(Icons.notifications_off_outlined),
                title: Text('Henüz alarm yok'),
                subtitle: Text('Bitki adı ve saat seçerek alarm ekleyin.'),
              ),
            ),
          ..._alarms.map(
            (a) => Card(
              child: ListTile(
                leading: const Icon(Icons.local_florist),
                title: Text(a.plantName),
                subtitle: Text(
                  '${_fmtTime(a.hour, a.minute)} • ${_fmtDaySet(a.weekdays)}\n${a.alarmMessage}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Switch(
                      value: a.enabled,
                      onChanged: (v) => _toggleAlarm(a, v),
                    ),
                    IconButton(
                      onPressed: () => _deleteAlarm(a.id),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
