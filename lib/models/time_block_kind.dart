import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../theme/liquid_glass_tokens.dart';
import '../utils/hive_type_ids.dart';

/// ADHD-friendly hour-box / micro-block kinds.
@HiveType(typeId: HiveTypeIds.timeBlockKind)
enum TimeBlockKind {
  @HiveField(0)
  deepWork,
  @HiveField(1)
  concept,
  @HiveField(2)
  creative,
  @HiveField(3)
  health,
  @HiveField(4)
  micro,
  @HiveField(5)
  free,
  @HiveField(6)
  breakBlock;

  String get label {
    switch (this) {
      case TimeBlockKind.deepWork:
        return 'Deep work';
      case TimeBlockKind.concept:
        return 'Concept';
      case TimeBlockKind.creative:
        return 'Creative';
      case TimeBlockKind.health:
        return 'Health';
      case TimeBlockKind.micro:
        return 'Quick win';
      case TimeBlockKind.free:
        return 'Free';
      case TimeBlockKind.breakBlock:
        return 'Break';
    }
  }

  /// Free/Break blocks are never rolled over.
  bool get excludesRollover =>
      this == TimeBlockKind.free || this == TimeBlockKind.breakBlock;

  bool get isMicro => this == TimeBlockKind.micro;

  /// Suggested default durations in minutes.
  int get defaultMinutes {
    switch (this) {
      case TimeBlockKind.micro:
        return 10;
      case TimeBlockKind.breakBlock:
        return 15;
      case TimeBlockKind.free:
        return 30;
      case TimeBlockKind.health:
        return 45;
      case TimeBlockKind.concept:
      case TimeBlockKind.creative:
      case TimeBlockKind.deepWork:
        return 60;
    }
  }

  Color get accent {
    switch (this) {
      case TimeBlockKind.deepWork:
        return LiquidGlassTokens.deepWork;
      case TimeBlockKind.concept:
        return LiquidGlassTokens.concept;
      case TimeBlockKind.creative:
        return LiquidGlassTokens.creative;
      case TimeBlockKind.health:
        return LiquidGlassTokens.health;
      case TimeBlockKind.micro:
        return LiquidGlassTokens.microBlock;
      case TimeBlockKind.free:
      case TimeBlockKind.breakBlock:
        return LiquidGlassTokens.freeBlock;
    }
  }

  IconData get icon {
    switch (this) {
      case TimeBlockKind.deepWork:
        return Icons.center_focus_strong_rounded;
      case TimeBlockKind.concept:
        return Icons.lightbulb_outline_rounded;
      case TimeBlockKind.creative:
        return Icons.palette_outlined;
      case TimeBlockKind.health:
        return Icons.favorite_outline_rounded;
      case TimeBlockKind.micro:
        return Icons.bolt_rounded;
      case TimeBlockKind.free:
        return Icons.spa_outlined;
      case TimeBlockKind.breakBlock:
        return Icons.coffee_outlined;
    }
  }
}

class TimeBlockKindAdapter extends TypeAdapter<TimeBlockKind> {
  @override
  final int typeId = HiveTypeIds.timeBlockKind;

  @override
  TimeBlockKind read(BinaryReader reader) {
    final index = reader.readByte();
    if (index < 0 || index >= TimeBlockKind.values.length) {
      return TimeBlockKind.deepWork;
    }
    return TimeBlockKind.values[index];
  }

  @override
  void write(BinaryWriter writer, TimeBlockKind obj) {
    writer.writeByte(obj.index);
  }
}
