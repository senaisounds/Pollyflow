import 'package:flutter/material.dart';
import '../../models/time_block.dart';
import '../../services/focus_audio/focus_audio_controller.dart';
import '../../theme/liquid_glass_tokens.dart';
import '../liquid_glass/liquid_glass_surface.dart';
import '../liquid_glass/liquid_glass_button.dart';
import 'focus_audio_controls.dart';

/// Sticky focus bar: current box, remaining minutes, jump-to-now, focus audio.
class ActiveBoxFocusBar extends StatelessWidget {
  final TimeBlock? activeBlock;
  final DateTime now;
  final Color? projectColor;
  final String? projectEmoji;
  final VoidCallback onJumpToNow;
  final VoidCallback? onComplete;
  final VoidCallback? onOpen;
  final FocusAudioController? audioController;
  final bool showAudioWhenIdle;

  const ActiveBoxFocusBar({
    super.key,
    required this.activeBlock,
    required this.now,
    required this.onJumpToNow,
    this.projectColor,
    this.projectEmoji,
    this.onComplete,
    this.onOpen,
    this.audioController,
    this.showAudioWhenIdle = true,
  });

  @override
  Widget build(BuildContext context) {
    final block = activeBlock;
    final remaining =
        block?.endTime.difference(now).inMinutes.clamp(0, 24 * 60);
    final audio = audioController;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: LiquidGlassSurface(
        borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusMd),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        tint: projectColor ?? LiquidGlassTokens.accent,
        // Single sticky bar — real blur is fine and reads as premium glass.
        enableBlur: true,
        onTap: onOpen,
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: (projectColor ?? LiquidGlassTokens.accent)
                    .withValues(alpha: 0.22),
                border: Border.all(
                  color: (projectColor ?? LiquidGlassTokens.accent)
                      .withValues(alpha: 0.45),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                projectEmoji ?? (block?.kind.icon != null ? '⏱' : '·'),
                style: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    block == null ? 'No active box' : block.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    block == null
                        ? 'Jump to now when you are ready'
                        : remaining == 0
                            ? 'Ending now · ${block.kind.label}'
                            : '$remaining min left · ${block.kind.label}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (audio != null && (block != null || showAudioWhenIdle)) ...[
              FocusAudioControls(controller: audio, compact: true),
              const SizedBox(width: 2),
            ],
            if (block != null && onComplete != null) ...[
              IconButton(
                tooltip: 'Mark done',
                onPressed: onComplete,
                icon: Icon(
                  Icons.check_circle_outline_rounded,
                  color: LiquidGlassTokens.accent,
                  size: 22,
                ),
              ),
            ],
            LiquidGlassButton(
              label: 'Now',
              icon: Icons.my_location_rounded,
              style: LiquidGlassButtonStyle.glass,
              onPressed: onJumpToNow,
            ),
          ],
        ),
      ),
    );
  }
}
