import 'package:hive/hive.dart';
import 'time_block_kind.dart';

part 'time_block.g.dart';

@HiveType(typeId: 10)
class TimeBlock {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String projectId; // To get the color

  @HiveField(3)
  final DateTime startTime;

  @HiveField(4)
  final DateTime endTime;

  @HiveField(5)
  final bool isCompleted;

  @HiveField(6)
  final String? todoId;

  /// ADHD block kind — deep work hour boxes vs micro quick-wins, free/break.
  @HiveField(7)
  final TimeBlockKind kind;

  /// Optional 5-minute reflection note for this box.
  @HiveField(8)
  final String? reflectionNote;

  /// Lineage: id of the unfinished box this was rolled over from.
  @HiveField(9)
  final String? rolledFromId;

  /// User dismissed without completing (won't roll over again).
  @HiveField(10)
  final bool isDismissed;

  /// True once this unfinished box has been carried forward once.
  @HiveField(11)
  final bool hasRolledOver;

  TimeBlock({
    required this.id,
    required this.title,
    required this.projectId,
    required this.startTime,
    required this.endTime,
    this.isCompleted = false,
    this.todoId,
    this.kind = TimeBlockKind.deepWork,
    this.reflectionNote,
    this.rolledFromId,
    this.isDismissed = false,
    this.hasRolledOver = false,
  });

  Duration get duration => endTime.difference(startTime);

  int get durationMinutes => duration.inMinutes;

  bool get isMicroBlock => kind.isMicro || durationMinutes <= 15;

  bool get isCarriedOver => rolledFromId != null;

  /// Original unfinished boxes only — carried copies never re-roll.
  bool get shouldConsiderForRollover =>
      !isCompleted &&
      !isDismissed &&
      !hasRolledOver &&
      !isCarriedOver &&
      !kind.excludesRollover;

  bool contains(DateTime moment) =>
      !moment.isBefore(startTime) && moment.isBefore(endTime);

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'projectId': projectId,
        'startTime': startTime.toIso8601String(),
        'endTime': endTime.toIso8601String(),
        'isCompleted': isCompleted,
        'todoId': todoId,
        'kind': kind.index,
        'reflectionNote': reflectionNote,
        'rolledFromId': rolledFromId,
        'isDismissed': isDismissed,
        'hasRolledOver': hasRolledOver,
      };

  factory TimeBlock.fromJson(Map<String, dynamic> json) => TimeBlock(
        id: json['id'],
        title: json['title'],
        projectId: json['projectId'],
        startTime: DateTime.parse(json['startTime']),
        endTime: DateTime.parse(json['endTime']),
        isCompleted: json['isCompleted'] ?? false,
        todoId: json['todoId'],
        kind: TimeBlockKind.values[
            (json['kind'] as int?)?.clamp(0, TimeBlockKind.values.length - 1) ??
                0],
        reflectionNote: json['reflectionNote'],
        rolledFromId: json['rolledFromId'],
        isDismissed: json['isDismissed'] ?? false,
        hasRolledOver: json['hasRolledOver'] ?? false,
      );

  TimeBlock copyWith({
    String? id,
    String? title,
    String? projectId,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
    String? todoId,
    TimeBlockKind? kind,
    String? reflectionNote,
    String? rolledFromId,
    bool? isDismissed,
    bool? hasRolledOver,
    bool clearReflection = false,
    bool clearRolledFrom = false,
    bool clearTodoId = false,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      projectId: projectId ?? this.projectId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
      todoId: clearTodoId ? null : (todoId ?? this.todoId),
      kind: kind ?? this.kind,
      reflectionNote:
          clearReflection ? null : (reflectionNote ?? this.reflectionNote),
      rolledFromId:
          clearRolledFrom ? null : (rolledFromId ?? this.rolledFromId),
      isDismissed: isDismissed ?? this.isDismissed,
      hasRolledOver: hasRolledOver ?? this.hasRolledOver,
    );
  }
}
