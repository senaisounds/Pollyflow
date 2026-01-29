import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'badge.g.dart';

@HiveType(typeId: HiveTypeIds.badge)
class Badge {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String iconUrl;

  @HiveField(4)
  final DateTime? unlockedAt;

  Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.iconUrl,
    this.unlockedAt,
  });
}

