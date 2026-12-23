import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Circular / rounded Liquid Glass icon button with spring press physics.
class LiquidGlassIconButton extends StatefulWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;
  final bool filled;

  const LiquidGlassIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size = 40,
    this.filled = false,
  });

  @override
  State<LiquidGlassIconButton> createState() => _LiquidGlassIconButtonState();
}

class _LiquidGlassIconButtonState extends State<LiquidGlassIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _press;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.86)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 30,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.86, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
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
    final accent = widget.color ?? LiquidGlassTokens.accent;
    final enabled = widget.onPressed != null;
    final child = Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        onTap: enabled
            ? () {
                _press.forward(from: 0);
                HapticService.light();
                widget.onPressed?.call();
              }
            : null,
        child: ScaleTransition(
          scale: _scale,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: LiquidGlassSurface(
              enableBlur: false,
              showChromatic: true,
              highlightBias: 0.25,
              borderRadius: BorderRadius.circular(
                widget.filled ? LiquidGlassTokens.radiusMd : 999,
              ),
              padding: EdgeInsets.zero,
              tint: widget.filled ? accent : Colors.white,
              border: Border.all(
                color: widget.filled
                    ? accent.withValues(alpha: 0.55)
                    : LiquidGlassTokens.glassBorderSoft,
              ),
              child: Center(
                child: Icon(
                  widget.icon,
                  size: widget.size * 0.45,
                  color: widget.filled ? accent : Colors.white70,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (widget.tooltip == null) return child;
    return Tooltip(message: widget.tooltip!, child: child);
  }
}
