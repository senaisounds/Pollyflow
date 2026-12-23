import 'package:flutter/material.dart';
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
    this.padding = const EdgeInsets.all(20),
    this.borderRadius,
    this.tint,
    this.onTap,
    this.animateIn = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget card = LiquidGlassSurface(
      borderRadius: borderRadius ??
          LiquidGlassTokens.continuousRadius(LiquidGlassTokens.radiusLg),
      padding: padding,
      tint: tint,
      strong: true,
      showChromatic: true,
      highlightBias: 0.15,
      onTap: onTap,
      child: child,
    );

    if (animateIn) {
      card = TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.96, end: 1),
        duration: LiquidGlassTokens.springDuration,
        curve: LiquidGlassTokens.springCurve,
        builder: (context, scale, child) {
          return Opacity(
            opacity: ((scale - 0.96) / 0.04).clamp(0.0, 1.0),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: card,
      );
    }

    return card;
  }
}
