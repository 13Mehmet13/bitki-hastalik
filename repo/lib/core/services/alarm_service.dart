import 'dart:io';

import 'package:alarm/alarm.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/plant_alarm.dart';

/// Production-grade alarm orchestration service.
///
/// This service uses the `alarm` package (native AlarmManager based on Android)
/// for exact alarms that can ring while the app is in background/closed.
class AlarmService {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  static const String _alarmToneKeyPref = 'alarmToneKey';
  static const String _toneStandard = 'standard';
  static const String _toneSoft = 'soft';
  static const Map<String, String> toneAssets = {
    _toneStandard: 'assets/alarm.mp3',
    _toneSoft: 'assets/alarm_soft.mp3',
  };
  static const int _idBase = 100000;
  static const int _idMultiplier = 10;

  final FlutterLocalNotificationsPlugin _permPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    debugPrint('[AlarmService] init start');
    await Alarm.init();
    debugPrint('[AlarmService] Alarm.init completed');
    await requestRuntimePermissions();
  }

  Future<String> getSelectedToneKey() async {
    final sp = await SharedPreferences.getInstance();
    final key = sp.getString(_alarmToneKeyPref) ?? _toneStandard;
    return toneAssets.containsKey(key) ? key : _toneStandard;
  }

  Future<void> setSelectedToneKey(String toneKey) async {
    if (!toneAssets.containsKey(toneKey)) return;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_alarmToneKeyPref, toneKey);
    debugPrint('[AlarmService] tone updated=$toneKey');
  }

  /// Requests Android notification and exact alarm permissions where required.
  Future<void> requestRuntimePermissions() async {
    if (!Platform.isAndroid) return;
    final androidImpl = _permPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
    debugPrint('[AlarmService] runtime permissions requested');
  }

  /// Checks whether exact alarms can be scheduled on this device state.
  Future<bool> canScheduleExactAlarm() async {
    if (!Platform.isAndroid) return true;
    final androidImpl = _permPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final allowed = await androidImpl?.canScheduleExactNotifications();
    return allowed ?? false;
  }

  /// Opens system page for exact alarm permission (Android 12+).
  Future<void> openExactAlarmSettings() async {
    if (!Platform.isAndroid) return;
    const intent = AndroidIntent(
      action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
    );
    await intent.launch();
  }

  /// Opens app notification settings (Android).
  Future<void> openNotificationSettings() async {
    if (!Platform.isAndroid) return;
    const intent =
        AndroidIntent(action: 'android.settings.APP_NOTIFICATION_SETTINGS');
    await intent.launch();
  }

  /// Opens general battery optimization settings page (vendor-dependent behavior).
  Future<void> openBatteryOptimizationSettings() async {
    if (!Platform.isAndroid) return;
    const intent = AndroidIntent(
      action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS',
    );
    await intent.launch();
  }

  /// Opens Android full-screen notification permission page (Android 14+ behavior).
  Future<void> openFullScreenIntentSettings() async {
    if (!Platform.isAndroid) return;
    const intent = AndroidIntent(
      action: 'android.settings.MANAGE_APP_USE_FULL_SCREEN_INTENT',
    );
    await intent.launch();
  }

  /// Opens the phone's native alarm app screen with prefilled values.
  Future<void> openSystemAlarmCreateScreen({
    required String label,
    required int hour,
    required int minute,
    required List<int> weekdays,
  }) async {
    if (!Platform.isAndroid) return;
    final intent = AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.MESSAGE': label,
        'android.intent.extra.alarm.HOUR': hour,
        'android.intent.extra.alarm.MINUTES': minute,
        'android.intent.extra.alarm.DAYS': weekdays,
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    );
    await intent.launch();
  }

  /// Schedules all alarms for a single plant profile.
  ///
  /// For each selected weekday, we schedule next exact occurrence.
  /// If selected time is already passed today, next week is selected automatically.
  Future<void> setAlarm(PlantAlarm alarm) async {
    debugPrint('[AlarmService] setAlarm called id=${alarm.id}');
    await cancelAlarm(alarm.id);
    if (!alarm.enabled || alarm.weekdays.isEmpty) return;

    final selectedTone = await getSelectedToneKey();
    final audioPath = toneAssets[selectedTone] ?? toneAssets[_toneStandard]!;

    for (final weekday in alarm.weekdays.toSet()) {
      final dateTime = _nextOccurrence(
        weekday: weekday,
        hour: alarm.hour,
        minute: alarm.minute,
      );
      final alarmId = _composeId(alarm.id, weekday);
      final settings = AlarmSettings(
        id: alarmId,
        dateTime: dateTime,
        assetAudioPath: audioPath,
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: true,
        androidFullScreenIntent: true,
        androidStopAlarmOnTermination: false,
        volumeSettings: const VolumeSettings.fixed(
          volume: 1.0,
          volumeEnforced: true,
        ),
        notificationSettings: NotificationSettings(
          title: '${alarm.plantName} Alarmı',
          body: alarm.alarmMessage,
          stopButton: 'Durdur',
        ),
      );

      final success = await Alarm.set(alarmSettings: settings);
      debugPrint(
        '[AlarmService] scheduled id=$alarmId date=${settings.dateTime.toIso8601String()} success=$success',
      );
    }
  }

  /// Stops currently ringing or scheduled instances for a plant alarm group.
  Future<void> stopAlarm(int plantAlarmId) async {
    debugPrint('[AlarmService] stopAlarm plantId=$plantAlarmId');
    for (var weekday = 1; weekday <= 7; weekday++) {
      final id = _composeId(plantAlarmId, weekday);
      await Alarm.stop(id);
    }
  }

  /// Cancels scheduled instances for a plant alarm group.
  Future<void> cancelAlarm(int plantAlarmId) async {
    debugPrint('[AlarmService] cancelAlarm plantId=$plantAlarmId');
    for (var weekday = 1; weekday <= 7; weekday++) {
      final id = _composeId(plantAlarmId, weekday);
      await Alarm.stop(id);
    }
  }

  /// Stops all ringing alarms instantly.
  Future<void> stopAllRinging() async {
    debugPrint('[AlarmService] stopAllRinging');
    await Alarm.stopAll();
  }

  /// Returns currently active scheduled alarm settings from the native layer.
  Future<List<AlarmSettings>> getActiveAlarms() async {
    final alarms = await Alarm.getAlarms();
    debugPrint('[AlarmService] active alarms count=${alarms.length}');
    return alarms;
  }

  /// Sync entry point to update all plant alarms at once.
  Future<void> syncPlantAlarms(List<PlantAlarm> alarms) async {
    for (final alarm in alarms) {
      await setAlarm(alarm);
    }
  }

  /// Demo helper: one-shot alarm in N seconds (exact).
  Future<void> scheduleDemoAlarmInSeconds(int seconds) async {
    final now = DateTime.now();
    const id = _idBase - 1;
    final selectedTone = await getSelectedToneKey();
    final audioPath = toneAssets[selectedTone] ?? toneAssets[_toneStandard]!;
    await Alarm.stop(id);
    final success = await Alarm.set(
      alarmSettings: AlarmSettings(
        id: id,
        dateTime: now.add(Duration(seconds: seconds)),
        assetAudioPath: audioPath,
        loopAudio: true,
        vibrate: true,
        warningNotificationOnKill: true,
        androidFullScreenIntent: true,
        androidStopAlarmOnTermination: false,
        volumeSettings: const VolumeSettings.fixed(
          volume: 1.0,
          volumeEnforced: true,
        ),
        notificationSettings: const NotificationSettings(
          title: 'Demo Alarmı',
          body: 'Planlı demo alarmı çalıyor.',
          stopButton: 'Durdur',
        ),
      ),
    );
    debugPrint('[AlarmService] demo alarm scheduled success=$success');
  }

  int _composeId(int plantAlarmId, int weekday) {
    final safe = plantAlarmId.abs() % _idBase;
    return (safe * _idMultiplier) + weekday;
  }

  /// Calculates the next occurrence in local time.
  DateTime _nextOccurrence({
    required int weekday,
    required int hour,
    required int minute,
  }) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    while (target.weekday != weekday || !target.isAfter(now)) {
      target = target.add(const Duration(days: 1));
    }
    return target;
  }
}
