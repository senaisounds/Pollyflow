import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Segmented control whose selection travels as a refracting glass lens.
class LiquidGlassSegmented<T> extends StatelessWidget {
  final List<T> values;
  final T selected;
  final ValueChanged<T> onSelected;
  final String Function(T) labelOf;
  final IconData Function(T)? iconOf;

  const LiquidGlassSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
    required this.labelOf,
    this.iconOf,
  });

  @override
  Widget build(BuildContext context) {
    final index = values.indexOf(selected).clamp(0, values.length - 1);

    return LiquidGlassSurface(
      enableBlur: true,
      strong: false,
      blurSigma: 14,
      borderRadius: BorderRadius.circular(999),
      padding: const EdgeInsets.all(4),
      tint: LiquidGlassTokens.glassTint,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final count = values.length;
          final segW = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: LiquidGlassTokens.lensTravelDuration,
                curve: LiquidGlassTokens.lensTravelCurve,
                left: index * segW,
                top: 0,
                bottom: 0,
                width: segW,
                child: LiquidGlassSurface(
                  enableBlur: false,
                  showChromatic: true,
                  highlightBias: 0.35,
                  borderRadius: BorderRadius.circular(999),
                  padding: EdgeInsets.zero,
                  tint: LiquidGlassTokens.accent,
                  border: Border.all(
                    color: LiquidGlassTokens.accent.withValues(alpha: 0.45),
                  ),
                  shadows: LiquidGlassTokens.ambientDepth(
                    glow: LiquidGlassTokens.accent,
                  ),
                  child: const SizedBox.expand(),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticService.selection();
                          onSelected(values[i]);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (iconOf != null) ...[
                                Icon(
                                  iconOf!(values[i]),
                                  size: 14,
                                  color: i == index
                                      ? LiquidGlassTokens.accent
                                      : Colors.white54,
                                ),
                                const SizedBox(width: 6),
                              ],
                              Flexible(
                                child: Text(
                                  labelOf(values[i]),
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: i == index
                                        ? Colors.white
                                        : Colors.white60,
                                    fontWeight: i == index
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 12,
                                    letterSpacing: -0.1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
