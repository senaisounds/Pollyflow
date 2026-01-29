import 'package:flutter/material.dart';
import 'dart:math';

class DynamicBackground extends StatefulWidget {
  final Color baseColor;
  const DynamicBackground({super.key, this.baseColor = Colors.deepPurple});

  @override
  State<DynamicBackground> createState() => _DynamicBackgroundState();
}

class _DynamicBackgroundState extends State<DynamicBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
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
          return TweenAnimationBuilder<Color?>(
            tween: ColorTween(end: widget.baseColor),
            duration: const Duration(seconds: 2),
            builder: (context, color, child) {
              return CustomPaint(
                painter: LavaLampPainter(
                  animationValue: _controller.value,
                  baseColor: color ?? widget.baseColor,
                ),
                child: Container(),
              );
            },
          );
        },
      ),
    );
  }
}

class LavaLampPainter extends CustomPainter {
  final double animationValue;
  final Color baseColor;

  LavaLampPainter({required this.animationValue, required this.baseColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    // Draw three large moving blobs
    _drawBlob(canvas, size, paint, 0.4, 0.3, 180, 0.0, baseColor.withOpacity(0.15));
    _drawBlob(canvas, size, paint, 0.7, 0.6, 220, 0.3, Colors.tealAccent.withOpacity(0.1));
    _drawBlob(canvas, size, paint, 0.2, 0.8, 200, 0.7, Colors.pinkAccent.withOpacity(0.1));
  }

  void _drawBlob(Canvas canvas, Size size, Paint paint, double relX, double relY, double radius, double offset, Color color) {
    final double angle = (animationValue + offset) * 2 * pi;
    final double x = size.width * relX + cos(angle) * 50;
    final double y = size.height * relY + sin(angle) * 80;
    
    paint.color = color;
    canvas.drawCircle(Offset(x, y), radius, paint);
  }

  @override
  bool shouldRepaint(covariant LavaLampPainter oldDelegate) => 
      oldDelegate.animationValue != animationValue || oldDelegate.baseColor != baseColor;
}

