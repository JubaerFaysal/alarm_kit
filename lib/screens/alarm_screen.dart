import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/alarm_service.dart';

class AlarmRingScreen extends StatefulWidget {
  final String alarmId;
  final String label;

  const AlarmRingScreen({
    super.key,
    required this.alarmId,
    required this.label,
  });

  @override
  State<AlarmRingScreen> createState() => _AlarmRingScreenState();
}

class _AlarmRingScreenState extends State<AlarmRingScreen>
    with SingleTickerProviderStateMixin {
  late AudioPlayer _player;
  late AnimationController _controller;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _startAlarmSound();
  }

  Future<void> _startAlarmSound() async {
    setState(() => _isPlaying = true);

    // Play a bundled ringtone. Place an MP3 file in assets/audio/
    await _player.play(AssetSource('audio/alarm.mp3'), volume: 1.0,);
  }

  Future<void> _stopAlarm() async {
    await _player.stop();
    setState(() => _isPlaying = false);
  }

  Future<void> _onDone() async {
    await _stopAlarm();
    await AlarmService().stopAlarm(widget.alarmId);
    if (mounted) Navigator.pop(context);
  }

  Future<void> _onRepeat() async {
    await _stopAlarm();
    // Snooze for 5 minutes
    final now = DateTime.now().add(const Duration(minutes: 5));
    await AlarmService().scheduleOneShotAlarm(
      dateTime: now,
      label: '${widget.label} (Snoozed)',
      tintColor: '#FF3B30',
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _controller.dispose();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ScaleTransition(
                scale: Tween(begin: 1.0, end: 1.2).animate(
                  CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
                ),
                child: Icon(Icons.alarm, size: 120, color: Colors.redAccent),
              ),
              const SizedBox(height: 24),
              Text(
                widget.label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              if (_isPlaying)
                const Text(
                  'Ringing...',
                  style: TextStyle(color: Colors.white70),
                ),
              const SizedBox(height: 60),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[800],
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 22),
                    ),
                    onPressed: _onRepeat,
                    icon: const Icon(Icons.repeat),
                    label: const Text('Repeat'),
                  ),
                  const SizedBox(width: 24),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(
                          vertical: 14, horizontal: 22),
                    ),
                    onPressed: _onDone,
                    icon: const Icon(Icons.check),
                    label: const Text('Done'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
