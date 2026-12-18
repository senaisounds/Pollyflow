// GENERATED CODE - DO NOT MODIFY BY HAND
// Extended by hand for ADHD hour-box fields (kind, reflection, rollover).

part of 'time_block.dart';

class TimeBlockAdapter extends TypeAdapter<TimeBlock> {
  @override
  final int typeId = 10;

  @override
  TimeBlock read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TimeBlock(
      id: fields[0] as String,
      title: fields[1] as String,
      projectId: fields[2] as String,
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime,
      isCompleted: fields[5] as bool? ?? false,
      todoId: fields[6] as String?,
      kind: fields[7] as TimeBlockKind? ?? TimeBlockKind.deepWork,
      reflectionNote: fields[8] as String?,
      rolledFromId: fields[9] as String?,
      isDismissed: fields[10] as bool? ?? false,
      hasRolledOver: fields[11] as bool? ?? false,
    );
  }

  @override
  void write(BinaryWriter writer, TimeBlock obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.projectId)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.isCompleted)
      ..writeByte(6)
      ..write(obj.todoId)
      ..writeByte(7)
      ..write(obj.kind)
      ..writeByte(8)
      ..write(obj.reflectionNote)
      ..writeByte(9)
      ..write(obj.rolledFromId)
      ..writeByte(10)
      ..write(obj.isDismissed)
      ..writeByte(11)
      ..write(obj.hasRolledOver);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeBlockAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
