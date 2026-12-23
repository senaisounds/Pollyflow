import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Liquid Glass on/off switch — knob swells into a clear lens while traveling.
class LiquidGlassSwitch extends StatefulWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;

  const LiquidGlassSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.activeColor,
  });

  @override
  State<LiquidGlassSwitch> createState() => _LiquidGlassSwitchState();
}

class _LiquidGlassSwitchState extends State<LiquidGlassSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: LiquidGlassTokens.lensTravelDuration,
      value: widget.value ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(covariant LiquidGlassSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      if (widget.value) {
        _ctrl.animateTo(1, curve: LiquidGlassTokens.lensTravelCurve);
      } else {
        _ctrl.animateTo(0, curve: Curves.easeOutCubic);
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.activeColor ?? LiquidGlassTokens.accent;
    final enabled = widget.onChanged != null;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: GestureDetector(
        onTap: enabled
            ? () {
                HapticService.selection();
                widget.onChanged!(!widget.value);
              }
            : null,
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, _) {
            final t = Curves.easeOutCubic.transform(_ctrl.value);
            final travel = Curves.easeOutBack.transform(_ctrl.value.clamp(0.0, 1.0));
            // Knob swells mid-travel like bilalgursen Switch (flip).
            final swell = 1.0 + 0.22 * (1 - (2 * t - 1).abs());
            return SizedBox(
              width: 52,
              height: 32,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  LiquidGlassSurface(
                    enableBlur: false,
                    showChromatic: true,
                    borderRadius: BorderRadius.circular(999),
                    padding: EdgeInsets.zero,
                    tint: Color.lerp(Colors.white, accent, t * 0.85),
                    border: Border.all(
                      color: Color.lerp(
                            LiquidGlassTokens.glassBorderSoft,
                            accent.withValues(alpha: 0.7),
                            t,
                          ) ??
                          LiquidGlassTokens.glassBorder,
                    ),
                    shadows: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.18 * t),
                        blurRadius: 12,
                        spreadRadius: -2,
                      ),
                    ],
                    child: const SizedBox(width: 52, height: 32),
                  ),
                  Positioned(
                    left: 3 + travel * 20,
                    child: Transform.scale(
                      scale: swell,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(-0.35, -0.4),
                            colors: [
                              Colors.white.withValues(alpha: 0.95),
                              Colors.white.withValues(alpha: 0.72),
                              accent.withValues(alpha: 0.25 + t * 0.2),
                            ],
                            stops: const [0.0, 0.45, 1.0],
                          ),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.65),
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.28),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
