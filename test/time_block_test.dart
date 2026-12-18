import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/models/time_block.dart';
import 'package:polyflow/models/time_block_kind.dart';

void main() {
  group('TimeBlock ADHD hour boxes', () {
    test('micro blocks detected by kind and duration', () {
      final micro = TimeBlock(
        id: '1',
        title: 'Send reach-out',
        projectId: 'p',
        startTime: DateTime(2026, 3, 18, 10),
        endTime: DateTime(2026, 3, 18, 10, 10),
        kind: TimeBlockKind.micro,
      );
      expect(micro.isMicroBlock, isTrue);
      expect(micro.shouldConsiderForRollover, isTrue);
    });

    test('free and break exclude rollover', () {
      final free = TimeBlock(
        id: '2',
        title: 'Free',
        projectId: 'p',
        startTime: DateTime(2026, 3, 18, 12),
        endTime: DateTime(2026, 3, 18, 12, 30),
        kind: TimeBlockKind.free,
      );
      final br = free.copyWith(
        id: '3',
        title: 'Break',
        kind: TimeBlockKind.breakBlock,
      );
      expect(free.shouldConsiderForRollover, isFalse);
      expect(br.shouldConsiderForRollover, isFalse);
      expect(free.kind.excludesRollover, isTrue);
    });

    test('completed / dismissed / already rolled skip rollover', () {
      final base = TimeBlock(
        id: '4',
        title: 'Deep work',
        projectId: 'p',
        startTime: DateTime(2026, 3, 18, 9),
        endTime: DateTime(2026, 3, 18, 10),
        kind: TimeBlockKind.deepWork,
      );
      expect(base.copyWith(isCompleted: true).shouldConsiderForRollover, isFalse);
      expect(base.copyWith(isDismissed: true).shouldConsiderForRollover, isFalse);
      expect(base.copyWith(hasRolledOver: true).shouldConsiderForRollover, isFalse);
    });

    test('contains moment and carried lineage', () {
      final block = TimeBlock(
        id: '5',
        title: 'Concept',
        projectId: 'p',
        startTime: DateTime(2026, 3, 18, 10),
        endTime: DateTime(2026, 3, 18, 11),
        kind: TimeBlockKind.concept,
        rolledFromId: 'old',
      );
      expect(block.contains(DateTime(2026, 3, 18, 10, 30)), isTrue);
      expect(block.contains(DateTime(2026, 3, 18, 11)), isFalse);
      expect(block.isCarriedOver, isTrue);
    });

    test('json round-trip preserves new fields', () {
      final original = TimeBlock(
        id: '6',
        title: 'Gym',
        projectId: 'p',
        startTime: DateTime(2026, 3, 18, 17),
        endTime: DateTime(2026, 3, 18, 17, 45),
        kind: TimeBlockKind.health,
        reflectionNote: 'Felt good',
        rolledFromId: 'src',
        hasRolledOver: false,
      );
      final restored = TimeBlock.fromJson(original.toJson());
      expect(restored.kind, TimeBlockKind.health);
      expect(restored.reflectionNote, 'Felt good');
      expect(restored.rolledFromId, 'src');
      expect(restored.durationMinutes, 45);
    });
  });

  group('TimeBlockKind defaults', () {
    test('micro default is a quick win window', () {
      expect(TimeBlockKind.micro.defaultMinutes, lessThanOrEqualTo(15));
      expect(TimeBlockKind.deepWork.defaultMinutes, 60);
    });
  });
}
