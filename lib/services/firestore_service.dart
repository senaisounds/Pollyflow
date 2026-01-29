import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/project.dart';
import '../models/idea_note.dart';
import '../models/circle.dart';
import '../models/user_profile.dart';
import '../models/wins_vault_entry.dart';
import '../models/todo_item.dart';
import '../models/micro_task.dart';
import 'error_service.dart';

class FirestoreService {
  FirebaseFirestore? get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  // Projects Collection
  CollectionReference? get _projectsRef => _db?.collection('projects');
  CollectionReference? get _ideasRef => _db?.collection('ideas');
  CollectionReference? get _badgesRef => _db?.collection('badges');
  CollectionReference? get _circlesRef => _db?.collection('circles');
  CollectionReference? get _winsRef => _db?.collection('wins');
  CollectionReference? get _usersRef => _db?.collection('users');

  Future<void> saveProject(Project project, String userId) async {
    try {
      final ref = _projectsRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot save project. Firebase not initialized.');
        return;
      }
      
      await ref.doc(project.id).set({
        'id': project.id,
        'userId': userId,
        'name': project.name,
        'description': project.description,
        'tags': project.tags,
        'status': project.status.name, // Store enum as name string
        'linkedIdeaIds': project.linkedIdeaIds,
        'colorValue': project.colorValue,
        'mood': project.mood,
        'x': project.x,
        'y': project.y,
        'emoji': project.emoji,
        'category': project.category,
        'todos': project.todos.map((todo) => {
          'id': todo.id,
          'title': todo.title,
          'isCompleted': todo.isCompleted,
          'dueDate': todo.dueDate?.toIso8601String(),
          'timeOfDay': todo.timeOfDay.name,
          'microTasks': todo.microTasks.map((mt) => {
            'id': mt.id,
            'title': mt.title,
            'isCompleted': mt.isCompleted,
          }).toList(),
        }).toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ErrorService.handle(e, context: 'SaveProject');
      rethrow; // Optional: rethrow if calling UI needs to know
    }
  }

  Future<void> deleteProject(String projectId, String userId) async {
    try {
      final ref = _projectsRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot delete project. Firebase not initialized.');
        return;
      }
      await ref.doc(projectId).delete();
    } catch (e) {
      ErrorService.handle(e, context: 'DeleteProject');
      rethrow;
    }
  }

