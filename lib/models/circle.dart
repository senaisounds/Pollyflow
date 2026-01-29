import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'circle.g.dart';

@HiveType(typeId: HiveTypeIds.circle)
class Circle {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final int memberCount;

  @HiveField(4)
  final String? imageUrl;

  Circle({
    required this.id,
    required this.name,
    required this.description,
    required this.memberCount,
    this.imageUrl,
  });
}

