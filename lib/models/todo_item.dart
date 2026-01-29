import 'package:hive/hive.dart';
import 'micro_task.dart';
import '../utils/hive_type_ids.dart';

part 'todo_item.g.dart';

@HiveType(typeId: HiveTypeIds.todoPriority)
enum TodoPriority {
  @HiveField(0)
  low,
  @HiveField(1)
  medium,
  @HiveField(2)
  high,
}

@HiveType(typeId: HiveTypeIds.timeOfDayCategory)
enum TimeOfDayCategory {
  @HiveField(0)
  morning,
  @HiveField(1)
  midDay,
  @HiveField(2)
  preBed,
  @HiveField(3)
  anytime,
}

@HiveType(typeId: HiveTypeIds.todoItem)
class TodoItem {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  @HiveField(3)
  final DateTime? dueDate;

  @HiveField(4)
  final List<MicroTask> microTasks;

  @HiveField(5, defaultValue: TodoPriority.medium)
  final TodoPriority priority;

  @HiveField(6, defaultValue: TimeOfDayCategory.anytime)
  final TimeOfDayCategory timeOfDay;

  TodoItem({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.dueDate,
    List<MicroTask>? microTasks,
    this.priority = TodoPriority.medium,
    this.timeOfDay = TimeOfDayCategory.anytime,
  }) : microTasks = microTasks ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
    'dueDate': dueDate?.toIso8601String(),
    'microTasks': microTasks.map((m) => m.toJson()).toList(),
    'priority': priority.index,
    'timeOfDay': timeOfDay.index,
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'],
    title: json['title'],
    isCompleted: json['isCompleted'],
    dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
    microTasks: (json['microTasks'] as List).map((m) => MicroTask.fromJson(m)).toList(),
    priority: TodoPriority.values[json['priority'] ?? 1],
    timeOfDay: TimeOfDayCategory.values[json['timeOfDay'] ?? 3],
  );

  TodoItem copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    DateTime? dueDate,
    List<MicroTask>? microTasks,
    TodoPriority? priority,
    TimeOfDayCategory? timeOfDay,
  }) {
    return TodoItem(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      dueDate: dueDate ?? this.dueDate,
      microTasks: microTasks ?? this.microTasks,
      priority: priority ?? this.priority,
      timeOfDay: timeOfDay ?? this.timeOfDay,
    );
  }
}

