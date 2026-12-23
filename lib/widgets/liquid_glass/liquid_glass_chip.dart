import 'package:flutter/material.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Compact glass pill / chip for labels like "Carried over", block kinds, etc.
class LiquidGlassChip extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;
  final bool selected;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const LiquidGlassChip({
    super.key,
    required this.label,
    this.color,
    this.icon,
    this.selected = false,
    this.onTap,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
  });

  @override
  Widget build(BuildContext context) {
    final accent = color ?? LiquidGlassTokens.accent;
    return AnimatedScale(
      scale: selected ? 1.03 : 1.0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: LiquidGlassSurface(
        borderRadius: BorderRadius.circular(999),
        padding: padding,
        tint: selected ? accent : Colors.white,
        blurSigma: 12,
        // Chips are dense and often inside scrollables — skip BackdropFilter.
        enableBlur: false,
        showSpecular: selected,
        border: Border.all(
          color: selected
              ? accent.withValues(alpha: 0.65)
              : LiquidGlassTokens.glassBorderSoft,
          width: selected ? 1.2 : 0.8,
        ),
        onTap: onTap,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12, color: selected ? accent : Colors.white70),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : Colors.white70,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
