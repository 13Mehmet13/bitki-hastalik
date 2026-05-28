import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/plant_alarm.dart';

class PlantAlarmStorage {
  PlantAlarmStorage._();
  static const _key = 'plantAlarms';

  static Future<List<PlantAlarm>> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List)
        .map((e) => PlantAlarm.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> save(List<PlantAlarm> alarms) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
        _key, jsonEncode(alarms.map((e) => e.toJson()).toList()));
  }
}
