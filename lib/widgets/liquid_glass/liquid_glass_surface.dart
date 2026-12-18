import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/liquid_glass_tokens.dart';

/// Translucent refracting glass surface with specular edge + ambient depth.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? tint;
  final double blurSigma;
  final bool strong;
  final bool showSpecular;
  final List<BoxShadow>? shadows;
  final Border? border;
  final VoidCallback? onTap;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.tint,
    this.blurSigma = LiquidGlassTokens.blurSigma,
    this.strong = false,
    this.showSpecular = true,
    this.shadows,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ??
        BorderRadius.circular(LiquidGlassTokens.radiusMd);
    final glass = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: strong ? LiquidGlassTokens.blurSigmaStrong : blurSigma,
          sigmaY: strong ? LiquidGlassTokens.blurSigmaStrong : blurSigma,
        ),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LiquidGlassTokens.glassGradient(tint: tint),
            border: border ??
                Border.all(
                  color: LiquidGlassTokens.glassBorder,
                  width: 1.1,
                ),
            boxShadow: shadows ??
                LiquidGlassTokens.ambientDepth(glow: tint),
          ),
          child: Stack(
            children: [
              if (showSpecular)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        gradient: LiquidGlassTokens.specularEdge,
                      ),
                    ),
                  ),
                ),
              // Fine inner glass rim
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              child,
            ],
          ),
        ),
      ),
    );

    if (onTap == null) return glass;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: LiquidGlassTokens.accent.withValues(alpha: 0.12),
        highlightColor: Colors.white.withValues(alpha: 0.04),
        child: glass,
      ),
    );
  }
}
