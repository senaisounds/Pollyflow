import 'package:flutter/material.dart';

import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';

/// Crisp tactile check-off control with a brief pop / burst on complete.
class CheckOffBurst extends StatefulWidget {
  final bool completed;
  final bool compact;
  final VoidCallback? onToggle;
  final Color? color;

  const CheckOffBurst({
    super.key,
    required this.completed,
    this.compact = false,
    this.onToggle,
    this.color,
  });

  @override
  State<CheckOffBurst> createState() => _CheckOffBurstState();
}

class _CheckOffBurstState extends State<CheckOffBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop;
  late final Animation<double> _scale;
  int _burstKey = 0;
  bool _showBurst = false;

  @override
  void initState() {
    super.initState();
    _pop = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.18)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 55,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.18, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 45,
      ),
    ]).animate(_pop);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  void _handleTap() {
    final willComplete = !widget.completed;
    widget.onToggle?.call();
    if (willComplete) {
      _pop.forward(from: 0);
      setState(() {
        _burstKey++;
        _showBurst = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.color ?? AmbientGlass.mood.accent;
    final size = widget.compact ? 14.0 : 16.0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onToggle == null ? null : _handleTap,
      child: SizedBox(
        width: size + 10,
        height: size + 10,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            if (_showBurst)
              IgnorePointer(
                child: _BurstRing(
                  key: ValueKey(_burstKey),
                  color: accent,
                  onDone: () {
                    if (mounted) setState(() => _showBurst = false);
                  },
                ),
              ),
            ScaleTransition(
              scale: _scale,
              child: Icon(
                widget.completed
                    ? Icons.check_circle_rounded
                    : Icons.circle_outlined,
                size: size,
                color: widget.completed ? accent : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BurstRing extends StatelessWidget {
  final Color color;
  final VoidCallback onDone;

  const _BurstRing({
    super.key,
    required this.color,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.6),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      onEnd: onDone,
      builder: (context, value, child) {
        return Opacity(
          opacity: (1.4 - value).clamp(0.0, 1.0),
          child: Container(
            width: 10 * value + 8,
            height: 10 * value + 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withValues(alpha: 0.55),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 8 * value,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Micro-block quick-complete feedback chip (optional overlay).
class CheckOffSpark extends StatelessWidget {
  final Color? color;

  const CheckOffSpark({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    final accent = color ?? LiquidGlassTokens.accent;
    return Icon(
      Icons.auto_awesome,
      size: 10,
      color: accent.withValues(alpha: 0.7),
    );
  }
}
