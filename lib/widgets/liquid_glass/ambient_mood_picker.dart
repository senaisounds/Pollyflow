import 'package:flutter/material.dart';

import '../../services/haptic_service.dart';
import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'liquid_glass_surface.dart';

/// Compact Ambient Glass Mood grid for Settings / chrome.
class AmbientMoodPicker extends StatelessWidget {
  final AmbientGlassMoodId selectedId;
  final ValueChanged<AmbientGlassMood> onSelected;

  const AmbientMoodPicker({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final mood in AmbientGlassMood.all) ...[
          _MoodTile(
            mood: mood,
            selected: mood.id == selectedId,
            onTap: () {
              HapticService.selection();
              onSelected(mood);
            },
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MoodTile extends StatelessWidget {
  final AmbientGlassMood mood;
  final bool selected;
  final VoidCallback onTap;

  const _MoodTile({
    required this.mood,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LiquidGlassSurface(
      enableBlur: false,
      tint: mood.accent,
      borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusMd),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: Border.all(
        color: selected
            ? mood.accent.withValues(alpha: 0.85)
            : LiquidGlassTokens.glassBorderSoft,
        width: selected ? 1.6 : 1,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  mood.accent.withValues(alpha: 0.9),
                  mood.backdropTop,
                ],
              ),
              border: Border.all(
                color: mood.specularHighlight,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mood.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  mood.blurb,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? mood.accent : Colors.white38,
            size: 20,
          ),
        ],
      ),
    );
  }
}
