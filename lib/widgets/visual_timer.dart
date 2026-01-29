import 'dart:async';
import 'package:flutter/material.dart';
import '../services/haptic_service.dart';

class VisualTimer extends StatefulWidget {
  final Color color;
  final Duration duration;
  final VoidCallback? onComplete;

  const VisualTimer({
    super.key,
    required this.color,
    required this.duration,
    this.onComplete,
  });

  @override
  State<VisualTimer> createState() => _VisualTimerState();
}

class _VisualTimerState extends State<VisualTimer> {
  late double _percent;
  Timer? _timer;
  bool _isRunning = false;
  late int _secondsRemaining;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.duration.inSeconds;
    _percent = 1.0;
  }

  void _toggleTimer() {
    if (_isRunning) {
      HapticService.light();
      _timer?.cancel();
    } else {
      HapticService.medium();
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
            _percent = _secondsRemaining / widget.duration.inSeconds;
          } else {
            _timer?.cancel();
            _isRunning = false;
            widget.onComplete?.call();
          }
        });
      });
    }
    setState(() {
      _isRunning = !_isRunning;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleTimer,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(
              value: _percent,
              strokeWidth: 8,
              backgroundColor: widget.color.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation(widget.color),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _formatTime(_secondsRemaining),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Text(
                _isRunning ? 'FOCUSING' : 'READY',
                style: TextStyle(
                  color: widget.color.withOpacity(0.7),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
          if (!_isRunning)
            Positioned(
              bottom: 10,
              child: Icon(Icons.play_arrow, color: widget.color.withOpacity(0.5), size: 16),
            ),
        ],
      ),
    );
  }
}

