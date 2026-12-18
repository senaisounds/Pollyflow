import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/time_block.dart';
import 'hive_service.dart';

/// Automatically carries unfinished hour boxes into the next open slot.
///
/// Rules:
/// - Only unfinished, non-dismissed, non-Free/Break blocks whose end has passed
/// - Each source box rolls over at most once (`hasRolledOver` + lineage check)
/// - Prefer later today; otherwise tomorrow at preferred start hour
class ScheduleRolloverService {
  ScheduleRolloverService(this._hive);

  final HiveService _hive;
  static const _uuid = Uuid();

  /// Process all overdue boxes. Returns newly created rollover blocks.
  Future<List<TimeBlock>> processOverdue({DateTime? now}) async {
    final moment = now ?? DateTime.now();
    final all = _hive.timeBlocksBox.values.toList();
    final rolledIds = all
        .where((b) => b.rolledFromId != null)
        .map((b) => b.rolledFromId!)
        .toSet();

    final candidates = all.where((b) {
      if (!b.shouldConsiderForRollover) return false;
      if (!b.endTime.isBefore(moment)) return false;
      if (rolledIds.contains(b.id)) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.endTime.compareTo(b.endTime));

    if (candidates.isEmpty) return const [];

    final created = <TimeBlock>[];
    // Working set of occupied intervals (existing + newly placed)
    final occupied = all
        .where((b) => !b.isDismissed)
        .map((b) => _Interval(b.startTime, b.endTime))
        .toList();

    final preferredStart = _hive.settings.magicScheduleStartTime;

    for (final source in candidates) {
      final duration = source.duration;
      if (duration.inMinutes <= 0) continue;

      final slot = _findOpenSlot(
        after: moment,
        duration: duration,
        occupied: occupied,
        preferredStartHour: preferredStart,
      );
      if (slot == null) continue;

      final rolled = TimeBlock(
        id: _uuid.v4(),
        title: source.title,
        projectId: source.projectId,
        todoId: source.todoId,
        startTime: slot,
        endTime: slot.add(duration),
        kind: source.kind,
        reflectionNote: source.reflectionNote,
        rolledFromId: source.id,
      );

      await _hive.updateTimeBlock(rolled);
      await _hive.updateTimeBlock(source.copyWith(hasRolledOver: true));

      occupied.add(_Interval(rolled.startTime, rolled.endTime));
      created.add(rolled);
      debugPrint(
        'Rolled over "${source.title}" → ${_fmt(rolled.startTime)}',
      );
    }

    return created;
  }

  DateTime? _findOpenSlot({
    required DateTime after,
    required Duration duration,
    required List<_Interval> occupied,
    required int preferredStartHour,
  }) {
    // Search remainder of today, then tomorrow morning.
    for (final dayOffset in [0, 1]) {
      final day = DateTime(after.year, after.month, after.day)
          .add(Duration(days: dayOffset));
      DateTime cursor;
      if (dayOffset == 0) {
        // Snap to next 5-minute mark from now
        final snappedMinute = ((after.minute / 5).ceil() * 5);
        cursor = DateTime(
          after.year,
          after.month,
          after.day,
          after.hour,
          0,
        ).add(Duration(minutes: snappedMinute));
        if (cursor.isBefore(after)) {
          cursor = cursor.add(const Duration(minutes: 5));
        }
      } else {
        cursor = DateTime(day.year, day.month, day.day, preferredStartHour);
      }

      final dayEnd = DateTime(day.year, day.month, day.day, 23, 55);
      while (cursor.add(duration).isBefore(dayEnd) ||
          cursor.add(duration).isAtSameMomentAs(dayEnd)) {
        final end = cursor.add(duration);
        final overlaps = occupied.any((o) => o.overlaps(cursor, end));
        if (!overlaps) return cursor;
        cursor = cursor.add(const Duration(minutes: 5));
      }
    }
    return null;
  }

  String _fmt(DateTime dt) =>
      '${dt.month}/${dt.day} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
}

class _Interval {
  final DateTime start;
  final DateTime end;
  _Interval(this.start, this.end);

  bool overlaps(DateTime a, DateTime b) => a.isBefore(end) && b.isAfter(start);
}
