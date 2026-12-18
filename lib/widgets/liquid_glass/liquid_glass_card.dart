import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Elevated glass card for sheets, dialogs, and content panels.
class LiquidGlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final Color? tint;
  final VoidCallback? onTap;
  final bool animateIn;

  const LiquidGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius,
    this.tint,
    this.onTap,
    this.animateIn = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = LiquidGlassSurface(
      borderRadius: borderRadius ??
          BorderRadius.circular(LiquidGlassTokens.radiusLg),
      padding: padding,
      tint: tint,
      strong: true,
      onTap: onTap,
      child: child,
    );

    if (animateIn) {
      card = card
          .animate()
          .fadeIn(duration: 320.ms, curve: Curves.easeOut)
          .scale(
            begin: const Offset(0.96, 0.96),
            end: const Offset(1, 1),
            duration: LiquidGlassTokens.springDuration,
            curve: LiquidGlassTokens.springCurve,
          );
    }

    return card;
  }
}
