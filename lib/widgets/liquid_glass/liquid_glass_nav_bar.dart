import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/ambient_glass_mood.dart';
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

/// Floating translucent glass navigation bar with specular top edge
/// and springy tactile bounce on selection.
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
                    tint: mood.glassTint,
                  ),
                  border: Border.all(
                    color: LiquidGlassTokens.glassBorder,
                    width: 1.1,
                  ),
                  boxShadow: LiquidGlassTokens.ambientDepth(
                    glow: mood.accent,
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
                              mood.specularHighlight.withValues(alpha: 0.7),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(destinations.length, (i) {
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
        tween: Tween(begin: 0.86, end: 1.06)
            .chain(CurveTween(curve: Curves.easeOutBack)),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.06, end: 1.0)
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
          return Transform.scale(
            scale: _scale.value,
            child: child,
          );
        },
        child: AnimatedContainer(
          duration: LiquidGlassTokens.springDuration,
          curve: LiquidGlassTokens.springCurve,
          margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color:
                selected ? accent.withValues(alpha: 0.18) : Colors.transparent,
            border: selected
                ? Border.all(color: accent.withValues(alpha: 0.35))
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                selected ? d.selectedIcon : d.icon,
                size: 22,
                color: selected ? accent : Colors.white54,
              ),
              const SizedBox(height: 2),
              Text(
                d.label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? Colors.white : Colors.white54,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
