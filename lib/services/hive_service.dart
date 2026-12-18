import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firestore_service.dart';
import 'notification_service.dart';
import '../models/project.dart';
import '../models/user_profile.dart';
import '../models/idea_note.dart';
import '../models/badge.dart';
import '../models/circle.dart';
import '../models/wins_vault_entry.dart';
import '../models/todo_item.dart';
import '../models/micro_task.dart';
import '../models/app_settings.dart';
import '../models/time_block.dart';
import '../models/time_block_kind.dart';
import '../models/daily_template.dart';

class HiveService {
  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      
      // Register Adapters
      _registerAdapterSafely(ProjectAdapter());
      _registerAdapterSafely(ProjectStatusAdapter());
      _registerAdapterSafely(MicroTaskAdapter());
      _registerAdapterSafely(TodoPriorityAdapter());
      _registerAdapterSafely(TimeOfDayCategoryAdapter());
      _registerAdapterSafely(TodoItemAdapter());
      _registerAdapterSafely(AppSettingsAdapter());
      _registerAdapterSafely(UserProfileAdapter());
      _registerAdapterSafely(IdeaNoteAdapter());
      _registerAdapterSafely(BadgeAdapter());
      _registerAdapterSafely(CircleAdapter());
      _registerAdapterSafely(WinsVaultEntryAdapter());
      _registerAdapterSafely(TimeBlockKindAdapter());
      _registerAdapterSafely(TimeBlockAdapter());
      _registerAdapterSafely(TemplateSlotAdapter());
      _registerAdapterSafely(DailyTemplateAdapter());

