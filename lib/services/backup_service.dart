import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'hive_service.dart';
import '../models/project.dart';
import '../models/idea_note.dart';
import '../models/wins_vault_entry.dart';
import '../models/time_block.dart';
import '../models/daily_template.dart';
import '../models/app_settings.dart';
import '../models/user_profile.dart';

class BackupService {
  final HiveService _hiveService = HiveService();

  Future<void> createBackup() async {
    try {
      final Map<String, dynamic> backupData = {
        'version': 1,
        'timestamp': DateTime.now().toIso8601String(),
        'projects': _hiveService.projectsBox.values.map((p) => p.toJson()).toList(),
        'ideas': _hiveService.ideasBox.values.map((i) => i.toJson()).toList(),
        'wins': _hiveService.winsBox.values.map((w) => w.toJson()).toList(),
        'time_blocks': _hiveService.timeBlocksBox.values.map((t) => t.toJson()).toList(),
        'daily_templates':
            _hiveService.templatesBox.values.map((t) => t.toJson()).toList(),
        'settings': _hiveService.settings.toJson(),
        'profile': _hiveService.currentUserProfile?.toJson(),
      };

      final String jsonString = jsonEncode(backupData);
      final Directory tempDir = await getTemporaryDirectory();
      final String fileName =
          'bubble_backup_${DateTime.now().millisecondsSinceEpoch}.json';
      final File backupFile = File('${tempDir.path}/$fileName');

      await backupFile.writeAsString(jsonString);

      await SharePlus.instance.share(
        ShareParams(
          text: 'Keep this file safe to restore your Bubble data later.',
          subject: 'Bubble Data Backup',
          files: [XFile(backupFile.path)],
        ),
      );
    } catch (e) {
      debugPrint('Backup Error: $e');
      rethrow;
    }
  }

  Future<bool> restoreBackup() async {
    try {
      final FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result == null || result.files.single.path == null) return false;

      final File file = File(result.files.single.path!);
      final String jsonString = await file.readAsString();
      final Map<String, dynamic> backupData = jsonDecode(jsonString);

      if (backupData['projects'] != null) {
        await _hiveService.projectsBox.clear();
        for (var p in backupData['projects']) {
          final project = Project.fromJson(Map<String, dynamic>.from(p));
          await _hiveService.projectsBox.put(project.id, project);
        }
      }

      if (backupData['ideas'] != null) {
        await _hiveService.ideasBox.clear();
        for (var i in backupData['ideas']) {
          final idea = IdeaNote.fromJson(Map<String, dynamic>.from(i));
          await _hiveService.ideasBox.put(idea.id, idea);
        }
      }

      if (backupData['wins'] != null) {
        await _hiveService.winsBox.clear();
        for (var w in backupData['wins']) {
          final win = WinsVaultEntry.fromJson(Map<String, dynamic>.from(w));
          await _hiveService.winsBox.put(win.id, win);
        }
      }

      if (backupData['time_blocks'] != null) {
        await _hiveService.timeBlocksBox.clear();
        for (var t in backupData['time_blocks']) {
          final block = TimeBlock.fromJson(Map<String, dynamic>.from(t));
          await _hiveService.timeBlocksBox.put(block.id, block);
        }
      }

      if (backupData['daily_templates'] != null) {
        await _hiveService.templatesBox.clear();
        for (var t in backupData['daily_templates']) {
          final template = DailyTemplate.fromJson(Map<String, dynamic>.from(t));
          await _hiveService.templatesBox.put(template.id, template);
        }
      }

      if (backupData['settings'] != null) {
        final settings = AppSettings.fromJson(Map<String, dynamic>.from(backupData['settings']));
        await _hiveService.updateSettings(settings);
      }

      if (backupData['profile'] != null) {
        final profile = UserProfile.fromJson(Map<String, dynamic>.from(backupData['profile']));
        await _hiveService.userBox.put('current_user', profile);
      }

      return true;
    } catch (e) {
      debugPrint('Restore Error: $e');
      return false;
    }
  }
}
