import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'user_profile.g.dart';

@HiveType(typeId: HiveTypeIds.userProfile)
class UserProfile {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String displayName;

  @HiveField(3)
  final String? photoUrl;

  @HiveField(4)
  final int currentStreak;

  @HiveField(5)
  final int totalPoints;

  @HiveField(6)
  final List<String> unlockedBadgeIds;

  UserProfile({
    required this.id,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.currentStreak = 0,
    this.totalPoints = 0,
    this.unlockedBadgeIds = const [],
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'photoUrl': photoUrl,
    'currentStreak': currentStreak,
    'totalPoints': totalPoints,
    'unlockedBadgeIds': unlockedBadgeIds,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    id: json['id'],
    email: json['email'],
    displayName: json['displayName'],
    photoUrl: json['photoUrl'],
    currentStreak: json['currentStreak'] ?? 0,
    totalPoints: json['totalPoints'] ?? 0,
    unlockedBadgeIds: List<String>.from(json['unlockedBadgeIds'] ?? []),
  );

  UserProfile copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    int? currentStreak,
    int? totalPoints,
    List<String>? unlockedBadgeIds,
  }) {
    return UserProfile(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      currentStreak: currentStreak ?? this.currentStreak,
      totalPoints: totalPoints ?? this.totalPoints,
      unlockedBadgeIds: unlockedBadgeIds ?? this.unlockedBadgeIds,
    );
  }
}