      // Open Boxes
      await _openBoxSafely<Project>('projects');
      await _openBoxSafely<UserProfile>('user_profile');
      await _openBoxSafely<IdeaNote>('ideas');
      await _openBoxSafely<Badge>('badges');
      await _openBoxSafely<Circle>('circles');
      await _openBoxSafely<WinsVaultEntry>('wins');
      await _openBoxSafely<AppSettings>('settings');
      await _openBoxSafely<TimeBlock>('time_blocks');
      await _openBoxSafely<DailyTemplate>('daily_templates');
    } catch (e) {
      debugPrint('Hive Initialization Fatal Error: $e');
      rethrow; // Rethrow so main.dart knows initialization failed
    }
  }

  static void _registerAdapterSafely<T>(TypeAdapter<T> adapter) {
    try {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter(adapter);
      }
    } catch (e) {
      debugPrint('Error registering adapter ${adapter.typeId}: $e');
    }
  }

  static Future<void> _openBoxSafely<T>(String boxName) async {
    try {
      if (!Hive.isBoxOpen(boxName)) {
        await Hive.openBox<T>(boxName);
      }
    } catch (e) {
      debugPrint('Error opening box $boxName: $e.');
      // WE REMOVED THE AUTO-DELETE LOGIC TO PREVENT DATA LOSS
      // If a box fails to open, it's usually because of a migration error.
      // We should let the app catch this and show a repair option rather than wiping data.
      rethrow; 
    }
  }

  Box<Project> get projectsBox => _getBoxSafely<Project>('projects');
  Box<UserProfile> get userBox => _getBoxSafely<UserProfile>('user_profile');
  Box<IdeaNote> get ideasBox => _getBoxSafely<IdeaNote>('ideas');
  Box<Badge> get badgesBox => _getBoxSafely<Badge>('badges');
  Box<Circle> get circlesBox => _getBoxSafely<Circle>('circles');
  Box<WinsVaultEntry> get winsBox => _getBoxSafely<WinsVaultEntry>('wins');
  Box<AppSettings> get settingsBox => _getBoxSafely<AppSettings>('settings');
  Box<TimeBlock> get timeBlocksBox => _getBoxSafely<TimeBlock>('time_blocks');
  Box<DailyTemplate> get templatesBox =>
      _getBoxSafely<DailyTemplate>('daily_templates');

  Box<T> _getBoxSafely<T>(String boxName) {
    if (!Hive.isBoxOpen(boxName)) {
      debugPrint('Warning: Box $boxName was not open. This should not happen if init() completed.');
      // We can't easily await here since it's a getter, but Hive.box() will throw.
      // The best we can do is throw a more descriptive error or hope it was opened.
    }
    return Hive.box<T>(boxName);
  }

  // App Settings
  AppSettings get settings {
    try {
      if (settingsBox.isEmpty) {
        final defaultSettings = AppSettings();
        settingsBox.put('app_settings', defaultSettings);
        return defaultSettings;
      }
      final settings = settingsBox.get('app_settings');
      return settings ?? AppSettings();
    } catch (e) {
      debugPrint('Error reading settings: $e');
      return AppSettings(); // Return defaults on error
    }
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    try {
      await settingsBox.put('app_settings', newSettings);
    } catch (e) {
      debugPrint('Error updating settings: $e');
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryName) async {
    try {
      // 1. Update Settings
      final currentSettings = settings;
      final newCategories = currentSettings.categories.where((c) => c != categoryName).toList();
      
      // Ensure we always have at least one category, and preferably 'General'
      if (newCategories.isEmpty) {
        newCategories.add('General');
      }
      
      await updateSettings(currentSettings.copyWith(categories: newCategories));

      // 2. Delete or re-categorize all projects in that category
      // For safety, let's just move them to 'General' instead of deleting them entirely?
      // Or should we delete them? The user is deleting the "Page", so usually they expect the content to go away or be moved.
      // Let's move them to 'General' to be safe, or just leave them with no valid category which defaults to 'General'.
      final projects = projectsBox.values.where((p) => p.category == categoryName).toList();
      for (final project in projects) {
        await updateProject(project.copyWith(category: 'General'));
      }
    } catch (e) {
      debugPrint('Error deleting category: $e');
      rethrow;
    }
  }

  Future<void> renameCategory(String oldName, String newName) async {
    try {
      // 1. Update Settings
      final currentSettings = settings;
      final newCategories = currentSettings.categories.map((c) => c == oldName ? newName : c).toList();
      await updateSettings(currentSettings.copyWith(categories: newCategories));

      // 2. Update all projects in that category
      final projects = projectsBox.values.where((p) => p.category == oldName).toList();
      for (final project in projects) {
        await updateProject(project.copyWith(category: newName));
      }
    } catch (e) {
      debugPrint('Error renaming category: $e');
      rethrow;
    }
  }

  // Delete a project
  Future<void> deleteProject(String projectId) async {
    try {
      final project = projectsBox.get(projectId);
      if (project != null) {
        final notificationService = NotificationService();
        for (final todo in project.todos) {
          await notificationService.cancelNotification(todo.id.hashCode);
        }
      }

      await projectsBox.delete(projectId);
      
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirestoreService().deleteProject(projectId, user.uid);
      }
    } catch (e) {
      debugPrint('Error deleting project: $e');
      throw Exception('Failed to delete project');
    }
  }

  // Update a project
  Future<void> updateProject(Project project) async {
    try {
      // ALWAYS update locally first for speed and offline support
      await projectsBox.put(project.id, project);
      
      // Schedule notifications for todos
      final notificationService = NotificationService();
      for (final todo in project.todos) {
        await notificationService.scheduleTodoNotification(todo, project.name);
      }
      
      // Sync to Firestore only if Firebase is initialized AND a user is logged in
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final firestore = FirestoreService();
          await firestore.saveProject(project, user.uid);
        }
      } catch (firebaseError) {
        // If Firebase fails (e.g. not configured), we don't want to crash the local update
        debugPrint('Firebase sync skipped: $firebaseError');
      }
    } catch (e) {
      debugPrint('Error updating project: $e');
      throw Exception('Failed to update project');
    }
  }

  Future<void> syncFromCloud() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final firestore = FirestoreService();
      
      // Sync Projects
      final cloudProjects = await firestore.getUserProjects(user.uid).first;
      final notificationService = NotificationService();
      for (final project in cloudProjects) {
        await projectsBox.put(project.id, project);
        // Reschedule notifications for todos
        for (final todo in project.todos) {
          await notificationService.scheduleTodoNotification(todo, project.name);
        }
      }

      // Sync Ideas
      final cloudIdeas = await firestore.getUserIdeas(user.uid).first;
      for (final idea in cloudIdeas) {
        await ideasBox.put(idea.id, idea);
      }

      // Sync Wins
      final cloudWins = await firestore.getUserWins(user.uid).first;
      for (final win in cloudWins) {
        await winsBox.put(win.id, win);
      }

      // Sync User Profile
      final cloudProfile = await firestore.getUserProfile(user.uid);
      if (cloudProfile != null) {
        await userBox.put('current_user', cloudProfile);
      }

      // Sync Circles (optional, maybe only join/leave matters)
      final cloudCircles = await firestore.getPublicCircles().first;
      for (final circle in cloudCircles) {
        await circlesBox.put(circle.id, circle);
      }
    } catch (e) {
      debugPrint('Cloud sync skipped or failed: $e');
    }
  }

  // Update Idea
  Future<void> updateIdea(IdeaNote idea) async {
    try {
      await ideasBox.put(idea.id, idea);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirestoreService().saveIdea(idea, user.uid);
      }
    } catch (e) {
      debugPrint('Error updating idea: $e');
    }
  }

  // Update Win
  Future<void> updateWin(WinsVaultEntry win) async {
    try {
      await winsBox.put(win.id, win);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirestoreService().saveWin(win, user.uid);
      }
    } catch (e) {
      debugPrint('Error updating win: $e');
    }
  }

  // Update User Profile
  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      await userBox.put('current_user', profile);
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirestoreService().saveUserProfile(profile);
      }
    } catch (e) {
      debugPrint('Error updating user profile: $e');
    }
  }

  // Time Block Methods
  Future<void> updateTimeBlock(TimeBlock block) async {
    try {
      await timeBlocksBox.put(block.id, block);
    } catch (e) {
      debugPrint('Error updating time block: $e');
      return;
    }
    try {
      await NotificationService().scheduleTimeBlockNotification(block);
    } catch (e) {
      // Notifications are best-effort (often unavailable in tests / web).
      debugPrint('Time block notification skipped: $e');
    }
  }

  Future<void> deleteTimeBlock(String id) async {
    try {
      await NotificationService().cancelNotification(id.hashCode);
      await timeBlocksBox.delete(id);
    } catch (e) {
      debugPrint('Error deleting time block: $e');
    }
  }

  // Daily templates
  Future<void> saveTemplate(DailyTemplate template) async {
    try {
      await templatesBox.put(template.id, template);
    } catch (e) {
      debugPrint('Error saving template: $e');
      rethrow;
    }
  }

  Future<void> deleteTemplate(String id) async {
    try {
      await templatesBox.delete(id);
    } catch (e) {
      debugPrint('Error deleting template: $e');
    }
  }

  /// One-tap apply: materialize template slots onto [day], replacing that day's blocks.
  Future<List<TimeBlock>> applyTemplateToDay(
    DailyTemplate template,
    DateTime day, {
    bool clearExisting = true,
  }) async {
    final created = <TimeBlock>[];
    if (clearExisting) {
      final toRemove = timeBlocksBox.values
          .where((b) =>
              b.startTime.year == day.year &&
              b.startTime.month == day.month &&
              b.startTime.day == day.day)
          .map((b) => b.id)
          .toList();
      for (final id in toRemove) {
        await deleteTimeBlock(id);
      }
    }

    final fallbackProjectId = projectsBox.values.isNotEmpty
        ? projectsBox.values.first.id
        : 'general';

    final dayKey =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    for (final slot in template.slots) {
      final start = DateTime(day.year, day.month, day.day)
          .add(Duration(minutes: slot.startMinuteOfDay));
      final end = start.add(Duration(minutes: slot.durationMinutes));
      final block = TimeBlock(
        id: '${template.id}_${dayKey}_${slot.startMinuteOfDay}_${created.length}',
        title: slot.title,
        projectId: slot.projectId ?? fallbackProjectId,
        startTime: start,
        endTime: end,
        kind: slot.kind,
      );
      await updateTimeBlock(block);
      created.add(block);
    }
    return created;
  }

  /// Snapshot the selected day's blocks into a reusable daily template.
  Future<DailyTemplate> saveDayAsTemplate({
    required String name,
    required DateTime day,
  }) async {
    final blocks = timeBlocksBox.values
        .where((b) =>
            b.startTime.year == day.year &&
            b.startTime.month == day.month &&
            b.startTime.day == day.day &&
            !b.isDismissed)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    final slots = blocks.map((b) {
      final startMinute = b.startTime.hour * 60 + b.startTime.minute;
      return TemplateSlot(
        title: b.title,
        startMinuteOfDay: startMinute,
        durationMinutes: b.durationMinutes.clamp(5, 12 * 60),
        kind: b.kind,
        projectId: b.projectId,
      );
    }).toList();

    final template = DailyTemplate(
      id: 'tpl_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      slots: slots,
    );
    await saveTemplate(template);
    return template;
  }

  // Helper to get current profile
  UserProfile? get currentUserProfile => userBox.get('current_user');

  Future<void> clearAllData() async {
    try {
      await projectsBox.clear();
      await ideasBox.clear();
      await winsBox.clear();
      await timeBlocksBox.clear();
      await templatesBox.clear();
      await userBox.clear();
      // We don't clear settings because that has things like 'hasSeenOnboarding'
      // and we want to keep the user's preferred theme etc.
      debugPrint('Local data cleared successfully.');
    } catch (e) {
      debugPrint('Error clearing local data: $e');
      rethrow;
    }
  }

  Future<void> initializeDefaultData() async {
    if (projectsBox.isNotEmpty) return;

    final defaultProjects = [
      Project(
        id: 'tutorial_1',
        name: 'Welcome to Polyflow! 🚀',
        description: 'This is your first bubble. Tap it to see how tasks work!',
        tags: ['Tutorial'],
        status: ProjectStatus.active,
        linkedIdeaIds: [],
        colorValue: 0xFF00E5FF, // Cyan Accent
        mood: 'Excited',
        x: 50,
        y: 150,
        emoji: '🚀',
        category: 'General',
        todos: [
          TodoItem(
            id: 'todo_1',
            title: 'Learn the basics',
            microTasks: [
              MicroTask(id: 'mt_1', title: 'Tap a bubble to open details'),
              MicroTask(id: 'mt_2', title: 'Drag a bubble to move it'),
              MicroTask(id: 'mt_3', title: 'Turn on Gravity to focus'),
            ],
          ),
        ],
      ),
      Project(
        id: 'tutorial_2',
        name: 'Your Vision Board 🎨',
        description: 'Use this bubble to track your creative ideas and inspirations.',
        tags: ['Creative'],
        status: ProjectStatus.active,
        linkedIdeaIds: [],
        colorValue: 0xFFAA00FF, // Purple Accent
        mood: 'Creative',
        x: 200,
        y: 350,
        emoji: '🎨',
        category: 'General',
        todos: [
          TodoItem(
            id: 'todo_2',
            title: 'First Creative Project',
            microTasks: [
              MicroTask(id: 'mt_4', title: 'Add a new micro-task'),
              MicroTask(id: 'mt_5', title: 'Change this bubble\'s color'),
            ],
          ),
        ],
      ),
    ];

    for (final project in defaultProjects) {
      await updateProject(project);
    }
  }
}
