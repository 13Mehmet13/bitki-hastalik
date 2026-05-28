import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';

import '../../../core/services/alarm_service.dart';

class AlarmRingScreen extends StatelessWidget {
  const AlarmRingScreen({super.key, required this.alarm});

  final AlarmSettings alarm;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101828),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.alarm_on, size: 88, color: Colors.white),
                const SizedBox(height: 24),
                Text(
                  alarm.notificationSettings.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  alarm.notificationSettings.body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFFD0D5DD),
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 36),
                FilledButton.icon(
                  onPressed: () async {
                    await AlarmService.instance.stopAllRinging();
                    if (!context.mounted) return;
                    Navigator.of(context).maybePop();
                  },
                  icon: const Icon(Icons.stop_circle),
                  label: const Text('Durdur'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(64),
                    backgroundColor: const Color(0xFFB42318),
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
