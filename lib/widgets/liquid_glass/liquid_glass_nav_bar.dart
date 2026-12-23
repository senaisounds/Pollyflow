import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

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

/// Floating Liquid Glass capsule nav with a sliding refracting pill indicator.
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
    return ValueListenableBuilder<AmbientGlassMood>(
      valueListenable: AmbientGlass.notifier,
      builder: (context, mood, _) {
        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 10 + bottom * 0.35),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusXl),
            child: BackdropFilter(
              filter: kIsWeb
                  ? LiquidGlassTokens.blur
                  : LiquidGlassTokens.blurStrong,
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                  borderRadius:
                      BorderRadius.circular(LiquidGlassTokens.radiusXl),
                  gradient: LiquidGlassTokens.glassGradient(
                    tint: mood.glassTint,
                  ),
                  border: Border.all(
                    color: LiquidGlassTokens.glassBorder,
                    width: 1.15,
                  ),
                  boxShadow: LiquidGlassTokens.ambientDepth(
                    glow: mood.accent,
                  ),
                ),
                child: Stack(
                  children: [
                    // Chromatic rim wash
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              LiquidGlassTokens.radiusXl,
                            ),
                            gradient: LiquidGlassTokens.chromaticEdge(
                              tint: mood.accent,
                            ),
                            backgroundBlendMode: BlendMode.softLight,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 1,
                      left: 28,
                      right: 28,
                      child: Container(
                        height: 1.2,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              mood.specularHighlight.withValues(alpha: 0.75),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final count = destinations.length;
                        final segW = constraints.maxWidth / count;
                        return Stack(
                          children: [
                            // Sliding refracting glass pill
                            AnimatedPositioned(
                              duration: LiquidGlassTokens.lensTravelDuration,
                              curve: LiquidGlassTokens.lensTravelCurve,
                              left: selectedIndex * segW + 6,
                              top: 8,
                              bottom: 8,
                              width: segW - 12,
                              child: LiquidGlassSurface(
                                enableBlur: false,
                                showChromatic: true,
                                highlightBias: 0.4,
                                borderRadius: BorderRadius.circular(22),
                                padding: EdgeInsets.zero,
                                tint: mood.accent,
                                border: Border.all(
                                  color: mood.accent.withValues(alpha: 0.4),
                                ),
                                shadows: [
                                  BoxShadow(
                                    color: mood.accent.withValues(alpha: 0.28),
                                    blurRadius: 16,
                                    spreadRadius: -2,
                                  ),
                                ],
                                child: const SizedBox.expand(),
                              ),
                            ),
                            Row(
                              children: List.generate(count, (i) {
                                return Expanded(
                                  child: _NavItem(
                                    destination: destinations[i],
                                    selected: i == selectedIndex,
                                    accent: mood.accent,
                                    onTap: () {
                                      HapticService.selection();
                                      onDestinationSelected(i);
                                    },
                                  ),
                                );
                              }),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem extends StatefulWidget {
  final LiquidGlassNavDestination destination;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const _NavItem({
    required this.destination,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _bounce = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.86)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.86, end: 1.08)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.08, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 30,
      ),
    ]).animate(_bounce);
  }

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  void _handleTap() {
    _bounce.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    final selected = widget.selected;
    final accent = widget.accent;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scale,
        builder: (context, child) {
          return Transform.scale(scale: _scale.value, child: child);
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? d.selectedIcon : d.icon,
              size: 22,
              color: selected ? accent : Colors.white54,
            ),
            const SizedBox(height: 3),
            Text(
              d.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : Colors.white54,
                letterSpacing: 0.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
