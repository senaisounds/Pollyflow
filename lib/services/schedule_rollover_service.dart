import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/time_block.dart';
import 'hive_service.dart';

/// Automatically carries unfinished hour boxes into the next open slot.
///
/// Rules:
/// - Only unfinished, non-dismissed, non-Free/Break blocks whose end has passed
/// - Each source box rolls over at most once (`hasRolledOver` + lineage check)
/// - Carried copies (`rolledFromId != null`) never re-roll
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

    for (final snapshot in candidates) {
      // Re-read latest so we don't clobber a completion/edit mid-pass.
      final live = _hive.timeBlocksBox.get(snapshot.id);
      if (live == null || !live.shouldConsiderForRollover) continue;
      if (!live.endTime.isBefore(moment)) continue;
      if (rolledIds.contains(live.id)) continue;

      final duration = live.duration;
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
        title: live.title,
        projectId: live.projectId,
        todoId: live.todoId,
        startTime: slot,
        endTime: slot.add(duration),
        kind: live.kind,
        reflectionNote: live.reflectionNote,
        rolledFromId: live.id,
        // Carried copies must not roll again if missed a second time.
        hasRolledOver: true,
      );

      // Final race check: if the user finished the source while we computed
      // the slot, do not leave an orphan carried copy on the schedule.
      final sourceBeforeWrite = _hive.timeBlocksBox.get(live.id) ?? live;
      if (!sourceBeforeWrite.shouldConsiderForRollover ||
          sourceBeforeWrite.isCompleted ||
          sourceBeforeWrite.isDismissed) {
        continue;
      }

      await _hive.updateTimeBlock(rolled);

      final sourceLatest = _hive.timeBlocksBox.get(live.id) ?? live;
      if (sourceLatest.isCompleted || sourceLatest.isDismissed) {
        await _hive.deleteTimeBlock(rolled.id);
        continue;
      }

      await _hive.updateTimeBlock(
        sourceLatest.copyWith(hasRolledOver: true),
      );

      occupied.add(_Interval(rolled.startTime, rolled.endTime));
      rolledIds.add(live.id);
      created.add(rolled);
      debugPrint(
        'Rolled over "${live.title}" → ${_fmt(rolled.startTime)}',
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
