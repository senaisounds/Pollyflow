import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'idea_note.g.dart';

@HiveType(typeId: HiveTypeIds.ideaNote)
class IdeaNote {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String content;

  @HiveField(2)
  final DateTime createdAt;

  @HiveField(3)
  final String? projectId;

  @HiveField(4)
  final String? audioUrl; // For voice notes

  IdeaNote({
    required this.id,
    required this.content,
    required this.createdAt,
    this.projectId,
    this.audioUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'content': content,
    'createdAt': createdAt.toIso8601String(),
    'projectId': projectId,
    'audioUrl': audioUrl,
  };

  factory IdeaNote.fromJson(Map<String, dynamic> json) => IdeaNote(
    id: json['id'],
    content: json['content'],
    createdAt: DateTime.parse(json['createdAt']),
    projectId: json['projectId'],
    audioUrl: json['audioUrl'],
  );
}

