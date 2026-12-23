import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';
import '../models/project.dart';
import '../models/todo_item.dart';
import '../models/micro_task.dart';
import '../services/hive_service.dart';
import '../widgets/project_bubble.dart';
import '../widgets/brand_logo.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'project_detail_screen.dart';
import 'settings_screen.dart';
import '../widgets/folder_bubble.dart';
import '../widgets/dynamic_background.dart';
import '../widgets/liquid_glass/liquid_glass.dart';
import '../services/haptic_service.dart';
import '../services/braindump_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  bool _gravityEnabled = false;
  String? _draggedBubbleId;
  late Ticker _ticker;
  final Map<String, Offset> _velocities = {};
  final Map<String, Offset> _projectPositions = {};
  Size _lastStackSize = Size.zero;
  
  late String _selectedCategory;
  
  @override
  void initState() {
    super.initState();
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final categories = hiveService.settings.categories;
    _selectedCategory = categories.isNotEmpty ? categories.first : 'General';
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    if (_gravityEnabled) {
      // Save positions one last time
      final hiveService = Provider.of<HiveService>(context, listen: false);
      for (final entry in _projectPositions.entries) {
        final project = hiveService.projectsBox.get(entry.key);
        if (project != null) {
          _updateProjectPosition(project, entry.value.dx, entry.value.dy);
        }
      }
    }
    _ticker.dispose();
    super.dispose();
  }

  double _getBubbleSize(Project project) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;
    
    if (!settings.dynamicSizing) return 120.0;
    
    final incompleteTasks = project.todos.where((t) => !t.isCompleted).length;
    final completedTasks = project.todos.length - incompleteTasks;
    
    final complexityScore = (incompleteTasks * 2.0) + 
                            (project.linkedIdeaIds.length * 1.5) + 
                            (project.tags.length * 1.0) + 
                            (completedTasks * 0.5);
    
    return (100 + (sqrt(complexityScore) * 35)).clamp(100.0, 300.0);
  }

  void _onTick(Duration elapsed) {
    if (!_gravityEnabled) return;

    final hiveService = Provider.of<HiveService>(context, listen: false);
    
    if (_selectedCategory == 'All Folders') {
      // Logic for Folder Bubbles
      final categories = hiveService.settings.categories;
      if (_lastStackSize == Size.zero) return;
      final size = _lastStackSize;

      for (final category in categories) {
        final folderId = 'folder_$category';
        Offset velocity = _velocities[folderId] ?? Offset.zero;
        Offset position = _projectPositions[folderId] ?? Offset(100, 100); // Default
        
        // Simple gravity and bounce for folders
        velocity = Offset(velocity.dx, velocity.dy + 1.2) * 0.98;
        double newX = position.dx + velocity.dx;
        double newY = position.dy + velocity.dy;

        final folderSize = _getFolderSize(category);

        if (newY > size.height - folderSize) {
          newY = size.height - folderSize;
          velocity = Offset(velocity.dx, velocity.dy * -0.4);
          if (velocity.dy.abs() > 2.0) HapticService.light();
        }
        if (newX < 0 || newX > size.width - folderSize) {
          velocity = Offset(velocity.dx * -0.4, velocity.dy);
          newX = newX.clamp(0, size.width - folderSize);
          if (velocity.dx.abs() > 2.0) HapticService.light();
        }

        _velocities[folderId] = velocity;
        _projectPositions[folderId] = Offset(newX, newY);
      }
    } else {
      final projects = hiveService.projectsBox.values
          .where((p) => p.status != ProjectStatus.completed && p.category == _selectedCategory)
          .toList();

      if (projects.isEmpty) return;

      if (_lastStackSize == Size.zero) return;
      final size = _lastStackSize;
      
      const double gravity = 1.2;
      const double friction = 0.98;
      const double bounce = -0.4;
      const double magnetism = 0.05; // Strength of attraction between related bubbles

      for (int i = 0; i < projects.length; i++) {
        final project = projects[i];
        if (project.id == _draggedBubbleId) continue;
        
        final bubbleSize = _getBubbleSize(project);
        Offset velocity = _velocities[project.id] ?? Offset.zero;
        Offset position = _projectPositions[project.id] ?? Offset(project.x, project.y);
        
        // 1. Apply magnetism (Management: Related bubbles pull together)
        for (int j = 0; j < projects.length; j++) {
          if (i == j) continue;
          final other = projects[j];
          
          // Check for shared tags
          bool sharedTags = project.tags.any((tag) => other.tags.contains(tag));
          if (sharedTags) {
            final otherPos = _projectPositions[other.id] ?? Offset(other.x, other.y);
            final direction = otherPos - position;
            if (direction.distance > 50) { // Don't pull if already overlapping
              velocity += (direction / direction.distance) * magnetism;
            }
          }
        }

        // 2. Apply gravity
        velocity = Offset(velocity.dx, velocity.dy + gravity);
        
        // 3. Apply friction
        velocity = velocity * friction;

        double newX = position.dx + velocity.dx;
        double newY = position.dy + velocity.dy;

        // 4. Boundary Collisions
        if (newY > size.height - bubbleSize) {
          newY = size.height - bubbleSize;
          if (velocity.dy.abs() > 2.0) HapticService.light();
          velocity = Offset(velocity.dx, velocity.dy * bounce);
          if (velocity.dy.abs() < 1.0) velocity = Offset(velocity.dx, 0);
        }
        if (newY < 0) {
          newY = 0;
          if (velocity.dy.abs() > 2.0) HapticService.light();
          velocity = Offset(velocity.dx, velocity.dy * bounce);
        }
        if (newX < 0) {
          newX = 0;
          if (velocity.dx.abs() > 2.0) HapticService.light();
          velocity = Offset(velocity.dx * bounce, velocity.dy);
        } else if (newX > size.width - bubbleSize) {
          newX = size.width - bubbleSize;
          if (velocity.dx.abs() > 2.0) HapticService.light();
          velocity = Offset(velocity.dx * bounce, velocity.dy);
        }

        _velocities[project.id] = velocity;
        _projectPositions[project.id] = Offset(newX, newY);
      }
    }

    setState(() {});
  }

  double _getFolderSize(String category) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final projects = hiveService.projectsBox.values
        .where((p) => p.category == category && p.status != ProjectStatus.completed)
        .toList();
    
    if (projects.isEmpty) return 120.0;

    double totalComplexity = 0;
    for (final project in projects) {
      final incompleteTasks = project.todos.where((t) => !t.isCompleted).length;
      final completedTasks = project.todos.length - incompleteTasks;
      totalComplexity += (incompleteTasks * 2.0) + 
                         (project.linkedIdeaIds.length * 1.5) + 
                         (project.tags.length * 1.0) + 
                         (completedTasks * 0.5);
    }

    return (120 + (sqrt(totalComplexity) * 25)).clamp(120.0, 350.0);
  }

  void _toggleGravity(bool enabled) {
    if (_gravityEnabled == enabled) return;

    if (enabled) {
      HapticService.medium();
      final hiveService = Provider.of<HiveService>(context, listen: false);
      final random = Random();

      if (_selectedCategory == 'All Folders') {
        final categories = hiveService.settings.categories;
        for (int i = 0; i < categories.length; i++) {
          final folderId = 'folder_${categories[i]}';
          if (!_projectPositions.containsKey(folderId)) {
            _projectPositions[folderId] = Offset(
              50.0 + (i * 100.0) % 200, 
              100.0 + (i * 150.0) % 300
            );
          }
          _velocities[folderId] = Offset((random.nextDouble() - 0.5) * 2, 0);
        }
      } else {
        // Initialize project positions and give them a tiny bit of random horizontal velocity
        final projects = hiveService.projectsBox.values
            .where((p) => p.status != ProjectStatus.completed && p.category == _selectedCategory)
            .toList();
        
        for (final project in projects) {
          _projectPositions[project.id] = Offset(project.x, project.y);
          _velocities[project.id] = Offset((random.nextDouble() - 0.5) * 2, 0);
        }
      }
      _ticker.start();
    } else {
      // Saving positions back to Hive when disabling gravity
      final hiveService = Provider.of<HiveService>(context, listen: false);
      for (final entry in _projectPositions.entries) {
        final project = hiveService.projectsBox.get(entry.key);
        if (project != null) {
          _updateProjectPosition(project, entry.value.dx, entry.value.dy);
        }
      }
      _ticker.stop();
      _velocities.clear();
      _projectPositions.clear();
    }
    
    setState(() {
      _gravityEnabled = enabled;
    });
  }

  void _addNewProject() {
    HapticService.light();
    // Show dialog to add project
    showDialog(
      context: context,
      builder: (context) {
        final nameController = TextEditingController();
        return AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Text('New Bubble in $_selectedCategory', style: const TextStyle(color: Colors.white)),
          content: TextField(
            controller: nameController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Project Name',
              hintStyle: TextStyle(color: Colors.white24),
            ),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  _createProject(nameController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _deleteCurrentCategory() {
    if (_selectedCategory == 'All Folders' || _selectedCategory == 'General') return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text('Delete Page "$_selectedCategory"?', style: const TextStyle(color: Colors.white)),
        content: const Text(
          'This will remove this page. Any bubbles inside will be moved to the General page.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final hiveService = Provider.of<HiveService>(context, listen: false);
              await hiveService.deleteCategory(_selectedCategory);
              setState(() {
                _selectedCategory = 'All Folders';
              });
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Page deleted. Bubbles moved to General.'),
                    backgroundColor: Colors.orangeAccent,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _renameCurrentCategory() {
    final nameController = TextEditingController(text: _selectedCategory);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Rename Bubble Page', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Page Name',
            hintStyle: TextStyle(color: Colors.white24),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && nameController.text != _selectedCategory) {
                final newName = nameController.text;
                final hiveService = Provider.of<HiveService>(context, listen: false);
                await hiveService.renameCategory(_selectedCategory, newName);
                setState(() {
                  _selectedCategory = newName;
                });
                if (context.mounted) {
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Rename'),
          ),
        ],
      ),
    );
  }

  void _createProject(String name) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    
    // Random initial position
    final random = Random();
    final double x = random.nextDouble() * (MediaQuery.of(context).size.width - 100);
    final double y = random.nextDouble() * (MediaQuery.of(context).size.height - 300);

    // Generate a vibrant random color from a wide spectrum
    final double hue = random.nextDouble() * 360; // Full color wheel
    final color = HSVColor.fromAHSV(1.0, hue, 0.65, 0.9).toColor();

    final emojis = ['🚀', '🎨', '💻', '📝', '🎧', '⚡️', '🌟', '🎸', '🕹️', '🧪', '🔥', '💎', '🌈', '🧠', '💡'];
    final emoji = emojis[random.nextInt(emojis.length)];

    final String projectCategory = _selectedCategory == 'All Folders' 
        ? (hiveService.settings.categories.isNotEmpty ? hiveService.settings.categories.first : 'General')
        : _selectedCategory;

    final newProject = Project(
      id: const Uuid().v4(),
      name: name,
      description: '',
      tags: [],
      status: ProjectStatus.active,
      linkedIdeaIds: [],
      colorValue: color.value,
      mood: 'Excited',
      x: x,
      y: y,
      emoji: emoji,
      category: projectCategory,
    );

    hiveService.updateProject(newProject);
  }

  void _deleteProject(Project project) {
    HapticService.medium();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text('Delete "${project.name}"?', style: const TextStyle(color: Colors.white)),
        content: const Text(
          'This will permanently remove this bubble and all its tasks. This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final hiveService = Provider.of<HiveService>(context, listen: false);
              await hiveService.deleteProject(project.id);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${project.name}" bubble popped!'),
                    backgroundColor: Colors.redAccent,
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _updateProjectPosition(Project project, double x, double y) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final updatedProject = project.copyWith(x: x, y: y);
    hiveService.updateProject(updatedProject);
  }

  void _showBrainDumpDialog() {
    final controller = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      barrierDismissible: !isLoading,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: Row(
            children: [
              const Icon(Icons.psychology, color: Colors.tealAccent),
              const SizedBox(width: 12),
              const Text('AI Brain Dump', style: TextStyle(color: Colors.white, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Type everything on your mind. Don\'t worry about spelling or order. Let AI sort the chaos.',
                style: TextStyle(color: Colors.white54, fontSize: 13),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                maxLines: 5,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'e.g. I need to fix the sink and maybe get some paint for the kitchen walls...',
                  hintStyle: const TextStyle(color: Colors.white24),
                  fillColor: Colors.white.withOpacity(0.05),
                  filled: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                ),
              ),
              if (isLoading)
                const Padding(
                  padding: EdgeInsets.only(top: 20),
                  child: CircularProgressIndicator(color: Colors.tealAccent),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.tealAccent, foregroundColor: Colors.black),
              onPressed: isLoading ? null : () async {
                if (controller.text.isEmpty) return;
                
                setDialogState(() => isLoading = true);
                
                final service = BrainDumpService();
                final result = await service.processChaos(controller.text);
                
                if (!context.mounted) return;
                
                final hiveService = Provider.of<HiveService>(context, listen: false);
                
                final newProject = Project(
                  id: const Uuid().v4(),
                  name: result.projectName,
                  description: result.description,
                  tags: ['AI-Dump'],
                  status: ProjectStatus.active,
                  linkedIdeaIds: [],
                  colorValue: Colors.tealAccent.value,
                  mood: 'Organized',
                  x: 100,
                  y: 100,
                  emoji: '🧠',
                  category: _selectedCategory == 'All Folders' ? 'General' : _selectedCategory,
                  todos: result.microTasks.map((t) => TodoItem(
                    id: const Uuid().v4(),
                    title: 'Finish: ${result.projectName}',
                    microTasks: result.microTasks.map((mt) => MicroTask(
                      id: const Uuid().v4(),
                      title: mt,
                    )).toList(),
                  )).take(1).toList(), // Wrap all AI tasks into one primary TODO for now
                );

                await hiveService.updateProject(newProject);
                HapticService.success();
                
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Chaos sorted! Created "${result.projectName}"'),
                      backgroundColor: Colors.teal,
                    ),
                  );
                }
              },
              child: const Text('Sort My Chaos', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hiveService = Provider.of<HiveService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const BrandLogo(size: 28),
              const SizedBox(width: 8),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.5,
                child: Theme(
                  data: Theme.of(context).copyWith(
                    canvasColor: Colors.black87,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      value: _selectedCategory,
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white70, size: 20),
                      items: [
                        'All Folders',
                        ...hiveService.settings.categories,
                      ].map((String category) {
                        return DropdownMenuItem<String>(
                          value: category,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (category != 'All Folders' && _selectedCategory != 'All Folders' && category == _selectedCategory)
                                const Padding(
                                  padding: EdgeInsets.only(right: 4),
                                  child: Icon(Icons.chevron_right, size: 14, color: Colors.white38),
                                ),
                              Flexible(
                                child: Text(
                                  category.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.2,
                                    color: category == 'All Folders' ? Colors.tealAccent : Colors.white,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null && newValue != _selectedCategory) {
                          HapticService.medium();
                          setState(() {
                            _selectedCategory = newValue;
                            // Reset gravity states if switching pages
                            if (_gravityEnabled) {
                              _toggleGravity(false);
                            }
                          });
                        }
                      },
                    ),
                  ),
                ),
              ),
              if (_selectedCategory != 'All Folders') ...[
                const SizedBox(width: 4),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.edit, size: 16, color: Colors.white38),
                  onPressed: _renameCurrentCategory,
                  tooltip: 'Rename Page',
                ),
                const SizedBox(width: 8),
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.delete_outline, size: 16, color: Colors.white38),
                  onPressed: _deleteCurrentCategory,
                  tooltip: 'Delete Page',
                ),
              ],
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ValueListenableBuilder(
        valueListenable: hiveService.projectsBox.listenable(),
        builder: (context, Box<Project> box, _) {
          final isAllFolders = _selectedCategory == 'All Folders';
          final categories = hiveService.settings.categories;
          final projects = box.values
              .where((p) => p.status != ProjectStatus.completed && p.category == _selectedCategory)
              .toList();

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            child: KeyedSubtree(
              key: ValueKey(_selectedCategory),
              child: _buildHomeBody(isAllFolders, categories, projects),
            ),
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (_selectedCategory != 'All Folders')
            LiquidGlassFab(
              icon: Icons.psychology_rounded,
              accent: Colors.tealAccent,
              onPressed: () {
                HapticService.light();
                _showBrainDumpDialog();
              },
            ),
          if (_selectedCategory != 'All Folders') const SizedBox(height: 14),
          LiquidGlassFab(
            icon: Icons.add_rounded,
            onPressed: () {
              HapticService.medium();
              if (_selectedCategory == 'All Folders') {
                _addNewCategory();
              } else {
                _addNewProject();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildHomeBody(bool isAllFolders, List<String> categories, List<Project> projects) {
    if (!isAllFolders && projects.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: LiquidGlassCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bubble_chart,
                    size: 48, color: LiquidGlassTokens.accent),
                const SizedBox(height: 14),
                Text(
                  'No projects in $_selectedCategory yet',
                  textAlign: TextAlign.center,
                  style: LiquidGlassTokens.title(),
                ),
                const SizedBox(height: 16),
                LiquidGlassButton(
                  label: 'New project',
                  icon: Icons.add_rounded,
                  onPressed: _addNewProject,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        // Capture size for gravity logic
        _lastStackSize = Size(constraints.maxWidth, constraints.maxHeight);
        
        return Stack(
          children: [
        DynamicBackground(
          baseColor: isAllFolders
              ? LiquidGlassTokens.deepWork
              : LiquidGlassTokens.creative,
        ),
        Positioned(
          top: 10,
          left: 10,
          child: LiquidGlassSurface(
            enableBlur: true,
            borderRadius: BorderRadius.circular(999),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.south,
                  size: 16,
                  color: _gravityEnabled
                      ? LiquidGlassTokens.accent
                      : Colors.white24,
                ),
                const SizedBox(width: 8),
                Text(
                  'GRAVITY',
                  style: LiquidGlassTokens.caption().copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(width: 8),
                LiquidGlassSwitch(
                  value: _gravityEnabled,
                  onChanged: _toggleGravity,
                ),
              ],
            ),
          ).animate().fadeIn().slideX(begin: -0.2),
        ),
        if (isAllFolders)
          ...categories.asMap().entries.map((entry) {
            final index = entry.key;
            final category = entry.value;
            final folderId = 'folder_$category';
            final folderSize = _getFolderSize(category);
            final defaultX = 40.0 + (index % 2) * 180.0;
            final defaultY = 80.0 + (index ~/ 2) * 200.0;
            Offset position = _projectPositions[folderId] ?? Offset(defaultX, defaultY);

            return Positioned(
              left: position.dx,
              top: position.dy,
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    final currentPos = _projectPositions[folderId] ?? position;
                    _projectPositions[folderId] = currentPos + details.delta;
                  });
                },
                onPanEnd: (details) {
                  if (_gravityEnabled) {
                    _velocities[folderId] = details.velocity.pixelsPerSecond / 60.0;
                  }
                },
                child: FolderBubble(
                  name: category,
                  color: LiquidGlassTokens.accent,
                  size: folderSize,
                  onTap: () {
                    HapticService.medium();
                    setState(() {
                      _selectedCategory = category;
                      if (_gravityEnabled) _toggleGravity(false);
                    });
                  },
                ),
              ),
            );
          })
        else
          ...projects.map((project) {
            final displayProject = _gravityEnabled && _projectPositions.containsKey(project.id)
                ? project.copyWith(
                    x: _projectPositions[project.id]!.dx,
                    y: _projectPositions[project.id]!.dy,
                  )
                : project;

            return Positioned(
              left: displayProject.x,
              top: displayProject.y,
              child: DraggableBubble(
                key: ValueKey(project.id),
                project: displayProject,
                onDragStart: () => setState(() => _draggedBubbleId = project.id),
                onDragUpdate: (globalPosition) {},
                onLongPress: () => _deleteProject(project),
                onDragEnd: (newX, newY, globalPosition, velocity) {
                  setState(() => _draggedBubbleId = null);
                  if (_gravityEnabled) {
                    setState(() {
                      _projectPositions[project.id] = Offset(newX, newY);
                      _velocities[project.id] = velocity;
                    });
                  } else {
                    _updateProjectPosition(project, newX, newY);
                  }
                },
              ),
            );
          }),
          ],
        );
      },
    );
  }

  void _addNewCategory() {
    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('New Bubble Page', style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: nameController,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Page Name (e.g. Vacation, Fitness)',
            hintStyle: TextStyle(color: Colors.white24),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final newName = nameController.text;
                final hiveService = Provider.of<HiveService>(context, listen: false);
                final currentSettings = hiveService.settings;
                if (!currentSettings.categories.contains(newName)) {
                  final newCategories = [...currentSettings.categories, newName];
                  await hiveService.updateSettings(currentSettings.copyWith(categories: newCategories));
                  setState(() {});
                }
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class DraggableBubble extends StatefulWidget {
  final Project project;
  final VoidCallback onDragStart;
  final Function(Offset globalPosition) onDragUpdate;
  final Function(double x, double y, Offset globalPosition, Offset velocity) onDragEnd;
  final VoidCallback? onLongPress;

  const DraggableBubble({
    super.key,
    required this.project,
    required this.onDragStart,
    required this.onDragUpdate,
    required this.onDragEnd,
    this.onLongPress,
  });

  @override
  State<DraggableBubble> createState() => _DraggableBubbleState();
}

class _DraggableBubbleState extends State<DraggableBubble> {
  double x = 0;
  double y = 0;
  Offset _dragOffset = Offset.zero;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    x = widget.project.x;
    y = widget.project.y;
  }

  @override
  void didUpdateWidget(covariant DraggableBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.project.id != widget.project.id || 
        (widget.project.x != oldWidget.project.x && !_isDragging)) {
       x = widget.project.x;
       y = widget.project.y;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: _dragOffset,
      child: GestureDetector(
        onLongPress: widget.onLongPress,
        onPanStart: (_) {
          HapticService.light();
          setState(() {
            _isDragging = true;
          });
          widget.onDragStart();
        },
        onPanUpdate: (details) {
          setState(() {
            _dragOffset += details.delta;
          });
          widget.onDragUpdate(details.globalPosition);
        },
        onPanEnd: (details) {
          // Commit the position change
          final newX = x + _dragOffset.dx;
          final newY = y + _dragOffset.dy;
          
          setState(() {
            x = newX;
            y = newY;
            _dragOffset = Offset.zero;
            _isDragging = false;
          });
          
          widget.onDragEnd(
            newX, 
            newY, 
            details.globalPosition, 
            details.velocity.pixelsPerSecond / 60.0 // Normalize to per-frame roughly
          );
        },
        child: ProjectBubble(
          project: widget.project,
          isDragging: _isDragging,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProjectDetailScreen(project: widget.project),
              ),
            );
          },
        ).animate(target: _isDragging ? 1 : 0)
         .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 100.ms),
      ),
    );
  }
}
