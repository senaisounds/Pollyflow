import 'package:flutter/material.dart';

import '../../models/time_block.dart';
import '../../services/haptic_service.dart';
import '../../services/wind_down_summary.dart';
import '../../theme/ambient_glass_mood.dart';
import '../../theme/liquid_glass_tokens.dart';
import '../liquid_glass/liquid_glass_button.dart';
import '../liquid_glass/liquid_glass_chip.dart';
import '../liquid_glass/liquid_glass_surface.dart';

/// Calm ADHD-friendly end-of-day wind-down strip + expandable sheet.
class WindDownStrip extends StatelessWidget {
  final WindDownSummary summary;
  final VoidCallback onOpen;
  final bool isToday;

  const WindDownStrip({
    super.key,
    required this.summary,
    required this.onOpen,
    this.isToday = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = AmbientGlass.mood.accent;
    if (!summary.hasContent && !isToday) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: LiquidGlassSurface(
        enableBlur: false,
        borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusMd),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        tint: accent,
        onTap: () {
          HapticService.selection();
          onOpen();
        },
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: accent.withValues(alpha: 0.18),
                border: Border.all(color: accent.withValues(alpha: 0.4)),
              ),
              alignment: Alignment.center,
              child: Icon(Icons.nightlight_round, color: accent, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isToday ? 'Wind down' : 'Day recap',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    summary.supportingLine,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.55),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            _MiniProgress(
              ratio: summary.completionRatio,
              color: accent,
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.expand_less_rounded,
              color: Colors.white.withValues(alpha: 0.45),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProgress extends StatelessWidget {
  final double ratio;
  final Color color;

  const _MiniProgress({required this.ratio, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: ratio.clamp(0.0, 1.0),
            strokeWidth: 3,
            backgroundColor: Colors.white12,
            color: color,
          ),
          Text(
            '${(ratio * 100).round()}',
            style: TextStyle(
              color: color,
              fontSize: 9,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showWindDownSheet({
  required BuildContext context,
  required WindDownSummary summary,
  required Future<void> Function(String note)? onCloseOut,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (context) => _WindDownSheet(
      summary: summary,
      onCloseOut: onCloseOut,
    ),
  );
}

class _WindDownSheet extends StatefulWidget {
  final WindDownSummary summary;
  final Future<void> Function(String note)? onCloseOut;

  const _WindDownSheet({
    required this.summary,
    this.onCloseOut,
  });

  @override
  State<_WindDownSheet> createState() => _WindDownSheetState();
}

class _WindDownSheetState extends State<_WindDownSheet> {
  final _noteController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final accent = AmbientGlass.mood.accent;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 16),
        child: Material(
          color: Colors.transparent,
          child: LiquidGlassSurface(
            enableBlur: true,
            strong: true,
            borderRadius: BorderRadius.circular(LiquidGlassTokens.radiusLg),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
            tint: accent,
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      summary.headline,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'No shame metrics — just a soft map of today.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.5),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        LiquidGlassChip(
                          label: '${summary.completedCount} done',
                          color: accent,
                          icon: Icons.check_circle_outline,
                          selected: true,
                        ),
                        LiquidGlassChip(
                          label: '${summary.plannedCount} planned',
                          color: Colors.white70,
                          icon: Icons.view_day_outlined,
                          selected: true,
                        ),
                        LiquidGlassChip(
                          label: '${summary.carriedOverCount} carried',
                          color: LiquidGlassTokens.carriedPill,
                          icon: Icons.redo_rounded,
                          selected: true,
                        ),
                        LiquidGlassChip(
                          label: '${summary.openCount} open',
                          color: Colors.white54,
                          icon: Icons.timelapse_rounded,
                          selected: true,
                        ),
                      ],
                    ),
                    if (summary.carriedBlocks.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Rolled forward kindly',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...summary.carriedBlocks.take(6).map(
                            (b) => _TimelineRow(
                              title: b.title,
                              subtitle: 'Carried over · ${_fmt(b.startTime)}',
                              icon: Icons.redo_rounded,
                              color: LiquidGlassTokens.carriedPill,
                            ),
                          ),
                    ],
                    if (summary.reflectionBlocks.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(
                        'Reflection notes',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...summary.reflectionBlocks.map(
                        (b) => _TimelineRow(
                          title: b.title,
                          subtitle: b.reflectionNote!.trim(),
                          icon: Icons.notes_rounded,
                          color: accent,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      'Close out today',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _noteController,
                      maxLines: 3,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText:
                            'What felt good? What can wait until tomorrow?',
                        hintStyle: TextStyle(
                          color: Colors.white.withValues(alpha: 0.35),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: LiquidGlassTokens.glassBorderSoft,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: LiquidGlassTokens.glassBorderSoft,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: accent),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    LiquidGlassButton(
                      label: _saving ? 'Saving…' : 'Close out today',
                      icon: Icons.spa_rounded,
                      expand: true,
                      onPressed: _saving || widget.onCloseOut == null
                          ? null
                          : () async {
                              setState(() => _saving = true);
                              HapticService.success();
                              await widget.onCloseOut!(
                                _noteController.text.trim(),
                              );
                              if (context.mounted) Navigator.pop(context);
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _fmt(DateTime dt) {
    final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:${dt.minute.toString().padLeft(2, '0')} $ampm';
  }
}

class _TimelineRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _TimelineRow({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Helper used by tests / screen to build summary from day's blocks.
WindDownSummary windDownForBlocks(Iterable<TimeBlock> blocks) =>
    WindDownSummary.fromBlocks(blocks);
