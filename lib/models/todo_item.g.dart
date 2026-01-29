// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'todo_item.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TodoItemAdapter extends TypeAdapter<TodoItem> {
  @override
  final int typeId = 7;

  @override
  TodoItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TodoItem(
      id: fields[0] as String,
      title: fields[1] as String,
      isCompleted: fields[2] as bool,
      dueDate: fields[3] as DateTime?,
      microTasks: (fields[4] as List?)?.cast<MicroTask>(),
      priority:
          fields[5] == null ? TodoPriority.medium : fields[5] as TodoPriority,
      timeOfDay: fields[6] == null
          ? TimeOfDayCategory.anytime
          : fields[6] as TimeOfDayCategory,
    );
  }

  @override
  void write(BinaryWriter writer, TodoItem obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.isCompleted)
      ..writeByte(3)
      ..write(obj.dueDate)
      ..writeByte(4)
      ..write(obj.microTasks)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.timeOfDay);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TodoPriorityAdapter extends TypeAdapter<TodoPriority> {
  @override
  final int typeId = 11;

  @override
  TodoPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TodoPriority.low;
      case 1:
        return TodoPriority.medium;
      case 2:
        return TodoPriority.high;
      default:
        return TodoPriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, TodoPriority obj) {
    switch (obj) {
      case TodoPriority.low:
        writer.writeByte(0);
        break;
      case TodoPriority.medium:
        writer.writeByte(1);
        break;
      case TodoPriority.high:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TodoPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TimeOfDayCategoryAdapter extends TypeAdapter<TimeOfDayCategory> {
  @override
  final int typeId = 12;

  @override
  TimeOfDayCategory read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TimeOfDayCategory.morning;
      case 1:
        return TimeOfDayCategory.midDay;
      case 2:
        return TimeOfDayCategory.preBed;
      case 3:
        return TimeOfDayCategory.anytime;
      default:
        return TimeOfDayCategory.anytime;
    }
  }

  @override
  void write(BinaryWriter writer, TimeOfDayCategory obj) {
    switch (obj) {
      case TimeOfDayCategory.morning:
        writer.writeByte(0);
        break;
      case TimeOfDayCategory.midDay:
        writer.writeByte(1);
        break;
      case TimeOfDayCategory.preBed:
        writer.writeByte(2);
        break;
      case TimeOfDayCategory.anytime:
        writer.writeByte(3);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TimeOfDayCategoryAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
