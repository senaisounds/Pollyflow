import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../services/focus_audio/focus_soundscape.dart';
import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';

/// Lightweight glass bars visualizer — isolated so Schedule never rebuilds.
class FocusWaveform extends StatefulWidget {
  final bool playing;
  final FocusSoundscape soundscape;
  final Color? color;
  final double height;
  final int barCount;

  const FocusWaveform({
    super.key,
    required this.playing,
    required this.soundscape,
    this.color,
    this.height = 22,
    this.barCount = 7,
  });

  @override
  State<FocusWaveform> createState() => _FocusWaveformState();
}

class _FocusWaveformState extends State<FocusWaveform>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  double _t = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((elapsed) {
      if (!widget.playing) return;
      setState(() => _t = elapsed.inMilliseconds / 1000.0);
    });
    if (widget.playing) _ticker.start();
  }

  @override
  void didUpdateWidget(covariant FocusWaveform oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.playing && !_ticker.isActive) {
      _ticker.start();
    } else if (!widget.playing && _ticker.isActive) {
      _ticker.stop();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ??
        AmbientGlass.mood.accent;
    final energy = widget.soundscape.visualEnergy;

    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        width: widget.barCount * 5.0,
        child: CustomPaint(
          painter: _WavePainter(
            t: widget.playing ? _t : 0,
            playing: widget.playing,
            energy: energy,
            color: accent,
            barCount: widget.barCount,
          ),
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double t;
  final bool playing;
  final double energy;
  final Color color;
  final int barCount;

  _WavePainter({
    required this.t,
    required this.playing,
    required this.energy,
    required this.color,
    required this.barCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: playing ? 0.85 : 0.28)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;

    final mid = size.height / 2;
    final gap = size.width / barCount;

    for (var i = 0; i < barCount; i++) {
      final phase = t * (1.6 + energy) + i * 0.55;
      final wave = playing
          ? (0.35 + 0.65 * ((math.sin(phase) + 1) / 2) * energy)
          : 0.22;
      final h = size.height * wave * 0.9;
      final x = gap * i + gap / 2;
      canvas.drawLine(
        Offset(x, mid - h / 2),
        Offset(x, mid + h / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.t != t ||
      oldDelegate.playing != playing ||
      oldDelegate.energy != energy ||
      oldDelegate.color != color;
}

/// Tiny static idle mark when audio is off — no ticker cost.
class FocusWaveformIdle extends StatelessWidget {
  final Color? color;

  const FocusWaveformIdle({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return FocusWaveform(
      playing: false,
      soundscape: FocusSoundscape.brownNoise,
      color: color ?? LiquidGlassTokens.accent,
      height: 18,
      barCount: 5,
    );
  }
}
