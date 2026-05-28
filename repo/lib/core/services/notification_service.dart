import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/plant_alarm.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(settings);
  }

  NotificationDetails _alarmDetails() {
    const androidDetails = AndroidNotificationDetails(
      'plant_alarm_channel_v2',
      'Bitki Alarmlari',
      channelDescription: 'Sulama ve bitki bakim alarmlari',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      visibility: NotificationVisibility.public,
      category: AndroidNotificationCategory.alarm,
      fullScreenIntent: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
      ticker: 'Bitki alarmi',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );
    return const NotificationDetails(android: androidDetails, iOS: iosDetails);
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  Future<void> scheduleWateringAlarms({
    required bool enabled,
    required List<TimeOfDay> times,
    required Set<int> weekdays,
  }) async {
    await cancelWateringAlarms();
    if (!enabled || weekdays.isEmpty || times.isEmpty) return;

    final details = _alarmDetails();

    for (final day in weekdays) {
      for (var i = 0; i < times.length; i++) {
        await _plugin.zonedSchedule(
          2000 + (day * 10) + i,
          'Sulama Hatirlatmasi',
          'Bitkini sulama zamani geldi.',
          _nextInstanceOfDayAndTime(day, times[i]),
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  Future<void> schedulePlantAlarms(List<PlantAlarm> alarms) async {
    await cancelAllPlantAlarms();
    final details = _alarmDetails();

    for (final alarm in alarms) {
      if (!alarm.enabled || alarm.weekdays.isEmpty) continue;
      final t = TimeOfDay(hour: alarm.hour, minute: alarm.minute);
      for (var i = 0; i < alarm.weekdays.length; i++) {
        final day = alarm.weekdays[i];
        await _plugin.zonedSchedule(
          _stableAlarmNotificationId(alarm.id, day, i),
          'Sulama Alarmı',
          '${alarm.plantName} için sulama zamanı.',
          _nextInstanceOfDayAndTime(day, t),
          details,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  int _stableAlarmNotificationId(int alarmId, int weekday, int slot) {
    final safeBase = alarmId.abs() % 100000;
    return 5000 + (safeBase * 100) + (weekday * 10) + slot;
  }

  Future<void> cancelAllPlantAlarms() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final n in pending) {
      if (n.id >= 5000) {
        await _plugin.cancel(n.id);
      }
    }
  }

  Future<void> cancelWateringAlarms() async {
    for (var day = 1; day <= 7; day++) {
      for (var i = 0; i < 5; i++) {
        await _plugin.cancel(2000 + (day * 10) + i);
      }
    }
  }

  Future<void> scheduleTestNotificationInSeconds(int seconds) async {
    final details = _alarmDetails();

    final when = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    await _plugin.zonedSchedule(
      1999,
      'Test Alarmı',
      'Bu bir test sulama alarmıdır.',
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showImmediateTestNotification() async {
    final details = _alarmDetails();
    await _plugin.show(
      1998,
      'Anlık Test Bildirimi',
      'Bildirim sistemi çalışıyor.',
      details,
    );
  }

  Future<void> showImmediateAlarmNow() async {
    final details = _alarmDetails();
    await _plugin.show(
      1887,
      'Anlık Alarm',
      'Bu bir anlık alarm testidir.',
      details,
    );
  }

  Future<void> scheduleDemoAlarmInSeconds(int seconds) async {
    final details = _alarmDetails();
    final when = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    await _plugin.zonedSchedule(
      1888,
      'Demo Alarmı',
      'Alarm testi: bu bildirim planlı olarak çaldı.',
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<int> pendingCount() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  Future<void> createSystemClockAlarm({
    required String plantName,
    required int hour,
    required int minute,
    required List<int> weekdays,
  }) async {
    if (!Platform.isAndroid) return;
    final intent = AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.MESSAGE': '$plantName sulama alarmı',
        'android.intent.extra.alarm.HOUR': hour,
        'android.intent.extra.alarm.MINUTES': minute,
        'android.intent.extra.alarm.DAYS': weekdays,
        'android.intent.extra.alarm.SKIP_UI': true,
      },
    );
    await intent.launch();
  }

  tz.TZDateTime _nextInstanceOfDayAndTime(int weekday, TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    while (scheduled.weekday != weekday || scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
