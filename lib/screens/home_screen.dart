import 'package:flutter/material.dart';
import '../services/alarm_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AlarmService _alarmService = AlarmService();
  TimeOfDay? _selectedTime;
  String? _alarmId;

  @override
  void initState() {
    super.initState();
    _alarmService.listenToAlarmUpdates(context);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked =
    await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _setAlarm() async {
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a time first')),
      );
      return;
    }

    // convert TimeOfDay to DateTime
    final now = DateTime.now();
    var alarmTime = DateTime(
      now.year,
      now.month,
      now.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    // if the chosen time is already past today, set for tomorrow
    if (alarmTime.isBefore(now)) {
      alarmTime = alarmTime.add(const Duration(days: 1));
    }

    try {
      final id = await _alarmService.scheduleOneShotAlarm(
        dateTime: alarmTime,
        label: 'Alarm at ${_selectedTime!.format(context)}',
      );
      setState(() => _alarmId = id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Alarm set for ${_selectedTime!.format(context)}')),
      );
    } catch (e) {
      debugPrint('$e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to schedule alarm: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alarm App')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _selectedTime == null
                  ? 'No time selected'
                  : 'Selected: ${_selectedTime!.format(context)}',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickTime,
              icon: const Icon(Icons.access_time),
              label: const Text('Pick Time'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _setAlarm,
              icon: const Icon(Icons.alarm_add),
              label: const Text('Set Alarm'),
            ),
            if (_alarmId != null) ...[
              const SizedBox(height: 20),
              Text('Alarm ID: $_alarmId'),
            ],
          ],
        ),
      ),
    );
  }
}
