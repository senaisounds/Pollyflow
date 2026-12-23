import 'package:flutter/material.dart';
import '../../services/haptic_service.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Liquid Glass range slider — thumb opens into a wide lens while held.
class LiquidGlassSlider extends StatefulWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final double min;
  final double max;
  final int? divisions;
  final String? label;
  final Color? accent;

  const LiquidGlassSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.label,
    this.accent,
  });

  @override
  State<LiquidGlassSlider> createState() => _LiquidGlassSliderState();
}

class _LiquidGlassSliderState extends State<LiquidGlassSlider> {
  bool _held = false;

  double get _t {
    final span = widget.max - widget.min;
    if (span <= 0) return 0;
    return ((widget.value - widget.min) / span).clamp(0.0, 1.0);
  }

  void _setFromLocal(double dx, double width) {
    if (widget.onChanged == null || width <= 0) return;
    var t = (dx / width).clamp(0.0, 1.0);
    var next = widget.min + t * (widget.max - widget.min);
    if (widget.divisions != null && widget.divisions! > 0) {
      final step = (widget.max - widget.min) / widget.divisions!;
      next = ((next - widget.min) / step).round() * step + widget.min;
    }
    widget.onChanged!(next.clamp(widget.min, widget.max));
  }

  @override
  Widget build(BuildContext context) {
    final accent = widget.accent ?? LiquidGlassTokens.accent;
    final enabled = widget.onChanged != null;

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final thumbW = _held ? 36.0 : 22.0;
          final left = _t * (w - thumbW);

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: enabled
                ? (d) {
                    HapticService.selection();
                    setState(() => _held = true);
                    _setFromLocal(d.localPosition.dx, w);
                  }
                : null,
            onHorizontalDragUpdate: enabled
                ? (d) => _setFromLocal(d.localPosition.dx, w)
                : null,
            onHorizontalDragEnd: enabled
                ? (_) {
                    setState(() => _held = false);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            onTapDown: enabled
                ? (d) {
                    HapticService.selection();
                    _setFromLocal(d.localPosition.dx, w);
                    widget.onChangeEnd?.call(widget.value);
                  }
                : null,
            child: SizedBox(
              height: 44,
              child: Stack(
                alignment: Alignment.centerLeft,
                children: [
                  // Track
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(99),
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                  ),
                  // Filled track
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: left + thumbW / 2,
                      height: 6,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(99),
                        gradient: LinearGradient(
                          colors: [
                            accent.withValues(alpha: 0.85),
                            accent.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Glass thumb / lens
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 120),
                    curve: Curves.easeOut,
                    left: left,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutBack,
                      width: thumbW,
                      height: _held ? 28 : 22,
                      child: LiquidGlassSurface(
                        enableBlur: false,
                        showChromatic: true,
                        highlightBias: _held ? 0.7 : 0.2,
                        borderRadius: BorderRadius.circular(999),
                        padding: EdgeInsets.zero,
                        tint: accent,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.55),
                          width: 1.1,
                        ),
                        shadows: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.35),
                            blurRadius: _held ? 16 : 10,
                            spreadRadius: -1,
                          ),
                        ],
                        child: Center(
                          child: widget.label != null && _held
                              ? Text(
                                  widget.label!,
                                  style: LiquidGlassTokens.monoTime(
                                    color: Colors.white,
                                    size: 10,
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
