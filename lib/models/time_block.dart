import 'package:hive/hive.dart';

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

  TimeBlock({
    required this.id,
    required this.title,
    required this.projectId,
    required this.startTime,
    required this.endTime,
    this.isCompleted = false,
    this.todoId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'projectId': projectId,
    'startTime': startTime.toIso8601String(),
    'endTime': endTime.toIso8601String(),
    'isCompleted': isCompleted,
    'todoId': todoId,
  };

  factory TimeBlock.fromJson(Map<String, dynamic> json) => TimeBlock(
    id: json['id'],
    title: json['title'],
    projectId: json['projectId'],
    startTime: DateTime.parse(json['startTime']),
    endTime: DateTime.parse(json['endTime']),
    isCompleted: json['isCompleted'],
    todoId: json['todoId'],
  );

  TimeBlock copyWith({
    String? id,
    String? title,
    String? projectId,
    DateTime? startTime,
    DateTime? endTime,
    bool? isCompleted,
    String? todoId,
  }) {
    return TimeBlock(
      id: id ?? this.id,
      title: title ?? this.title,
      projectId: projectId ?? this.projectId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isCompleted: isCompleted ?? this.isCompleted,
      todoId: todoId ?? this.todoId,
    );
  }
}
