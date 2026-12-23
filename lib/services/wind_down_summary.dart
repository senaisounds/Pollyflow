import '../models/time_block.dart';

/// Guilt-free end-of-day recap — pure logic for UI + tests.
class WindDownSummary {
  final int plannedCount;
  final int completedCount;
  final int carriedOverCount;
  final int openCount;
  final List<TimeBlock> reflectionBlocks;
  final List<TimeBlock> completedBlocks;
  final List<TimeBlock> carriedBlocks;

  const WindDownSummary({
    required this.plannedCount,
    required this.completedCount,
    required this.carriedOverCount,
    required this.openCount,
    required this.reflectionBlocks,
    required this.completedBlocks,
    required this.carriedBlocks,
  });

  double get completionRatio =>
      plannedCount == 0 ? 0 : completedCount / plannedCount;

  /// Soft, shame-free headline for the strip.
  String get headline {
    if (plannedCount == 0) return 'A quiet day — space is still progress';
    if (completedCount == 0 && carriedOverCount > 0) {
      return 'Nothing lost — $carriedOverCount rolled forward kindly';
    }
    if (completedCount == plannedCount) {
      return 'You closed the loop on $completedCount boxes';
    }
    if (completedCount > 0) {
      return '$completedCount of $plannedCount boxed · the rest can wait';
    }
    return 'Today is still open — carry what matters';
  }

  String get supportingLine {
    if (plannedCount == 0) {
      return 'No boxes planned. A soft landing is enough.';
    }
    final parts = <String>[];
    if (completedCount > 0) {
      parts.add('$completedCount done');
    }
    if (carriedOverCount > 0) {
      parts.add('$carriedOverCount carried over');
    }
    if (openCount > 0) {
      parts.add('$openCount still open');
    }
    if (reflectionBlocks.isNotEmpty) {
      parts.add('${reflectionBlocks.length} notes');
    }
    return parts.isEmpty ? 'Gentle close-out when you are ready' : parts.join(' · ');
  }

  bool get hasContent =>
      plannedCount > 0 ||
      reflectionBlocks.isNotEmpty ||
      carriedOverCount > 0;

  /// Build a day summary from visible schedule blocks (not dismissed).
  static WindDownSummary fromBlocks(Iterable<TimeBlock> dayBlocks) {
    final blocks = dayBlocks.where((b) => !b.isDismissed).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    // Free/break are scaffolding — don't count against "planned" pressure.
    final planned = blocks.where((b) => !b.kind.excludesRollover).toList();
    final completed = planned.where((b) => b.isCompleted).toList();
    final carried = blocks.where((b) => b.isCarriedOver).toList();
    final open = planned.where((b) => !b.isCompleted).toList();
    final reflections = blocks
        .where((b) =>
            b.reflectionNote != null && b.reflectionNote!.trim().isNotEmpty)
        .toList();

    return WindDownSummary(
      plannedCount: planned.length,
      completedCount: completed.length,
      carriedOverCount: carried.length,
      openCount: open.length,
      reflectionBlocks: reflections,
      completedBlocks: completed,
      carriedBlocks: carried,
    );
  }
}
