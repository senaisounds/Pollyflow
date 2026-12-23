import 'package:flutter/material.dart';
import 'dart:math';

/// Soft atmospheric wash behind the home bubble canvas.
///
/// Uses cheap radial gradients instead of [MaskFilter.blur] CustomPaint,
/// which was a major GPU cost on Flutter Web (especially mobile browsers).
class DynamicBackground extends StatefulWidget {
  final Color baseColor;
  const DynamicBackground({super.key, this.baseColor = Colors.deepPurple});

  @override
  State<DynamicBackground> createState() => _DynamicBackgroundState();
}

class _DynamicBackgroundState extends State<DynamicBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value * 2 * pi;
          final dx1 = cos(t) * 0.04;
          final dy1 = sin(t) * 0.05;
          final dx2 = cos(t + 2.1) * 0.05;
          final dy2 = sin(t + 1.3) * 0.04;

          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                        const Color(0xFF141821),
                        widget.baseColor,
                        0.22,
                      ) ??
                      widget.baseColor,
                  const Color(0xFF0A0B0D),
                  Color.lerp(
                        const Color(0xFF0D1218),
                        widget.baseColor,
                        0.12,
                      ) ??
                      const Color(0xFF0D1218),
                ],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment( -0.35 + dx1, -0.45 + dy1),
                  child: _blob(
                    color: widget.baseColor.withValues(alpha: 0.18),
                    size: 280,
                  ),
                ),
                Align(
                  alignment: Alignment(0.55 + dx2, 0.35 + dy2),
                  child: _blob(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.10),
                    size: 320,
                  ),
                ),
                Align(
                  alignment: Alignment(-0.6 + dx2, 0.65 + dy1),
                  child: _blob(
                    color: const Color(0xFFF472B6).withValues(alpha: 0.08),
                    size: 240,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _blob({required Color color, required double size}) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              color,
              color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
