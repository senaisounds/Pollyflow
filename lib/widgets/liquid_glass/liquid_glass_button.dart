import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

enum LiquidGlassButtonStyle { filled, glass, ghost }

/// Primary glass-aware button with spring squash-and-stretch press feedback.
class LiquidGlassButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final LiquidGlassButtonStyle style;
  final Color? accent;
  final bool expand;

  const LiquidGlassButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.style = LiquidGlassButtonStyle.filled,
    this.accent,
    this.expand = false,
  });

  @override
  State<LiquidGlassButton> createState() => _LiquidGlassButtonState();
}

class _LiquidGlassButtonState extends State<LiquidGlassButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.94)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 35,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.94, end: 1.03)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 40,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.03, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 25,
      ),
    ]).animate(_press);
  }

  @override
  void dispose() {
    _press.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? LiquidGlassTokens.accent;
    final enabled = widget.onPressed != null;
    final pressed = _press.value;

    Widget content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.icon != null) ...[
          Icon(
            widget.icon,
            size: 18,
            color: widget.style == LiquidGlassButtonStyle.filled
                ? Colors.black87
                : accent,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.label,
          style: TextStyle(
            color: widget.style == LiquidGlassButtonStyle.filled
                ? Colors.black87
                : Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
            letterSpacing: -0.1,
          ),
        ),
      ],
    );

    Widget button;
    switch (widget.style) {
      case LiquidGlassButtonStyle.filled:
        button = Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: LiquidGlassTokens.continuousRadius(
              LiquidGlassTokens.radiusMd,
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(accent, Colors.white, 0.18) ?? accent,
                accent.withValues(alpha: 0.88),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.32),
                blurRadius: 18,
                offset: const Offset(0, 7),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.4),
              width: 0.9,
            ),
          ),
          child: content,
        );
      case LiquidGlassButtonStyle.glass:
        button = LiquidGlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          tint: accent,
          borderRadius: LiquidGlassTokens.continuousRadius(
            LiquidGlassTokens.radiusMd,
          ),
          enableBlur: false,
          highlightBias: pressed,
          child: content,
        );
      case LiquidGlassButtonStyle.ghost:
        button = Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: content,
        );
    }

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTapDown: enabled ? (_) => _press.forward(from: 0) : null,
        onTapCancel: enabled
            ? () {
                if (_press.value < 1) _press.reverse();
              }
            : null,
        onTapUp: enabled
            ? (_) {
                HapticService.light();
                widget.onPressed?.call();
              }
            : null,
        child: ScaleTransition(scale: _scale, child: button),
      ),
    );
  }
}
