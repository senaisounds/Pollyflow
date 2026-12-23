// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class AppSettingsAdapter extends TypeAdapter<AppSettings> {
  @override
  final int typeId = 8;

  @override
  AppSettings read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettings(
      satelliteMode: fields[0] as bool,
      dynamicSizing: fields[1] as bool,
      floatingAnimations: fields[2] as bool,
      showBackgroundGlow: fields[3] as bool,
      categories: (fields[4] as List?)?.cast<String>(),
      useOpenDyslexic: fields[5] as bool,
      hasSeenOnboarding: fields[6] as bool,
      magicScheduleTaskCount: fields[7] == null ? 6 : fields[7] as int,
      magicScheduleTaskDuration: fields[8] == null ? 45 : fields[8] as int,
      magicScheduleBreakDuration: fields[9] == null ? 15 : fields[9] as int,
      magicScheduleStartTime: fields[10] == null ? 9 : fields[10] as int,
      ambientMoodId:
          fields[11] == null ? 'calmTeal' : fields[11] as String,
      checkOffSounds: fields[12] == null ? false : fields[12] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettings obj) {
    writer
      ..writeByte(13)
      ..writeByte(0)
      ..write(obj.satelliteMode)
      ..writeByte(1)
      ..write(obj.dynamicSizing)
      ..writeByte(2)
      ..write(obj.floatingAnimations)
      ..writeByte(3)
      ..write(obj.showBackgroundGlow)
      ..writeByte(4)
      ..write(obj.categories)
      ..writeByte(5)
      ..write(obj.useOpenDyslexic)
      ..writeByte(6)
      ..write(obj.hasSeenOnboarding)
      ..writeByte(7)
      ..write(obj.magicScheduleTaskCount)
      ..writeByte(8)
      ..write(obj.magicScheduleTaskDuration)
      ..writeByte(9)
      ..write(obj.magicScheduleBreakDuration)
      ..writeByte(10)
      ..write(obj.magicScheduleStartTime)
      ..writeByte(11)
      ..write(obj.ambientMoodId)
      ..writeByte(12)
      ..write(obj.checkOffSounds);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
