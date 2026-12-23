import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';

class LiquidGlassNavDestination {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const LiquidGlassNavDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

/// Floating translucent glass navigation bar with specular top edge.
class LiquidGlassNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<LiquidGlassNavDestination> destinations;

  const LiquidGlassNavBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
  });

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + bottom * 0.35),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusXl),
        child: BackdropFilter(
          // Soften blur on web — BackdropFilter is especially costly there.
          filter: kIsWeb
              ? LiquidGlassTokens.blur
              : LiquidGlassTokens.blurStrong,
          child: Container(
            height: 68,
            decoration: BoxDecoration(
              borderRadius:
                  BorderRadius.circular(LiquidGlassTokens.radiusXl),
              gradient: LiquidGlassTokens.glassGradient(
                tint: const Color(0xFF8EC5FF),
              ),
              border: Border.all(
                color: LiquidGlassTokens.glassBorder,
                width: 1.1,
              ),
              boxShadow: LiquidGlassTokens.ambientDepth(
                glow: LiquidGlassTokens.accent,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 24,
                  right: 24,
                  child: Container(
                    height: 1.2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.55),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(destinations.length, (i) {
                    final d = destinations[i];
                    final selected = i == selectedIndex;
                    return Expanded(
                      child: InkWell(
                        onTap: () {
                          HapticService.selection();
                          onDestinationSelected(i);
                        },
                        borderRadius: BorderRadius.circular(24),
                        child: AnimatedContainer(
                          duration: LiquidGlassTokens.springDuration,
                          curve: LiquidGlassTokens.springCurve,
                          margin: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: selected
                                ? LiquidGlassTokens.accent
                                    .withValues(alpha: 0.18)
                                : Colors.transparent,
                            border: selected
                                ? Border.all(
                                    color: LiquidGlassTokens.accent
                                        .withValues(alpha: 0.35),
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selected ? d.selectedIcon : d.icon,
                                size: 22,
                                color: selected
                                    ? LiquidGlassTokens.accent
                                    : Colors.white54,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                d.label,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: selected
                                      ? Colors.white
                                      : Colors.white54,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
