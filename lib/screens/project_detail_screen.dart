import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:ui'; // For ImageFilter
import '../models/project.dart';
import '../models/todo_item.dart';
import '../models/micro_task.dart';
import '../services/hive_service.dart';
import '../theme/liquid_glass_tokens.dart';
import '../widgets/three_d_viewer.dart';
import '../widgets/visual_timer.dart';
import '../services/haptic_service.dart';
import 'package:uuid/uuid.dart';

class ProjectDetailScreen extends StatefulWidget {
  final Project project;

  const ProjectDetailScreen({super.key, required this.project});

  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _todoController = TextEditingController();
  late Project _project;
  DateTime? _selectedDueDate;
  TodoPriority _selectedPriority = TodoPriority.medium;
  TimeOfDayCategory _selectedTimeOfDay = TimeOfDayCategory.anytime;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _project = widget.project;
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void didUpdateWidget(ProjectDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.project.id == oldWidget.project.id && widget.project != oldWidget.project) {
      // If it's the same project but data changed, update local state
      setState(() {
        _project = widget.project;
      });
    }
  }

  @override
  void dispose() {
    _todoController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showEditProjectDialog() {
    final nameController = TextEditingController(text: _project.name);
    final descController = TextEditingController(text: _project.description);
    final tagsController = TextEditingController(text: _project.tags.join(', '));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Edit Project Details', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Project Name',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  labelStyle: TextStyle(color: Colors.white70),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: tagsController,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Tags (comma separated)',
                  labelStyle: TextStyle(color: Colors.white70),
                  hintText: 'e.g. work, focus, creative',
                  hintStyle: TextStyle(color: Colors.white24),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty) {
                final tags = tagsController.text
                    .split(',')
                    .map((t) => t.trim())
                    .where((t) => t.isNotEmpty)
                    .toList();
                
                final updatedProject = _project.copyWith(
                  name: nameController.text,
                  description: descController.text,
                  tags: tags,
                );
                
                final hiveService = Provider.of<HiveService>(context, listen: false);
                await hiveService.updateProject(updatedProject);
                
                if (context.mounted) {
                  setState(() {
                    _project = updatedProject;
                  });
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _addTodo({String? title, TodoPriority? priority, TimeOfDayCategory? timeOfDay}) async {
    final taskTitle = title ?? _todoController.text.trim();
    if (taskTitle.isEmpty) return;

    final newTodo = TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: taskTitle,
      isCompleted: false,
      dueDate: _selectedDueDate,
      priority: priority ?? _selectedPriority,
      timeOfDay: timeOfDay ?? _selectedTimeOfDay,
    );

    final updatedProject = _project.copyWith(
      todos: [..._project.todos, newTodo],
    );

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);

      _todoController.clear();
      setState(() {
        _project = updatedProject;
        _selectedDueDate = null; // Reset after adding
        _selectedPriority = TodoPriority.medium; // Reset after adding
        _selectedTimeOfDay = TimeOfDayCategory.anytime; // Reset after adding
      });
    } catch (e) {
      _showError('Failed to add task. Please try again.');
    }
  }

  Future<void> _selectDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.dark(
              primary: Color(_project.colorValue),
              onPrimary: Colors.white,
              surface: const Color(0xFF1E1E1E),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDueDate) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  void _selectEmoji() async {
    final emojis = ['🚀', '🎨', '💻', '📝', '🎧', '⚡️', '🌟', '🎸', '🕹️', '🧪', '🔥', '💎', '🌈', '🧠', '💡'];
    
    final String? selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Choose Project Emoji', style: TextStyle(color: Colors.white)),
        content: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: emojis.map((e) => GestureDetector(
            onTap: () => Navigator.pop(context, e),
            child: Text(e, style: const TextStyle(fontSize: 32)),
          )).toList(),
        ),
      ),
    );

    if (selected != null && selected != _project.emoji) {
      if (!context.mounted) return;
      final updatedProject = _project.copyWith(emoji: selected);
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      if (context.mounted) {
        setState(() {
          _project = updatedProject;
        });
      }
    }
  }

  void _selectColor() async {
    final List<Color> palette = [
      const Color(0xFFFF5252), // Red
      const Color(0xFFFF4081), // Pink
      const Color(0xFFE040FB), // Purple
      const Color(0xFF7C4DFF), // Deep Purple
      const Color(0xFF536DFE), // Indigo
      const Color(0xFF448AFF), // Blue
      const Color(0xFF40C4FF), // Light Blue
      const Color(0xFF18FFFF), // Cyan
      const Color(0xFF64FFDA), // Teal
      const Color(0xFF69F0AE), // Green
      const Color(0xFFB2FF59), // Light Green
      const Color(0xFFEEFF41), // Lime
      const Color(0xFFFFFF00), // Yellow
      const Color(0xFFFFD740), // Amber
      const Color(0xFFFFAB40), // Orange
      const Color(0xFFFF6E40), // Deep Orange
    ];

    final Color? selected = await showDialog<Color>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Choose Project Color', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: palette.length,
            itemBuilder: (context, index) => GestureDetector(
              onTap: () => Navigator.pop(context, palette[index]),
              child: Container(
                decoration: BoxDecoration(
                  color: palette[index],
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white24,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (selected != null && selected.value != _project.colorValue) {
      if (!context.mounted) return;
      final updatedProject = _project.copyWith(colorValue: selected.value);
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      if (context.mounted) {
        setState(() {
          _project = updatedProject;
        });
      }
    }
  }

  void _selectCategory() async {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final String? selected = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('Move to Bubble Page', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: hiveService.settings.categories.map((c) => ListTile(
            title: Text(c, style: const TextStyle(color: Colors.white)),
            onTap: () => Navigator.pop(context, c),
            trailing: _project.category == c ? Icon(Icons.check, color: Color(_project.colorValue)) : null,
          )).toList(),
        ),
      ),
    );

    if (selected != null && selected != _project.category) {
      if (!context.mounted) return;
      final updatedProject = _project.copyWith(category: selected);
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      if (context.mounted) {
        setState(() {
          _project = updatedProject;
        });
      }
    }
  }

  void _toggleTodo(TodoItem todo) async {
    final isNowCompleted = !todo.isCompleted;
    if (isNowCompleted) {
      HapticService.success();
    } else {
      HapticService.light();
    }

    final updatedTodos = _project.todos.map((t) {
      if (t.id == todo.id) {
        return t.copyWith(isCompleted: !t.isCompleted);
      }
      return t;
    }).toList();

    final updatedProject = _project.copyWith(todos: updatedTodos);

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);

      setState(() {
        _project = updatedProject;
      });
    } catch (e) {
      _showError('Failed to update task.');
    }
  }

  void _deleteTodo(String todoId) async {
    final updatedTodos = _project.todos.where((t) => t.id != todoId).toList();

    final updatedProject = _project.copyWith(todos: updatedTodos);

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);

      setState(() {
        _project = updatedProject;
      });
    } catch (e) {
      _showError('Failed to delete task.');
    }
  }

  void _deleteProject() {
    HapticService.medium();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text('Delete "${_project.name}"?', style: const TextStyle(color: Colors.white)),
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
              await hiveService.deleteProject(_project.id);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to home
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${_project.name}" bubble popped!'),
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

  void _addMicroTask(TodoItem parentTodo, String title) async {
    if (title.trim().isEmpty) return;

    final newMicroTask = MicroTask(
      id: const Uuid().v4(),
      title: title.trim(),
      isCompleted: false,
    );

    final updatedTodos = _project.todos.map((t) {
      if (t.id == parentTodo.id) {
        return t.copyWith(microTasks: [...t.microTasks, newMicroTask]);
      }
      return t;
    }).toList();

    final updatedProject = _project.copyWith(todos: updatedTodos);

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      setState(() => _project = updatedProject);
    } catch (e) {
      _showError('Failed to add micro-task.');
    }
  }

  void _toggleMicroTask(TodoItem parentTodo, MicroTask microTask) async {
    final isNowCompleted = !microTask.isCompleted;
    if (isNowCompleted) HapticService.medium();

    final updatedTodos = _project.todos.map((t) {
      if (t.id == parentTodo.id) {
        final updatedMicroTasks = t.microTasks.map((mt) {
          if (mt.id == microTask.id) {
            return mt.copyWith(isCompleted: !mt.isCompleted);
          }
          return mt;
        }).toList();
        return t.copyWith(microTasks: updatedMicroTasks);
      }
      return t;
    }).toList();

    final updatedProject = _project.copyWith(todos: updatedTodos);

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      setState(() => _project = updatedProject);
    } catch (e) {
      _showError('Failed to update micro-task.');
    }
  }

  void _showAddMicroTaskDialog(TodoItem parentTodo) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text('New Micro-task for ${parentTodo.title}', 
          style: const TextStyle(color: Colors.white, fontSize: 16)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Keep it small and easy...',
            hintStyle: TextStyle(color: Colors.white24),
          ),
          onSubmitted: (val) {
            _addMicroTask(parentTodo, val);
            Navigator.pop(context);
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _addMicroTask(parentTodo, controller.text);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddTodoDialog() {
    final controller = TextEditingController();
    TodoPriority selectedPriority = TodoPriority.medium;
    TimeOfDayCategory selectedTimeOfDay = TimeOfDayCategory.anytime;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text('New Focus Task', style: TextStyle(color: Colors.white, fontSize: 18)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'What needs to be done?',
                    hintStyle: TextStyle(color: Colors.white24),
                  ),
                  onSubmitted: (val) {
                    _addTodo(title: val, priority: selectedPriority, timeOfDay: selectedTimeOfDay);
                    Navigator.pop(context);
                  },
                ),
                const SizedBox(height: 24),
                const Text('Time of Day', style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: TimeOfDayCategory.values.map((t) {
                      final isSelected = selectedTimeOfDay == t;
                      final color = _getTimeOfDayColor(t);
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onTap: () => setDialogState(() => selectedTimeOfDay = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isSelected ? color : Colors.white10),
                            ),
                            child: Row(
                              children: [
                                Icon(_getTimeOfDayIcon(t), size: 14, color: isSelected ? color : Colors.white54),
                                const SizedBox(width: 6),
                                Text(
                                  _getTimeOfDayLabel(t),
                                  style: TextStyle(
                                    color: isSelected ? color : Colors.white54,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Priority', style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: TodoPriority.values.map((p) {
                    final isSelected = selectedPriority == p;
                    final color = _getPriorityColor(p);
                    return GestureDetector(
                      onTap: () => setDialogState(() => selectedPriority = p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.2) : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: isSelected ? color : Colors.white10),
                        ),
                        child: Text(
                          p.name.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? color : Colors.white54,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _addTodo(title: controller.text, priority: selectedPriority, timeOfDay: selectedTimeOfDay);
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getTimeOfDayColor(TimeOfDayCategory t) {
    switch (t) {
      case TimeOfDayCategory.morning:
        return Colors.orangeAccent;
      case TimeOfDayCategory.midDay:
        return Colors.blueAccent;
      case TimeOfDayCategory.preBed:
        return Colors.purpleAccent;
      case TimeOfDayCategory.anytime:
        return Colors.tealAccent;
    }
  }

  IconData _getTimeOfDayIcon(TimeOfDayCategory t) {
    switch (t) {
      case TimeOfDayCategory.morning:
        return Icons.wb_sunny_outlined;
      case TimeOfDayCategory.midDay:
        return Icons.light_mode_outlined;
      case TimeOfDayCategory.preBed:
        return Icons.nightlight_outlined;
      case TimeOfDayCategory.anytime:
        return Icons.access_time;
    }
  }

  String _getTimeOfDayLabel(TimeOfDayCategory t) {
    switch (t) {
      case TimeOfDayCategory.morning:
        return 'MORNING';
      case TimeOfDayCategory.midDay:
        return 'MID DAY';
      case TimeOfDayCategory.preBed:
        return 'PRE BED';
      case TimeOfDayCategory.anytime:
        return 'ANYTIME';
    }
  }

  Color _getPriorityColor(TodoPriority p) {
    switch (p) {
      case TodoPriority.low:
        return Colors.blueAccent;
      case TodoPriority.medium:
        return Colors.orangeAccent;
      case TodoPriority.high:
        return Colors.redAccent;
    }
  }

  Widget _buildMicroTaskList(TodoItem parentTodo, Color color) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, left: 4),
      child: Column(
        children: parentTodo.microTasks.map((mt) => GestureDetector(
          onTap: () => _toggleMicroTask(parentTodo, mt),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  mt.isCompleted ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 16,
                  color: mt.isCompleted ? color : Colors.white24,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    mt.title,
                    style: TextStyle(
                      fontSize: 13,
                      color: mt.isCompleted ? Colors.white24 : Colors.white70,
                      decoration: mt.isCompleted ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_project.colorValue);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Colors.white),
            onSelected: (value) {
              if (value == 'delete') {
                _deleteProject();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                    SizedBox(width: 8),
                    Text('Delete Bubble', style: TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
            color: const Color(0xFF1E1E1E),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF121212),
                  color.withValues(alpha: 0.2),
                  const Color(0xFF000000),
                ],
              ),
            ),
          ),
          
          // Large Background Glow
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: 0.15),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 100,
                    spreadRadius: 50,
                  )
                ],
              ),
            ),
          ),
          
          // Content
          Column(
            children: [
              // 3D Model Area
              AnimatedBuilder(
                animation: _tabController,
                builder: (context, _) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    height: _tabController.index == 1 ? 350 : 200,
                    child: Stack(
                      children: [
                        Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: _tabController.index == 1 ? 200 : 120,
                            height: _tabController.index == 1 ? 200 : 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: color.withValues(alpha: 0.4),
                                  blurRadius: _tabController.index == 1 ? 60 : 30,
                                  spreadRadius: _tabController.index == 1 ? 10 : 5,
                                ),
                              ],
                            ),
                          ),
                        ),
                        ThreeDViewer(color: color),
                      ],
                    ),
                  );
                },
              ),

              // Liquid Glass sheet for details
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(LiquidGlassTokens.radiusXl),
                  ),
                  child: BackdropFilter(
                    filter: LiquidGlassTokens.blurStrong,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LiquidGlassTokens.glassGradient(tint: color),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(LiquidGlassTokens.radiusXl),
                        ),
                        border: Border(
                          top: BorderSide(
                            color: LiquidGlassTokens.glassBorder,
                            width: 1.1,
                          ),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 32, 24, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: _showEditProjectDialog,
                                  child: Text(
                                    _project.name,
                                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: _selectEmoji,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.2),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: color.withValues(alpha: 0.5)),
                                          ),
                                          child: Text(
                                            _project.emoji,
                                            style: const TextStyle(fontSize: 24),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      GestureDetector(
                                        onTap: _selectColor,
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.2),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: color.withValues(alpha: 0.5)),
                                          ),
                                          child: Icon(
                                            Icons.palette_outlined,
                                            color: color,
                                            size: 24,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      GestureDetector(
                                        onTap: _selectCategory,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: color.withValues(alpha: 0.5)),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(Icons.layers_outlined, size: 14, color: Colors.white70),
                                              const SizedBox(width: 6),
                                              Text(
                                                _project.category.toUpperCase(),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 10,
                                                  letterSpacing: 1.2,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                        decoration: BoxDecoration(
                                          color: color.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: color.withValues(alpha: 0.5)),
                                        ),
                                        child: Text(
                                          _project.status.name.toUpperCase(),
                                          style: TextStyle(
                                            color: color.withValues(alpha: 1.0),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                            letterSpacing: 1.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          // Custom Tab Bar
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 24),
                            decoration: BoxDecoration(
                              color: Colors.black26,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: TabBar(
                              controller: _tabController,
                              indicator: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: color.withValues(alpha: 0.3),
                              ),
                              labelColor: color,
                              unselectedLabelColor: Colors.white38,
                              dividerColor: Colors.transparent,
                              tabs: const [
                                Tab(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.checklist, size: 18),
                                      SizedBox(width: 8),
                                      Text('TASKS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                    ],
                                  ),
                                ),
                                Tab(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.info_outline, size: 18),
                                      SizedBox(width: 8),
                                      Text('INFO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          Expanded(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              transitionBuilder: (Widget child, Animation<double> animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween<Offset>(
                                      begin: const Offset(0, 0.05),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                );
                              },
                              child: KeyedSubtree(
                                key: ValueKey(_tabController.index),
                                child: _tabController.index == 0
                                    ? _buildTasksTab(color)
                                    : _buildInfoTab(color),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _tabController,
        builder: (context, _) {
          return _tabController.index == 0 
              ? FloatingActionButton(
                  onPressed: _showAddTodoDialog,
                  backgroundColor: color,
                  foregroundColor: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                  child: const Icon(Icons.add),
                )
              : FloatingActionButton.extended(
                  onPressed: _showEditProjectDialog,
                  backgroundColor: color,
                  foregroundColor: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Project'),
                );
        },
      ),
    );
  }

  Widget _buildTasksTab(Color color) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionHeader(context, 'YOUR FOCUS'),
              if (_project.todos.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 14, color: color),
                      const SizedBox(width: 4),
                      Text(
                        'FLOW',
                        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTodoList(color),
        ],
      ),
    );
  }

  Widget _buildInfoTab(Color color) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'DESCRIPTION'),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _project.description.isEmpty
                      ? 'No description provided. Tap edit to add details about your idea.'
                      : _project.description,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 16,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              VisualTimer(
                color: color,
                duration: const Duration(minutes: 25),
                onComplete: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Focus Session Complete! Great job on ${_project.name}!'),
                      backgroundColor: color,
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
          _buildSectionHeader(context, 'TAGS'),
          const SizedBox(height: 16),
          if (_project.tags.isEmpty)
            Text(
              'No tags yet.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.4), fontStyle: FontStyle.italic),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _project.tags
                  .map((tag) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                        ),
                        child: Text(
                          '#$tag',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ))
                  .toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: Color(_project.colorValue),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Colors.white54,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildTodoList(Color color) {
    return Column(
      children: [
        // Add new todo input
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _todoController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Add a new task...',
                    hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.4)),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _addTodo(),
                ),
              ),
              if (_selectedDueDate != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Chip(
                    label: Text(
                      '${_selectedDueDate!.month}/${_selectedDueDate!.day}',
                      style: const TextStyle(fontSize: 10, color: Colors.white),
                    ),
                    backgroundColor: Color(_project.colorValue).withValues(alpha: 0.3),
                    onDeleted: () => setState(() => _selectedDueDate = null),
                    deleteIconColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              IconButton(
                icon: Icon(Icons.flag, 
                  color: _getPriorityColor(_selectedPriority),
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _selectedPriority = TodoPriority.values[(_selectedPriority.index + 1) % TodoPriority.values.length];
                  });
                  HapticService.light();
                },
                tooltip: 'Set Priority',
              ),
              IconButton(
                icon: Icon(_getTimeOfDayIcon(_selectedTimeOfDay), 
                  color: _getTimeOfDayColor(_selectedTimeOfDay),
                  size: 20,
                ),
                onPressed: () {
                  setState(() {
                    _selectedTimeOfDay = TimeOfDayCategory.values[(_selectedTimeOfDay.index + 1) % TimeOfDayCategory.values.length];
                  });
                  HapticService.light();
                },
                tooltip: 'Set Time of Day',
              ),
              IconButton(
                icon: Icon(Icons.calendar_today, 
                  color: _selectedDueDate != null ? Color(_project.colorValue) : Colors.white.withValues(alpha: 0.4),
                  size: 20,
                ),
                onPressed: _selectDueDate,
              ),
              IconButton(
                icon: Icon(Icons.add_circle, color: color),
                onPressed: _addTodo,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Todo items list
        if (_project.todos.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(Icons.auto_awesome, size: 48, color: color.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Text(
                    'No tasks yet. Add your first step!',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.4),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          ...[
            // Focus Task (First uncompleted)
            if (_project.todos.any((t) => !t.isCompleted))
              _buildFocusTask(
                _project.todos.firstWhere((t) => !t.isCompleted),
                color,
              ),
            
            const SizedBox(height: 24),
            
            // The rest of the list
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _project.todos.length,
              itemBuilder: (context, index) {
                final todo = _project.todos[index];
                
                // If this task is the one shown in "Next Up", we can style it differently or skip it
                // To keep it simple and clean, let's just show it in the list too but keep the focus task at top.
                // Actually, let's skip it in the main list if it's the current focus to reduce noise.
                final focusTask = _project.todos.any((t) => !t.isCompleted) 
                    ? _project.todos.firstWhere((t) => !t.isCompleted) 
                    : null;
                
                if (todo.id == focusTask?.id) return const SizedBox.shrink();
                
                return _buildTodoItem(todo, color);
              },
            ),
          ],
      ],
    );
  }

  Widget _buildFocusTask(TodoItem todo, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 20, spreadRadius: 2),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'NEXT UP',
                  style: TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
              ),
              const SizedBox(width: 8),
              if (todo.timeOfDay != TimeOfDayCategory.anytime)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTimeOfDayColor(todo.timeOfDay).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _getTimeOfDayColor(todo.timeOfDay).withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      Icon(_getTimeOfDayIcon(todo.timeOfDay), size: 12, color: _getTimeOfDayColor(todo.timeOfDay)),
                      const SizedBox(width: 4),
                      Text(
                        _getTimeOfDayLabel(todo.timeOfDay),
                        style: TextStyle(color: _getTimeOfDayColor(todo.timeOfDay), fontSize: 8, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              const Spacer(),
              const Icon(Icons.star, color: Colors.amber, size: 16),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            todo.title,
            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getPriorityColor(todo.priority).withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _getPriorityColor(todo.priority).withOpacity(0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.flag, size: 12, color: _getPriorityColor(todo.priority)),
                const SizedBox(width: 4),
                Text(
                  '${todo.priority.name.toUpperCase()} PRIORITY',
                  style: TextStyle(
                    color: _getPriorityColor(todo.priority),
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          if (todo.microTasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildMicroTaskList(todo, color),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _toggleTodo(todo),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.check),
            label: const Text('COMPLETE THIS TASK', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _cyclePriority(TodoItem todo) async {
    final nextPriority = TodoPriority.values[(todo.priority.index + 1) % TodoPriority.values.length];
    
    final updatedTodos = _project.todos.map((t) {
      if (t.id == todo.id) {
        return t.copyWith(priority: nextPriority);
      }
      return t;
    }).toList();

    final updatedProject = _project.copyWith(todos: updatedTodos);

    try {
      final hiveService = Provider.of<HiveService>(context, listen: false);
      await hiveService.updateProject(updatedProject);
      setState(() => _project = updatedProject);
      HapticService.light();
    } catch (e) {
      _showError('Failed to update priority.');
    }
  }

  Widget _buildTodoItem(TodoItem todo, Color color) {
    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteTodo(todo.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: todo.isCompleted 
                ? color.withValues(alpha: 0.3) 
                : Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child: ListTile(
          leading: GestureDetector(
            onTap: () => _toggleTodo(todo),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: todo.isCompleted ? color : Colors.transparent,
                border: Border.all(color: color, width: 2),
              ),
              child: todo.isCompleted
                  ? Icon(
                      Icons.check,
                      size: 16,
                      color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                    )
                  : null,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  todo.title,
                  style: TextStyle(
                    color: todo.isCompleted ? Colors.white.withValues(alpha: 0.4) : Colors.white,
                    decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              if (todo.timeOfDay != TimeOfDayCategory.anytime)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(_getTimeOfDayIcon(todo.timeOfDay), size: 14, color: _getTimeOfDayColor(todo.timeOfDay).withOpacity(0.7)),
                ),
              if (!todo.isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(todo.priority).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: _getPriorityColor(todo.priority).withOpacity(0.3)),
                  ),
                  child: Text(
                    todo.priority.name.toUpperCase(),
                    style: TextStyle(
                      color: _getPriorityColor(todo.priority),
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          subtitle: todo.microTasks.isNotEmpty ? _buildMicroTaskList(todo, color) : (todo.dueDate != null ? Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Due: ${todo.dueDate!.month}/${todo.dueDate!.day}',
              style: TextStyle(
                color: todo.isCompleted ? Colors.white.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.5),
                fontSize: 12,
              ),
            ),
          ) : null),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!todo.isCompleted)
                IconButton(
                  icon: Icon(Icons.flag, size: 20, color: _getPriorityColor(todo.priority).withOpacity(0.5)),
                  onPressed: () => _cyclePriority(todo),
                  tooltip: 'Change Priority',
                ),
              IconButton(
                icon: Icon(Icons.add_task, size: 20, color: Colors.white.withValues(alpha: 0.3)),
                onPressed: () => _showAddMicroTaskDialog(todo),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.white.withValues(alpha: 0.3)),
                onPressed: () => _deleteTodo(todo.id),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
