import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:polyflow/models/app_settings.dart';
import 'package:polyflow/models/daily_template.dart';
import 'package:polyflow/models/time_block.dart';
import 'package:polyflow/models/time_block_kind.dart';
import 'package:polyflow/services/hive_service.dart';
import 'package:polyflow/services/schedule_rollover_service.dart';
import 'dart:io';

void main() {
  late Directory tempDir;
  late HiveService hive;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('polyflow_rollover_');
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(8)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(TimeBlockAdapter());
    }
    if (!Hive.isAdapterRegistered(13)) {
      Hive.registerAdapter(TimeBlockKindAdapter());
    }
    if (!Hive.isAdapterRegistered(14)) {
      Hive.registerAdapter(TemplateSlotAdapter());
    }
    if (!Hive.isAdapterRegistered(15)) {
      Hive.registerAdapter(DailyTemplateAdapter());
    }

    await Hive.openBox<TimeBlock>('time_blocks');
    await Hive.openBox<AppSettings>('settings');
    await Hive.openBox<DailyTemplate>('daily_templates');

    hive = HiveService();
    await hive.settingsBox.put('app_settings', AppSettings());
  });

  tearDown(() async {
    await Hive.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('rolls unfinished overdue box into next open slot once', () async {
    final now = DateTime(2026, 3, 18, 12, 0);
    final overdue = TimeBlock(
      id: 'src',
      title: 'Deep work',
      projectId: 'p1',
      startTime: DateTime(2026, 3, 18, 9),
      endTime: DateTime(2026, 3, 18, 10),
      kind: TimeBlockKind.deepWork,
    );
    await hive.updateTimeBlock(overdue);

    final created =
        await ScheduleRolloverService(hive).processOverdue(now: now);

    expect(created, hasLength(1));
    expect(created.first.rolledFromId, 'src');
    expect(created.first.title, 'Deep work');
    expect(created.first.startTime.isAfter(now) ||
        created.first.startTime.isAtSameMomentAs(now), isTrue);

    final source = hive.timeBlocksBox.get('src')!;
    expect(source.hasRolledOver, isTrue);

    // Second pass must not duplicate
    final again =
        await ScheduleRolloverService(hive).processOverdue(now: now);
    expect(again, isEmpty);
  });

  test('does not roll free or break blocks', () async {
    final now = DateTime(2026, 3, 18, 12);
    await hive.updateTimeBlock(
      TimeBlock(
        id: 'free',
        title: 'Free',
        projectId: 'p1',
        startTime: DateTime(2026, 3, 18, 9),
        endTime: DateTime(2026, 3, 18, 9, 30),
        kind: TimeBlockKind.free,
      ),
    );
    await hive.updateTimeBlock(
      TimeBlock(
        id: 'break',
        title: 'Break',
        projectId: 'p1',
        startTime: DateTime(2026, 3, 18, 10),
        endTime: DateTime(2026, 3, 18, 10, 15),
        kind: TimeBlockKind.breakBlock,
      ),
    );

    final created =
        await ScheduleRolloverService(hive).processOverdue(now: now);
    expect(created, isEmpty);
  });

  test('skips completed boxes', () async {
    final now = DateTime(2026, 3, 18, 12);
    await hive.updateTimeBlock(
      TimeBlock(
        id: 'done',
        title: 'Done',
        projectId: 'p1',
        startTime: DateTime(2026, 3, 18, 8),
        endTime: DateTime(2026, 3, 18, 9),
        kind: TimeBlockKind.creative,
        isCompleted: true,
      ),
    );
    final created =
        await ScheduleRolloverService(hive).processOverdue(now: now);
    expect(created, isEmpty);
  });

  test('carried copies do not roll again', () async {
    final now = DateTime(2026, 3, 18, 16);
    await hive.updateTimeBlock(
      TimeBlock(
        id: 'carried',
        title: 'Already carried',
        projectId: 'p1',
        startTime: DateTime(2026, 3, 18, 13),
        endTime: DateTime(2026, 3, 18, 14),
        kind: TimeBlockKind.deepWork,
        rolledFromId: 'original',
      ),
    );
    final created =
        await ScheduleRolloverService(hive).processOverdue(now: now);
    expect(created, isEmpty);
  });

  test('does not uncomplete a box finished mid-pass', () async {
    final now = DateTime(2026, 3, 18, 12);
    await hive.updateTimeBlock(
      TimeBlock(
        id: 'race',
        title: 'Race',
        projectId: 'p1',
        startTime: DateTime(2026, 3, 18, 9),
        endTime: DateTime(2026, 3, 18, 10),
        kind: TimeBlockKind.concept,
      ),
    );
    // Simulate user completing after candidate snapshot by completing first.
    await hive.updateTimeBlock(
      hive.timeBlocksBox.get('race')!.copyWith(isCompleted: true),
    );
    final created =
        await ScheduleRolloverService(hive).processOverdue(now: now);
    expect(created, isEmpty);
    expect(hive.timeBlocksBox.get('race')!.isCompleted, isTrue);
    expect(hive.timeBlocksBox.get('race')!.hasRolledOver, isFalse);
    expect(
      hive.timeBlocksBox.values.where((b) => b.rolledFromId == 'race'),
      isEmpty,
    );
  });
}
