import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'wins_vault_entry.g.dart';

@HiveType(typeId: HiveTypeIds.winsVaultEntry)
class WinsVaultEntry {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final String? imageUrl;

  WinsVaultEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'date': date.toIso8601String(),
    'imageUrl': imageUrl,
  };

  factory WinsVaultEntry.fromJson(Map<String, dynamic> json) => WinsVaultEntry(
    id: json['id'],
    title: json['title'],
    description: json['description'],
    date: DateTime.parse(json['date']),
    imageUrl: json['imageUrl'],
  );
}

