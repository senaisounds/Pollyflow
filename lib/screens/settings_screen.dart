import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/hive_service.dart';
import '../services/auth_service.dart';
import '../models/app_settings.dart';
import '../theme/ambient_glass_mood.dart';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/ambient_mood_picker.dart';
import '../services/backup_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _handleUpdate(BuildContext context, HiveService service, AppSettings settings) async {
    try {
      await service.updateSettings(settings);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save setting'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _handleBackup(BuildContext context) async {
    try {
      final backup = BackupService();
      await backup.createBackup();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to create backup')),
        );
      }
    }
  }

  void _handleRestore(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Restore from Backup?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will overwrite ALL current data on this device with the data from the backup file. This cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('CANCEL')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('RESTORE', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final backup = BackupService();
        final success = await backup.restoreBackup();
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(success ? 'Restore successful! Restarting...' : 'Restore failed'),
              backgroundColor: success ? Colors.teal : Colors.redAccent,
            ),
          );
          if (success) {
            // Force a rebuild of the entire app
            // In a real app, you might want a more elegant restart
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to restore backup')),
          );
        }
      }
    }
  }

  void _confirmClearData(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Clear All Local Data?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will remove all bubbles and tasks from this device. If you are signed in, they will be restored next time you sync. This is useful for fixing database issues.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
            onPressed: () async {
              final hive = Provider.of<HiveService>(context, listen: false);
              try {
                Navigator.pop(context); // Close dialog
                await hive.clearAllData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Local data cleared.')),
                  );
                }
              } catch (e) {
                // Error handled in service
              }
            },
            child: const Text('Clear Local Data', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Delete Account?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently delete your account and all your synced bubbles, ideas, and wins. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () async {
              final auth = Provider.of<AuthService>(context, listen: false);
              try {
                // Show loading
                Navigator.pop(context); // Close dialog
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Deleting account...')),
                );
                
                await auth.deleteAccount();
                
                if (context.mounted) {
                  Navigator.pop(context); // Go back to Home
                  // Auth state change will handle navigation to AuthScreen
                }
              } catch (e) {
                // Error already handled in AuthService/ErrorService
              }
            },
            child: const Text('Delete Permanently', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _sendFeedback() async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'feedback@polyflow.app',
      queryParameters: {
        'subject': 'Bubble Feedback (Beta)',
      },
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hiveService = Provider.of<HiveService>(context);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const BrandLogo(size: 28),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ValueListenableBuilder(
        valueListenable: hiveService.settingsBox.listenable(),
        builder: (context, box, _) {
          final settings = hiveService.settings;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              _buildSectionHeader('Ambient Glass Mood'),
              const SizedBox(height: 8),
              Text(
                'Shift backdrop, accent tint, and glass highlights',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.45), fontSize: 12),
              ),
              const SizedBox(height: 14),
              AmbientMoodPicker(
                selectedId: AmbientGlassMoodIdX.fromStorage(settings.ambientMoodId),
                onSelected: (mood) {
                  AmbientGlass.apply(mood);
                  _handleUpdate(
                    context,
                    hiveService,
                    settings.copyWith(ambientMoodId: mood.id.storageId),
                  );
                },
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Visual Modes'),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Satellite Mode',
                subtitle: 'Show orbiting ideas around bubbles',
                value: settings.satelliteMode,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(satelliteMode: value));
                },
              ),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Dynamic Sizing',
                subtitle: 'Bubbles grow based on task count',
                value: settings.dynamicSizing,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(dynamicSizing: value));
                },
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Animations & Sound'),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Floating Animations',
                subtitle: 'Enable the gentle up/down movement',
                value: settings.floatingAnimations,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(floatingAnimations: value));
                },
              ),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Background Glow',
                subtitle: 'Show colorful glow behind bubbles',
                value: settings.showBackgroundGlow,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(showBackgroundGlow: value));
                },
              ),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Check-off Chime',
                subtitle: 'Gentle Web chime when you complete a box (off by default)',
                value: settings.checkOffSounds,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(checkOffSounds: value));
                },
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Accessibility'),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'OpenDyslexic Font',
                subtitle: 'Use a font designed for readability',
                value: settings.useOpenDyslexic,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(useOpenDyslexic: value));
                },
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Backup & Restore'),
              const SizedBox(height: 16),
          ListTile(
            tileColor: Colors.white.withValues(alpha: 0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
            leading: const Icon(Icons.upload_file, color: Colors.tealAccent),
            title: const Text('Backup Data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: const Text('Export your projects to a file', style: TextStyle(color: Colors.white54, fontSize: 12)),
            onTap: () => _handleBackup(context),
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: Colors.white.withValues(alpha: 0.05),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
                leading: const Icon(Icons.file_download_outlined, color: Colors.tealAccent),
                title: const Text('Restore Data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('Import projects from a backup file', style: TextStyle(color: Colors.white54, fontSize: 12)),
                onTap: () => _handleRestore(context),
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Support'),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.white.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
                leading: const Icon(Icons.mail_outline, color: Colors.tealAccent),
                title: const Text(
                  'Send Feedback',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Have an idea or found a bug?',
                  style: TextStyle(color: Colors.white54, fontSize: 12),
                ),
                onTap: _sendFeedback,
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Account'),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.white.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
                ),
                leading: const Icon(Icons.logout, color: Colors.amberAccent),
                title: const Text(
                  'Sign Out',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  final auth = Provider.of<AuthService>(context, listen: false);
                  await auth.signOut();
                  if (context.mounted) {
                    Navigator.pop(context); // Back to Home, which will redirect to Auth
                  }
                },
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Danger Zone'),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.orange.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.orange.withValues(alpha: 0.1)),
                ),
                leading: const Icon(Icons.refresh, color: Colors.orangeAccent),
                title: const Text(
                  'Clear Local Data',
                  style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Fix database issues by resetting local storage',
                  style: TextStyle(color: Colors.orangeAccent, fontSize: 12),
                ),
                onTap: () => _confirmClearData(context),
              ),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.red.withValues(alpha: 0.05),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.red.withValues(alpha: 0.1)),
                ),
                leading: const Icon(Icons.delete_forever, color: Colors.redAccent),
                title: const Text(
                  'Delete Account',
                  style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'Permanently delete your account and all data',
                  style: TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
                onTap: () => _confirmDeleteAccount(context),
              ),
              const SizedBox(height: 32),
              _buildSectionHeader('Debug'),
              const SizedBox(height: 16),
              _buildSettingTile(
                context,
                title: 'Show Onboarding',
                subtitle: 'See the welcome screens again next time you open the app',
                value: !settings.hasSeenOnboarding,
                onChanged: (value) {
                  _handleUpdate(context, hiveService, settings.copyWith(hasSeenOnboarding: !value));
                },
              ),
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: Colors.white54,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.purpleAccent,
          ),
        ],
      ),
    );
  }
}

