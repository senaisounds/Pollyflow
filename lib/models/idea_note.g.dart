// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'idea_note.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IdeaNoteAdapter extends TypeAdapter<IdeaNote> {
  @override
  final int typeId = 2;

  @override
  IdeaNote read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IdeaNote(
      id: fields[0] as String,
      content: fields[1] as String,
      createdAt: fields[2] as DateTime,
      projectId: fields[3] as String?,
      audioUrl: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, IdeaNote obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.content)
      ..writeByte(2)
      ..write(obj.createdAt)
      ..writeByte(3)
      ..write(obj.projectId)
      ..writeByte(4)
      ..write(obj.audioUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IdeaNoteAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
