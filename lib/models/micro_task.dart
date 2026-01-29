import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'micro_task.g.dart';

@HiveType(typeId: HiveTypeIds.microTask)
class MicroTask {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final bool isCompleted;

  MicroTask({
    required this.id,
    required this.title,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isCompleted': isCompleted,
  };

  factory MicroTask.fromJson(Map<String, dynamic> json) => MicroTask(
    id: json['id'],
    title: json['title'],
    isCompleted: json['isCompleted'],
  );

  MicroTask copyWith({
    String? id,
    String? title,
    bool? isCompleted,
  }) {
    return MicroTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

