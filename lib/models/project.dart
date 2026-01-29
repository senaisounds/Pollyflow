import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';
import 'todo_item.dart';

part 'project.g.dart';

@HiveType(typeId: HiveTypeIds.projectStatus)
enum ProjectStatus {
  @HiveField(0)
  active,
  @HiveField(1)
  hibernating,
  @HiveField(2)
  completed,
}

@HiveType(typeId: HiveTypeIds.project)
class Project {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final List<String> tags;

  @HiveField(4)
  final ProjectStatus status;

  @HiveField(5)
  final List<String> linkedIdeaIds;

  @HiveField(6)
  final int colorValue; // Store color as int

  @HiveField(7)
  final String mood;

  @HiveField(8)
  final double x; // For draggable position

  @HiveField(9)
  final double y; // For draggable position

  @HiveField(10)
  final List<TodoItem> todos;

  @HiveField(11)
  final String emoji;

  @HiveField(12)
  final String? _category;

  String get category => _category ?? 'General';

  Project({
    required this.id,
    required this.name,
    required this.description,
    required this.tags,
    required this.status,
    required this.linkedIdeaIds,
    required this.colorValue,
    required this.mood,
    this.x = 0.0,
    this.y = 0.0,
    List<TodoItem>? todos,
    this.emoji = '🚀',
    String? category,
  }) : todos = todos ?? [], _category = category ?? 'General';

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'tags': tags,
    'status': status.index,
    'linkedIdeaIds': linkedIdeaIds,
    'colorValue': colorValue,
    'mood': mood,
    'x': x,
    'y': y,
    'todos': todos.map((t) => t.toJson()).toList(),
    'emoji': emoji,
    'category': category,
  };

  factory Project.fromJson(Map<String, dynamic> json) => Project(
    id: json['id'],
    name: json['name'],
    description: json['description'],
    tags: List<String>.from(json['tags']),
    status: ProjectStatus.values[json['status']],
    linkedIdeaIds: List<String>.from(json['linkedIdeaIds']),
    colorValue: json['colorValue'],
    mood: json['mood'],
    x: json['x'],
    y: json['y'],
    todos: (json['todos'] as List).map((t) => TodoItem.fromJson(t)).toList(),
    emoji: json['emoji'],
    category: json['category'],
  );

  Project copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? tags,
    ProjectStatus? status,
    List<String>? linkedIdeaIds,
    int? colorValue,
    String? mood,
    double? x,
    double? y,
    List<TodoItem>? todos,
    String? emoji,
    String? category,
  }) {
    return Project(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      tags: tags ?? this.tags,
      status: status ?? this.status,
      linkedIdeaIds: linkedIdeaIds ?? this.linkedIdeaIds,
      colorValue: colorValue ?? this.colorValue,
      mood: mood ?? this.mood,
      x: x ?? this.x,
      y: y ?? this.y,
      todos: todos ?? this.todos,
      emoji: emoji ?? this.emoji,
      category: category ?? this.category,
    );
  }
}

