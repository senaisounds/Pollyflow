import 'dart:ui';
import 'package:flutter/material.dart';
import '../../theme/liquid_glass_tokens.dart';

/// Optical Liquid Glass surface — painted lens refraction + optional blur.
///
/// Set [enableBlur] to false for scrollable / dense lists — translucent fill,
/// specular rim, chromatic edge, and lens depth keep the look without
/// GPU-heavy BackdropFilter. Reserve real blur for floating chrome.
class LiquidGlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Color? tint;
  final double blurSigma;
  final bool strong;
  final bool showSpecular;
  final bool enableBlur;
  final bool showChromatic;
  final List<BoxShadow>? shadows;
  final Border? border;
  final VoidCallback? onTap;
  /// 0–1 press/hover for reactive specular shift on interactive controls.
  final double highlightBias;

  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius,
    this.padding,
    this.tint,
    this.blurSigma = LiquidGlassTokens.blurSigma,
    this.strong = false,
    this.showSpecular = true,
    this.enableBlur = true,
    this.showChromatic = true,
    this.shadows,
    this.border,
    this.onTap,
    this.highlightBias = 0,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ??
        LiquidGlassTokens.continuousRadius(LiquidGlassTokens.radiusMd);
    final t = tint ?? LiquidGlassTokens.glassTint;
    final bias = highlightBias.clamp(0.0, 1.0);

    final fill = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LiquidGlassTokens.glassGradient(tint: t),
        border: border ??
            Border.all(
              color: LiquidGlassTokens.glassBorder,
              width: 1.15,
            ),
        boxShadow: shadows ?? LiquidGlassTokens.ambientDepth(glow: t),
      ),
      child: Stack(
        children: [
          // Inner lens depth wash
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  gradient: RadialGradient(
                    center: Alignment(-0.55 + bias * 0.35, -0.65 + bias * 0.2),
                    radius: 1.15,
                    colors: [
                      Colors.white.withValues(alpha: 0.14 + bias * 0.08),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.55],
                  ),
                ),
              ),
            ),
          ),
          if (showSpecular)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment(-0.95 + bias * 0.4, -1.0),
                      end: Alignment(0.4 + bias * 0.2, 0.6),
                      colors: [
                        LiquidGlassTokens.specularMood
                            .withValues(alpha: 0.75),
                        Colors.white.withValues(alpha: 0.18),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      stops: const [0.0, 0.16, 0.4],
                    ),
                  ),
                ),
              ),
            ),
          // Chromatic / prismatic rim sheen (painted — cheap on web)
          if (showChromatic)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    border: Border.all(
                      width: 0.9,
                      color: Colors.transparent,
                    ),
                    gradient: LiquidGlassTokens.chromaticEdge(tint: t),
                    backgroundBlendMode: BlendMode.softLight,
                  ),
                  child: const SizedBox.expand(),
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
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 0.6,
                  ),
                ),
              ),
            ),
          ),
          // Top hairline specular
          if (showSpecular)
            Positioned(
              top: 0.8,
              left: 14,
              right: 14,
              child: IgnorePointer(
                child: Container(
                  height: 1.1,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(99),
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.55 + bias * 0.2),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );

    final Widget glass;
    if (enableBlur) {
      glass = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: strong ? LiquidGlassTokens.blurSigmaStrong : blurSigma,
            sigmaY: strong ? LiquidGlassTokens.blurSigmaStrong : blurSigma,
          ),
          child: fill,
        ),
      );
    } else {
      glass = ClipRRect(
        borderRadius: radius,
        child: fill,
      );
    }

    final bounded = enableBlur ? RepaintBoundary(child: glass) : glass;

    if (onTap == null) return bounded;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: LiquidGlassTokens.accent.withValues(alpha: 0.12),
        highlightColor: Colors.white.withValues(alpha: 0.04),
        child: bounded,
      ),
    );
  }
}
