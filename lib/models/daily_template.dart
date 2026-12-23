import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';
import 'time_block_kind.dart';

part 'daily_template.g.dart';

@HiveType(typeId: HiveTypeIds.templateSlot)
class TemplateSlot {
  @HiveField(0)
  final String title;

  @HiveField(1)
  final int startMinuteOfDay; // minutes from midnight

  @HiveField(2)
  final int durationMinutes;

  @HiveField(3)
  final TimeBlockKind kind;

  @HiveField(4)
  final String? projectId;

  TemplateSlot({
    required this.title,
    required this.startMinuteOfDay,
    required this.durationMinutes,
    this.kind = TimeBlockKind.deepWork,
    this.projectId,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'startMinuteOfDay': startMinuteOfDay,
        'durationMinutes': durationMinutes,
        'kind': kind.index,
        'projectId': projectId,
      };

  factory TemplateSlot.fromJson(Map<String, dynamic> json) => TemplateSlot(
        title: json['title'] as String,
        startMinuteOfDay: json['startMinuteOfDay'] as int,
        durationMinutes: json['durationMinutes'] as int,
        kind: TimeBlockKind.values[
            (json['kind'] as int?)?.clamp(0, TimeBlockKind.values.length - 1) ??
                0],
        projectId: json['projectId'] as String?,
      );

  TemplateSlot copyWith({
    String? title,
    int? startMinuteOfDay,
    int? durationMinutes,
    TimeBlockKind? kind,
    String? projectId,
  }) {
    return TemplateSlot(
      title: title ?? this.title,
      startMinuteOfDay: startMinuteOfDay ?? this.startMinuteOfDay,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      kind: kind ?? this.kind,
      projectId: projectId ?? this.projectId,
    );
  }
}

@HiveType(typeId: HiveTypeIds.dailyTemplate)
class DailyTemplate {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<TemplateSlot> slots;

  @HiveField(3)
  final DateTime updatedAt;

  DailyTemplate({
    required this.id,
    required this.name,
    required this.slots,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slots': slots.map((s) => s.toJson()).toList(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyTemplate.fromJson(Map<String, dynamic> json) => DailyTemplate(
        id: json['id'] as String,
        name: json['name'] as String,
        slots: (json['slots'] as List<dynamic>)
            .map((s) => TemplateSlot.fromJson(Map<String, dynamic>.from(s)))
            .toList(),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  DailyTemplate copyWith({
    String? id,
    String? name,
    List<TemplateSlot>? slots,
    DateTime? updatedAt,
  }) {
    return DailyTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      slots: slots ?? this.slots,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
