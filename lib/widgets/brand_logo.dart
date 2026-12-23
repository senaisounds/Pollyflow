import 'package:flutter/material.dart';
import '../theme/ambient_glass_mood.dart';
import '../theme/liquid_glass_tokens.dart';

class BrandLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const BrandLogo({
    super.key,
    this.size = 40.0,
    this.showText = true,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AmbientGlassMood>(
      valueListenable: AmbientGlass.notifier,
      builder: (context, mood, _) {
        final accent = mood.accent;
        final tint = mood.glassTint;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: Stack(
                children: [
                  Positioned(
                    top: size * 0.1,
                    left: 0,
                    child: Container(
                      width: size * 0.65,
                      height: size * 0.65,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            accent.withValues(alpha: 0.85),
                            accentDimBlend(accent).withValues(alpha: 0.65),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.4),
                            blurRadius: size * 0.3,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 0,
                    right: size * 0.05,
                    child: Container(
                      width: size * 0.55,
                      height: size * 0.55,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                          colors: [
                            tint.withValues(alpha: 0.85),
                            Colors.white.withValues(alpha: 0.45),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: tint.withValues(alpha: 0.35),
                            blurRadius: size * 0.2,
                            spreadRadius: -2,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: size * 0.05,
                    right: size * 0.15,
                    child: Container(
                      width: size * 0.45,
                      height: size * 0.45,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.92),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 0.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.45),
                            blurRadius: size * 0.15,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.auto_awesome,
                          size: size * 0.25,
                          color: accent,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (showText) ...[
              const SizedBox(width: 12),
              Text(
                'Bubble',
                style: TextStyle(
                  fontSize: size * 0.58,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                  color: Colors.white,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Color accentDimBlend(Color accent) =>
      Color.lerp(accent, LiquidGlassTokens.deepSlate, 0.35) ?? accent;
}
