import 'package:flutter_alarmkit/flutter_alarmkit.dart';
import 'package:flutter/material.dart';

import '../screens/alarm_screen.dart';

class AlarmService {
  final _alarmkit = FlutterAlarmkit();

  Future<bool> requestAuthorization() async {
    try {
      return await _alarmkit.requestAuthorization();
    } catch (e) {
      debugPrint('Authorization error: $e');
      return false;
    }
  }

  Future<String> scheduleOneShotAlarm({
    required DateTime dateTime,
    required String label,
    String? tintColor,
  }) async {
    final timestamp = dateTime.millisecondsSinceEpoch / 1000;
    return await _alarmkit.scheduleOneShotAlarm(
      label: label,
      tintColor: tintColor ?? '#FF3B30',
      timestamp: timestamp,
    );
  }

  Future<void> stopAlarm(String alarmId) async {
    await _alarmkit.stopAlarm(alarmId: alarmId);
  }

  void listenToAlarmUpdates(BuildContext context) {
    FlutterAlarmkit.alarmUpdates().listen((update) {
      final type = update['event'] ?? update['type'];
      final id = update['id'] ?? '';
      final label = update['label'] ?? 'Alarm';

      if (type == 'started' || type == 'triggered') {
        Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => AlarmRingScreen(alarmId: id, label: label),
        ));
      }
    });
  }
}
