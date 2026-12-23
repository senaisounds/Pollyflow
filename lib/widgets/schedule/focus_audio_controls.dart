import 'package:flutter/material.dart';

import '../../services/focus_audio/focus_audio_controller.dart';
import '../../services/focus_audio/focus_soundscape.dart';
import '../../services/haptic_service.dart';
import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';
import 'focus_waveform.dart';

/// Compact one-tap Focus Audio toggle + mode selector for the Focus Bar.
class FocusAudioControls extends StatelessWidget {
  final FocusAudioController controller;
  final bool compact;

  const FocusAudioControls({
    super.key,
    required this.controller,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final accent = AmbientGlass.mood.accent;
        final playing = controller.isPlaying;
        final supported = controller.isSupported;

        return RepaintBoundary(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (playing) ...[
                FocusWaveform(
                  playing: true,
                  soundscape: controller.soundscape,
                  color: accent,
                  height: compact ? 16 : 20,
                  barCount: compact ? 5 : 7,
                ),
                const SizedBox(width: 6),
              ],
              _IconBubble(
                tooltip: supported
                    ? (playing ? 'Pause focus audio' : 'Play focus audio')
                    : 'Focus audio is available on Web',
                icon: playing
                    ? Icons.pause_rounded
                    : Icons.graphic_eq_rounded,
                color: playing ? accent : Colors.white54,
                onTap: () {
                  HapticService.selection();
                  if (!supported) {
                    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Focus soundscapes play in the web app',
                        ),
                        duration: Duration(seconds: 2),
                      ),
                    );
                    return;
                  }
                  controller.toggle();
                },
              ),
              const SizedBox(width: 2),
              PopupMenuButton<FocusSoundscape>(
                tooltip: 'Focus soundscape',
                padding: EdgeInsets.zero,
                offset: const Offset(0, 36),
                color: LiquidGlassTokens.mist,
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(LiquidGlassTokens.radiusMd),
                  side: BorderSide(
                    color: LiquidGlassTokens.glassBorder,
                  ),
                ),
                onSelected: (mode) {
                  HapticService.selection();
                  controller.setSoundscape(mode);
                  if (!controller.isPlaying && supported) {
                    controller.play(mode);
                  }
                },
                itemBuilder: (context) => [
                  for (final mode in FocusSoundscape.values)
                    PopupMenuItem(
                      value: mode,
                      child: Row(
                        children: [
                          Icon(
                            mode == controller.soundscape
                                ? Icons.check_rounded
                                : Icons.circle_outlined,
                            size: 16,
                            color: mode == controller.soundscape
                                ? accent
                                : Colors.white38,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            mode.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Text(
                    controller.soundscape.shortLabel,
                    style: TextStyle(
                      color: playing ? accent : Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IconBubble extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final String tooltip;

  const _IconBubble({
    required this.icon,
    required this.color,
    required this.onTap,
    required this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 20, color: color),
        ),
      ),
    );
  }
}
