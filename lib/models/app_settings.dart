import 'package:hive/hive.dart';
import '../utils/hive_type_ids.dart';

part 'app_settings.g.dart';

@HiveType(typeId: HiveTypeIds.appSettings)
class AppSettings {
  @HiveField(0)
  final bool satelliteMode;

  @HiveField(1)
  final bool dynamicSizing;

  @HiveField(2)
  final bool floatingAnimations;

  @HiveField(3)
  final bool showBackgroundGlow;

  @HiveField(4)
  final List<String> categories;

  @HiveField(5)
  final bool useOpenDyslexic;

  @HiveField(6)
  final bool hasSeenOnboarding;

  @HiveField(7, defaultValue: 6)
  final int magicScheduleTaskCount;

  @HiveField(8, defaultValue: 45)
  final int magicScheduleTaskDuration;

  @HiveField(9, defaultValue: 15)
  final int magicScheduleBreakDuration;

  @HiveField(10, defaultValue: 9)
  final int magicScheduleStartTime;

  /// Ambient Glass Mood id — see [AmbientGlassMoodId].
  @HiveField(11, defaultValue: 'calmTeal')
  final String ambientMoodId;

  /// Optional gentle check-off chime (Web). Off by default — never jarring.
  @HiveField(12, defaultValue: false)
  final bool checkOffSounds;

  AppSettings({
    this.satelliteMode = true,
    this.dynamicSizing = true,
    this.floatingAnimations = true,
    this.showBackgroundGlow = true,
    List<String>? categories,
    this.useOpenDyslexic = false,
    this.hasSeenOnboarding = false,
    this.magicScheduleTaskCount = 6,
    this.magicScheduleTaskDuration = 45,
    this.magicScheduleBreakDuration = 15,
    this.magicScheduleStartTime = 9,
    this.ambientMoodId = 'calmTeal',
    this.checkOffSounds = false,
  }) : categories = categories ?? ['Work', 'School', 'Personal', 'General'];

  Map<String, dynamic> toJson() => {
    'satelliteMode': satelliteMode,
    'dynamicSizing': dynamicSizing,
    'floatingAnimations': floatingAnimations,
    'showBackgroundGlow': showBackgroundGlow,
    'categories': categories,
    'useOpenDyslexic': useOpenDyslexic,
    'hasSeenOnboarding': hasSeenOnboarding,
    'magicScheduleTaskCount': magicScheduleTaskCount,
    'magicScheduleTaskDuration': magicScheduleTaskDuration,
    'magicScheduleBreakDuration': magicScheduleBreakDuration,
    'magicScheduleStartTime': magicScheduleStartTime,
    'ambientMoodId': ambientMoodId,
    'checkOffSounds': checkOffSounds,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    satelliteMode: json['satelliteMode'] ?? true,
    dynamicSizing: json['dynamicSizing'] ?? true,
    floatingAnimations: json['floatingAnimations'] ?? true,
    showBackgroundGlow: json['showBackgroundGlow'] ?? true,
    categories: List<String>.from(json['categories'] ?? []),
    useOpenDyslexic: json['useOpenDyslexic'] ?? false,
    hasSeenOnboarding: json['hasSeenOnboarding'] ?? false,
    magicScheduleTaskCount: json['magicScheduleTaskCount'] ?? 6,
    magicScheduleTaskDuration: json['magicScheduleTaskDuration'] ?? 45,
    magicScheduleBreakDuration: json['magicScheduleBreakDuration'] ?? 15,
    magicScheduleStartTime: json['magicScheduleStartTime'] ?? 9,
    ambientMoodId: json['ambientMoodId'] ?? 'calmTeal',
    checkOffSounds: json['checkOffSounds'] ?? false,
  );

  AppSettings copyWith({
    bool? satelliteMode,
    bool? dynamicSizing,
    bool? floatingAnimations,
    bool? showBackgroundGlow,
    List<String>? categories,
    bool? useOpenDyslexic,
    bool? hasSeenOnboarding,
    int? magicScheduleTaskCount,
    int? magicScheduleTaskDuration,
    int? magicScheduleBreakDuration,
    int? magicScheduleStartTime,
    String? ambientMoodId,
    bool? checkOffSounds,
  }) {
    return AppSettings(
      satelliteMode: satelliteMode ?? this.satelliteMode,
      dynamicSizing: dynamicSizing ?? this.dynamicSizing,
      floatingAnimations: floatingAnimations ?? this.floatingAnimations,
      showBackgroundGlow: showBackgroundGlow ?? this.showBackgroundGlow,
      categories: categories ?? this.categories,
      useOpenDyslexic: useOpenDyslexic ?? this.useOpenDyslexic,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      magicScheduleTaskCount: magicScheduleTaskCount ?? this.magicScheduleTaskCount,
      magicScheduleTaskDuration: magicScheduleTaskDuration ?? this.magicScheduleTaskDuration,
      magicScheduleBreakDuration: magicScheduleBreakDuration ?? this.magicScheduleBreakDuration,
      magicScheduleStartTime: magicScheduleStartTime ?? this.magicScheduleStartTime,
      ambientMoodId: ambientMoodId ?? this.ambientMoodId,
      checkOffSounds: checkOffSounds ?? this.checkOffSounds,
    );
  }
}

