import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

enum LiquidGlassButtonStyle { filled, glass, ghost }

/// Primary glass-aware button with spring press feedback.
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

class _LiquidGlassButtonState extends State<LiquidGlassButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? LiquidGlassTokens.accent;
    final enabled = widget.onPressed != null;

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
            letterSpacing: 0.3,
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
            borderRadius:
                BorderRadius.circular(LiquidGlassTokens.radiusMd),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                accent,
                accent.withValues(alpha: 0.82),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.28),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.35),
              width: 0.8,
            ),
          ),
          child: content,
        );
      case LiquidGlassButtonStyle.glass:
        button = LiquidGlassSurface(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          tint: accent,
          borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusMd),
          // Avoid nested blurs when buttons sit on glass surfaces.
          enableBlur: false,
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
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled
            ? (_) {
                setState(() => _pressed = false);
                HapticService.light();
                widget.onPressed?.call();
              }
            : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        child: button
            .animate(target: _pressed ? 1 : 0)
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(0.96, 0.96),
              duration: 120.ms,
              curve: Curves.easeOut,
            ),
      ),
    );
  }
}