  Stream<List<Project>> getUserProjects(String userId) {
    final ref = _projectsRef;
    if (ref == null) {
      debugPrint('FirestoreService: Cannot get projects stream. Firebase not initialized.');
      return Stream.value([]);
    }

    return ref
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Handle status string to enum conversion
        ProjectStatus status = ProjectStatus.active;
        if (data['status'] is String) {
          status = ProjectStatus.values.firstWhere(
            (e) => e.name == data['status'],
            orElse: () => ProjectStatus.active,
          );
        } else if (data['status'] is int) {
          // Fallback for old data stored as index
          status = ProjectStatus.values[data['status'] as int];
        }

        return Project(
          id: data['id'],
          name: data['name'],
          description: data['description'] ?? '',
          tags: List<String>.from(data['tags'] ?? []),
          status: status,
          linkedIdeaIds: List<String>.from(data['linkedIdeaIds'] ?? []),
          colorValue: data['colorValue'] ?? 0xFF000000,
          mood: data['mood'] ?? 'Neutral',
          x: (data['x'] ?? 0.0).toDouble(),
          y: (data['y'] ?? 0.0).toDouble(),
          emoji: data['emoji'] ?? '🚀',
          category: data['category'] ?? 'General',
          todos: (data['todos'] as List<dynamic>?)?.map((todoData) {
            TimeOfDayCategory timeOfDay = TimeOfDayCategory.anytime;
            if (todoData['timeOfDay'] != null) {
              timeOfDay = TimeOfDayCategory.values.firstWhere(
                (e) => e.name == todoData['timeOfDay'],
                orElse: () => TimeOfDayCategory.anytime,
              );
            }

            return TodoItem(
              id: todoData['id'],
              title: todoData['title'],
              isCompleted: todoData['isCompleted'] ?? false,
              dueDate: todoData['dueDate'] != null ? DateTime.parse(todoData['dueDate']) : null,
              timeOfDay: timeOfDay,
              microTasks: (todoData['microTasks'] as List<dynamic>?)?.map((mtData) {
                final Map<String, dynamic> m = Map<String, dynamic>.from(mtData as Map);
                return MicroTask(
                  id: m['id'] as String,
                  title: m['title'] as String,
                  isCompleted: m['isCompleted'] as bool? ?? false,
                );
              }).toList().cast<MicroTask>() ?? [],
            );
          }).toList() ?? [],
        );
      }).toList();
    }).handleError((error) {
       ErrorService.handle(error, context: 'GetUserProjects Stream');
       return <Project>[]; // Return empty list on error
    });
  }

  // IdeaNotes
  Future<void> saveIdea(IdeaNote idea, String userId) async {
    try {
      final ref = _ideasRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot save idea. Firebase not initialized.');
        return;
      }
      await ref.doc(idea.id).set({
        'id': idea.id,
        'userId': userId,
        'content': idea.content,
        'createdAt': idea.createdAt.toIso8601String(),
        'projectId': idea.projectId,
        'audioUrl': idea.audioUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ErrorService.handle(e, context: 'SaveIdea');
    }
  }

  Stream<List<IdeaNote>> getUserIdeas(String userId) {
    final ref = _ideasRef;
    if (ref == null) {
      debugPrint('FirestoreService: Cannot get ideas stream. Firebase not initialized.');
      return Stream.value([]);
    }
    return ref.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return IdeaNote(
          id: data['id'],
          content: data['content'],
          createdAt: DateTime.parse(data['createdAt']),
          projectId: data['projectId'],
          audioUrl: data['audioUrl'],
        );
      }).toList();
    });
  }

  // User Profile
  Future<void> saveUserProfile(UserProfile profile) async {
    try {
      final ref = _usersRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot save user profile. Firebase not initialized.');
        return;
      }
      await ref.doc(profile.id).set({
        'id': profile.id,
        'email': profile.email,
        'displayName': profile.displayName,
        'photoUrl': profile.photoUrl,
        'currentStreak': profile.currentStreak,
        'totalPoints': profile.totalPoints,
        'unlockedBadgeIds': profile.unlockedBadgeIds,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ErrorService.handle(e, context: 'SaveUserProfile');
    }
  }

  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final ref = _usersRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot get user profile. Firebase not initialized.');
        return null;
      }
      final doc = await ref.doc(userId).get();
      if (!doc.exists) return null;
      final data = doc.data() as Map<String, dynamic>;
      return UserProfile(
        id: data['id'],
        email: data['email'],
        displayName: data['displayName'],
        photoUrl: data['photoUrl'],
        currentStreak: data['currentStreak'] ?? 0,
        totalPoints: data['totalPoints'] ?? 0,
        unlockedBadgeIds: List<String>.from(data['unlockedBadgeIds'] ?? []),
      );
    } catch (e) {
      ErrorService.handle(e, context: 'GetUserProfile');
      return null;
    }
  }

  // Wins Vault
  Future<void> saveWin(WinsVaultEntry win, String userId) async {
    try {
      final ref = _winsRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot save win. Firebase not initialized.');
        return;
      }
      await ref.doc(win.id).set({
        'id': win.id,
        'userId': userId,
        'title': win.title,
        'description': win.description,
        'date': win.date.toIso8601String(),
        'imageUrl': win.imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ErrorService.handle(e, context: 'SaveWin');
    }
  }

  Stream<List<WinsVaultEntry>> getUserWins(String userId) {
    final ref = _winsRef;
    if (ref == null) {
      debugPrint('FirestoreService: Cannot get wins stream. Firebase not initialized.');
      return Stream.value([]);
    }
    return ref.where('userId', isEqualTo: userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return WinsVaultEntry(
          id: data['id'],
          title: data['title'],
          description: data['description'],
          date: DateTime.parse(data['date']),
          imageUrl: data['imageUrl'],
        );
      }).toList();
    });
  }

  // Circles (Public/Shared)
  Future<void> saveCircle(Circle circle) async {
    try {
      final ref = _circlesRef;
      if (ref == null) {
        debugPrint('FirestoreService: Cannot save circle. Firebase not initialized.');
        return;
      }
      await ref.doc(circle.id).set({
        'id': circle.id,
        'name': circle.name,
        'description': circle.description,
        'memberCount': circle.memberCount,
        'imageUrl': circle.imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      ErrorService.handle(e, context: 'SaveCircle');
    }
  }

  Stream<List<Circle>> getPublicCircles() {
    final ref = _circlesRef;
    if (ref == null) {
      debugPrint('FirestoreService: Cannot get public circles. Firebase not initialized.');
      return Stream.value([]);
    }
    return ref.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Circle(
          id: data['id'],
          name: data['name'],
          description: data['description'],
          memberCount: data['memberCount'] ?? 0,
          imageUrl: data['imageUrl'],
        );
      }).toList();
    });
  }

  // Delete All User Data (Apple App Store Requirement)
  Future<void> deleteUserData(String userId) async {
    try {
      final batch = _db?.batch();
      if (batch == null) {
        debugPrint('FirestoreService: Cannot delete user data. Firebase not initialized.');
        return;
      }

      // 1. Delete Projects
      final projects = await _projectsRef?.where('userId', isEqualTo: userId).get();
      projects?.docs.forEach((doc) => batch.delete(doc.reference));

      // 2. Delete Ideas
      final ideas = await _ideasRef?.where('userId', isEqualTo: userId).get();
      ideas?.docs.forEach((doc) => batch.delete(doc.reference));

      // 3. Delete Wins
      final wins = await _winsRef?.where('userId', isEqualTo: userId).get();
      wins?.docs.forEach((doc) => batch.delete(doc.reference));

      // 4. Delete Profile
      final profile = _usersRef?.doc(userId);
      if (profile != null) batch.delete(profile);

      await batch.commit();
    } catch (e) {
      ErrorService.handle(e, context: 'DeleteUserData');
      rethrow;
    }
  }
}

