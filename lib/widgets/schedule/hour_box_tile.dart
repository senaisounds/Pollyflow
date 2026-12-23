import 'package:flutter/material.dart';
import '../../models/time_block.dart';
import '../../theme/liquid_glass_tokens.dart';
import '../liquid_glass/liquid_glass_chip.dart';
import '../liquid_glass/liquid_glass_surface.dart';
import 'check_off_burst.dart';

/// Glass hour-box / micro-block tile for the DayView timeline.
class HourBoxTile extends StatelessWidget {
  final TimeBlock block;
  final double height;
  final Color color;
  final String? emoji;
  final bool isEditMode;
  final bool isDragging;
  final bool isActive;
  final bool isPast;
  final double dragTilt;
  final double dragLift;
  final bool isSettling;
  final VoidCallback? onTap;
  final VoidCallback? onToggleComplete;
  final VoidCallback? onDismissRollover;
  final GestureDragStartCallback? onVerticalDragStart;
  final GestureDragUpdateCallback? onVerticalDragUpdate;
  final GestureDragEndCallback? onVerticalDragEnd;

  const HourBoxTile({
    super.key,
    required this.block,
    required this.height,
    required this.color,
    this.emoji,
    this.isEditMode = false,
    this.isDragging = false,
    this.isActive = false,
    this.isPast = false,
    this.dragTilt = 0,
    this.dragLift = 0,
    this.isSettling = false,
    this.onTap,
    this.onToggleComplete,
    this.onDismissRollover,
    this.onVerticalDragStart,
    this.onVerticalDragUpdate,
    this.onVerticalDragEnd,
  });

  @override
  Widget build(BuildContext context) {
    final kindColor = block.kind.accent;
    final tint = Color.lerp(color, kindColor, 0.35) ?? color;
    final compact = height < 42;
    final lifted = isDragging || isSettling;

    Widget tile = Opacity(
      opacity: block.isCompleted
          ? 0.55
          : (isDragging ? 0.92 : (isPast && !block.isCompleted ? 0.72 : 1)),
      child: LiquidGlassSurface(
        borderRadius: BorderRadius.circular(
          block.isMicroBlock
              ? LiquidGlassTokens.radiusSm
              : LiquidGlassTokens.radiusMd,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 4 : 8,
        ),
        tint: tint,
        // Timeline tiles scroll — translucent glass without BackdropFilter.
        enableBlur: false,
        border: Border.all(
          color: isDragging
              ? Colors.white
              : isActive
                  ? LiquidGlassTokens.nowLine.withValues(alpha: 0.85)
                  : tint.withValues(alpha: 0.55),
          width: isDragging || isActive ? 1.8 : 1.1,
        ),
        shadows: lifted
            ? LiquidGlassTokens.peelShadow(glow: tint)
            : (isActive ? LiquidGlassTokens.ambientDepth(glow: tint) : null),
        child: SizedBox(
          height: (height - 2).clamp(18, 2400),
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (!block.kind.excludesRollover)
                      CheckOffBurst(
                        completed: block.isCompleted,
                        compact: compact,
                        color: LiquidGlassTokens.accent,
                        onToggle: onToggleComplete,
                      ),
                    if (!block.kind.excludesRollover)
                      const SizedBox(width: 2),
                    if (emoji != null)
                      Text(emoji!,
                          style: TextStyle(fontSize: compact ? 11 : 13)),
                    if (emoji != null) const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        block.title,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: compact ? 11 : 13,
                          decoration: block.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (compact && block.isCarriedOver)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(
                          Icons.redo_rounded,
                          size: 12,
                          color: LiquidGlassTokens.carriedPill,
                        ),
                      ),
                    if (isEditMode)
                      const Icon(Icons.drag_handle,
                          color: Colors.white38, size: 16),
                  ],
                ),
                if (!compact) ...[
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        _fmtRange(block),
                        style: TextStyle(
                          color: tint.withValues(alpha: 0.9),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      LiquidGlassChip(
                        label: block.kind.label,
                        color: kindColor,
                        icon: block.kind.icon,
                        selected: true,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                      ),
                      if (block.isCarriedOver)
                        LiquidGlassChip(
                          label: 'Carried over',
                          color: LiquidGlassTokens.carriedPill,
                          icon: Icons.redo_rounded,
                          selected: true,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                        ),
                      if (block.reflectionNote != null &&
                          block.reflectionNote!.trim().isNotEmpty)
                        const Icon(Icons.notes_rounded,
                            size: 12, color: Colors.white38),
                    ],
                  ),
                  if (block.isCarriedOver && onDismissRollover != null) ...[
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: onDismissRollover,
                      child: Text(
                        'Dismiss',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.45),
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );

    // Peel-and-snap: subtle tilt + lift while dragging; crisp settle after drop.
    tile = AnimatedScale(
      scale: isDragging ? 1.03 : (isSettling ? 1.015 : 1.0),
      duration: isSettling
          ? const Duration(milliseconds: 280)
          : const Duration(milliseconds: 140),
      curve: isSettling ? Curves.easeOutBack : Curves.easeOut,
      child: Transform.translate(
        offset: Offset(isDragging ? 4 : 0, -dragLift),
        child: Transform.rotate(
          angle: dragTilt,
          alignment: Alignment.center,
          child: tile,
        ),
      ),
    );

    return RepaintBoundary(
      child: GestureDetector(
        onVerticalDragStart: isEditMode ? onVerticalDragStart : null,
        onVerticalDragUpdate: isEditMode ? onVerticalDragUpdate : null,
        onVerticalDragEnd: isEditMode ? onVerticalDragEnd : null,
        onTap: isEditMode ? null : onTap,
        child: tile,
      ),
    );
  }

  String _fmtRange(TimeBlock b) {
    String t(DateTime dt) {
      final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '$h:${dt.minute.toString().padLeft(2, '0')} $ampm';
    }

    return '${t(b.startTime)} – ${t(b.endTime)}';
  }
}
