import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/models/time_block.dart';
import 'package:polyflow/models/time_block_kind.dart';
import 'package:polyflow/services/wind_down_summary.dart';

TimeBlock _box({
  required String id,
  required String title,
  required DateTime start,
  int minutes = 60,
  bool completed = false,
  TimeBlockKind kind = TimeBlockKind.deepWork,
  String? reflection,
  String? rolledFromId,
  bool dismissed = false,
}) {
  return TimeBlock(
    id: id,
    title: title,
    projectId: 'p1',
    startTime: start,
    endTime: start.add(Duration(minutes: minutes)),
    isCompleted: completed,
    kind: kind,
    reflectionNote: reflection,
    rolledFromId: rolledFromId,
    isDismissed: dismissed,
  );
}

void main() {
  final day = DateTime(2026, 3, 23, 9);

  group('WindDownSummary', () {
    test('empty day is calm and content-free', () {
      final summary = WindDownSummary.fromBlocks(const []);
      expect(summary.plannedCount, 0);
      expect(summary.hasContent, isFalse);
      expect(summary.headline, contains('quiet'));
    });

    test('ignores free/break scaffolding and dismissed boxes', () {
      final summary = WindDownSummary.fromBlocks([
        _box(
          id: '1',
          title: 'Deep',
          start: day,
          completed: true,
        ),
        _box(
          id: '2',
          title: 'Break',
          start: day.add(const Duration(hours: 1)),
          minutes: 15,
          kind: TimeBlockKind.breakBlock,
        ),
        _box(
          id: '3',
          title: 'Gone',
          start: day.add(const Duration(hours: 2)),
          dismissed: true,
        ),
      ]);

      expect(summary.plannedCount, 1);
      expect(summary.completedCount, 1);
      expect(summary.openCount, 0);
      expect(summary.completionRatio, 1);
    });

    test('counts carried-over without shame framing', () {
      final summary = WindDownSummary.fromBlocks([
        _box(
          id: 'a',
          title: 'Carry',
          start: day,
          rolledFromId: 'old',
        ),
        _box(
          id: 'b',
          title: 'Done',
          start: day.add(const Duration(hours: 2)),
          completed: true,
          reflection: 'Felt focused for 20 minutes',
        ),
      ]);

      expect(summary.carriedOverCount, 1);
      expect(summary.completedCount, 1);
      expect(summary.plannedCount, 2);
      expect(summary.reflectionBlocks, hasLength(1));
      expect(summary.supportingLine, contains('carried'));
      expect(summary.headline.toLowerCase(), isNot(contains('fail')));
      expect(summary.headline.toLowerCase(), isNot(contains('missed')));
    });

    test('micro blocks count as planned work', () {
      final summary = WindDownSummary.fromBlocks([
        _box(
          id: 'm',
          title: 'Quick win',
          start: day,
          minutes: 10,
          kind: TimeBlockKind.micro,
          completed: true,
        ),
      ]);
      expect(summary.plannedCount, 1);
      expect(summary.completedCount, 1);
    });
  });
}
