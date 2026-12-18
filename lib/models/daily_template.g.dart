// GENERATED CODE - DO NOT MODIFY BY HAND
// Hand-maintained Hive adapters for DailyTemplate / TemplateSlot.

part of 'daily_template.dart';

class TemplateSlotAdapter extends TypeAdapter<TemplateSlot> {
  @override
  final int typeId = HiveTypeIds.templateSlot;

  @override
  TemplateSlot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TemplateSlot(
      title: fields[0] as String,
      startMinuteOfDay: fields[1] as int,
      durationMinutes: fields[2] as int,
      kind: fields[3] as TimeBlockKind? ?? TimeBlockKind.deepWork,
      projectId: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TemplateSlot obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.startMinuteOfDay)
      ..writeByte(2)
      ..write(obj.durationMinutes)
      ..writeByte(3)
      ..write(obj.kind)
      ..writeByte(4)
      ..write(obj.projectId);
  }
}

class DailyTemplateAdapter extends TypeAdapter<DailyTemplate> {
  @override
  final int typeId = HiveTypeIds.dailyTemplate;

  @override
  DailyTemplate read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DailyTemplate(
      id: fields[0] as String,
      name: fields[1] as String,
      slots: (fields[2] as List?)?.cast<TemplateSlot>() ?? <TemplateSlot>[],
      updatedAt: fields[3] as DateTime? ?? DateTime.now(),
    );
  }

  @override
  void write(BinaryWriter writer, DailyTemplate obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.slots)
      ..writeByte(3)
      ..write(obj.updatedAt);
  }
}
