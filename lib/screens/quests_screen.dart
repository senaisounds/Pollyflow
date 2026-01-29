import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/time_block.dart';
import '../models/project.dart';
import '../models/todo_item.dart';
import '../services/hive_service.dart';
import '../services/haptic_service.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../widgets/brand_logo.dart';
import 'dart:async';
import 'package:uuid/uuid.dart';

class QuestsScreen extends StatefulWidget {
  const QuestsScreen({super.key});

  @override
  State<QuestsScreen> createState() => _QuestsScreenState();
}

class _QuestsScreenState extends State<QuestsScreen> {
  DateTime _selectedDate = DateTime.now();
  late Timer _nowTimer;
  bool _isEditMode = false;
  String? _draggingBlockId;

  @override
  void initState() {
    super.initState();
    _nowTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _nowTimer.cancel();
    super.dispose();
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
        actions: [
          Row(
            children: [
              const Text('DRAG', style: TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(width: 4),
              Switch.adaptive(
                value: _isEditMode,
                onChanged: (v) {
                  HapticService.light();
                  setState(() => _isEditMode = v);
                },
                activeColor: Colors.tealAccent,
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: Colors.tealAccent),
            tooltip: 'Auto-Schedule Day',
            onPressed: () {
              HapticService.medium();
              _showAutoScheduleDialog();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_suggest, color: Colors.tealAccent),
            tooltip: 'Magic Schedule Settings',
            onPressed: () {
              HapticService.medium();
              _showMagicScheduleSettings();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildDayPicker(),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: hiveService.timeBlocksBox.listenable(),
              builder: (context, Box<TimeBlock> box, _) {
                final blocks = box.values.where((b) => 
                  b.startTime.year == _selectedDate.year &&
                  b.startTime.month == _selectedDate.month &&
                  b.startTime.day == _selectedDate.day
                ).toList();

                return _buildTimelineGrid(blocks);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          HapticService.light();
          _showAddTimeBoxDialog();
        },
        backgroundColor: Colors.tealAccent,
        child: const Icon(Icons.more_time, color: Colors.black),
      ),
    );
  }

  Widget _buildDayPicker() {
    return Container(
      height: 90,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: ListView.builder(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        itemCount: 14, // Show 2 weeks
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          final date = DateTime.now().subtract(Duration(days: DateTime.now().weekday - 1)).add(Duration(days: index));
          final isSelected = date.year == _selectedDate.year && date.month == _selectedDate.month && date.day == _selectedDate.day;
          final isToday = date.day == DateTime.now().day && date.month == DateTime.now().month;

          return GestureDetector(
            onTap: () {
              HapticService.selection();
              setState(() => _selectedDate = date);
            },
            child: Container(
              width: 55,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.tealAccent : Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: isToday && !isSelected ? Border.all(color: Colors.tealAccent.withOpacity(0.5)) : null,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'][date.weekday - 1],
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white54,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${date.day}',
                    style: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineGrid(List<TimeBlock> blocks) {
    const hourHeight = 100.0;
    final now = DateTime.now();
    final isToday = _selectedDate.day == now.day && _selectedDate.month == now.month;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      child: Stack(
        children: [
          // Hour lines and labels
          Column(
            children: List.generate(24, (index) {
              return SizedBox(
                height: hourHeight,
                child: Row(
                  children: [
                    SizedBox(
                      width: 50,
                      child: Text(
                        '${index == 0 ? 12 : index > 12 ? index - 12 : index} ${index >= 12 ? 'PM' : 'AM'}',
                        style: const TextStyle(color: Colors.white24, fontSize: 10),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 1,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Now indicator
          if (isToday)
            Positioned(
              top: (now.hour * hourHeight) + (now.minute / 60.0 * hourHeight),
              left: 50,
              right: 0,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: Colors.tealAccent,
                      boxShadow: [
                        BoxShadow(color: Colors.tealAccent.withOpacity(0.5), blurRadius: 8),
                      ],
                    ),
                  ),
                  Positioned(
                    left: -5,
                    top: -4,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(color: Colors.tealAccent, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
            ),

          // Time blocks
          ...blocks.map((block) {
            final startOffset = (block.startTime.hour * hourHeight) + (block.startTime.minute / 60.0 * hourHeight);
            final durationHours = block.endTime.difference(block.startTime).inMinutes / 60.0;
            final height = durationHours * hourHeight;
            
            final hiveService = Provider.of<HiveService>(context, listen: false);
            final project = hiveService.projectsBox.get(block.projectId);
            final color = Color(project?.colorValue ?? Colors.tealAccent.value);

            return Positioned(
              top: startOffset,
              left: 60,
              right: 0,
              child: GestureDetector(
                onVerticalDragStart: _isEditMode ? (details) {
                  HapticService.selection();
                  setState(() {
                    _draggingBlockId = block.id;
                  });
                } : null,
                onVerticalDragUpdate: _isEditMode ? (details) {
                  if (_draggingBlockId == block.id) {
                    final newOffset = startOffset + details.delta.dy;
                    final newHour = (newOffset / hourHeight).floor();
                    final newMinute = ((newOffset % hourHeight) / hourHeight * 60).round();
                    
                    // Clamp and snap to 5-minute increments
                    final snappedMinute = (newMinute / 5).round() * 5;
                    final newStartTime = DateTime(
                      block.startTime.year,
                      block.startTime.month,
                      block.startTime.day,
                      newHour.clamp(0, 23),
                      snappedMinute.clamp(0, 59),
                    );
                    
                    if (newStartTime != block.startTime) {
                      final duration = block.endTime.difference(block.startTime);
                      final updatedBlock = block.copyWith(
                        startTime: newStartTime,
                        endTime: newStartTime.add(duration),
                      );
                      hiveService.updateTimeBlock(updatedBlock);
                    }
                  }
                } : null,
                onVerticalDragEnd: _isEditMode ? (_) {
                  setState(() => _draggingBlockId = null);
                  HapticService.light();
                } : null,
                onTap: _isEditMode ? null : () => _showEditBlockDialog(block),
                child: Opacity(
                  opacity: _draggingBlockId == block.id ? 0.8 : 1.0,
                  child: Container(
                    height: height - 2,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(_isEditMode ? 0.4 : 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _draggingBlockId == block.id ? Colors.white : color.withOpacity(0.5), 
                        width: _draggingBlockId == block.id ? 2.5 : 1.5,
                      ),
                      boxShadow: _draggingBlockId == block.id ? [
                        BoxShadow(color: color.withOpacity(0.5), blurRadius: 15, spreadRadius: 2)
                      ] : null,
                    ),
                    child: SingleChildScrollView(
                      physics: const NeverScrollableScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (project != null) Text(project.emoji, style: const TextStyle(fontSize: 14)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  block.title,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (_isEditMode) 
                                const Icon(Icons.drag_handle, color: Colors.white38, size: 16),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_formatTime(block.startTime)} - ${_formatTime(block.endTime)}',
                            style: TextStyle(color: color.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ).animate(target: _isEditMode ? 1 : 0).shimmer(duration: 1000.ms),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${dt.minute.toString().padLeft(2, '0')} $ampm';
  }

  void _showAutoScheduleDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.tealAccent),
            SizedBox(width: 12),
            Text('Magic Schedule', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: const Text(
          'I will look at all your open bubbles and create a focused, ADHD-friendly schedule for today. \n\nThis will replace any existing boxes for today.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.tealAccent,
              foregroundColor: Colors.black,
            ),
            onPressed: () {
              Navigator.pop(context);
              _generateADHDFriendlySchedule();
            },
            child: const Text('GENERATE', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _generateADHDFriendlySchedule() async {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;
    final projects = hiveService.projectsBox.values.toList();
    
    // 1. Gather all incomplete todos
    List<Map<String, dynamic>> allTasks = [];
    for (var project in projects) {
      for (var todo in project.todos) {
        if (!todo.isCompleted) {
          allTasks.add({
            'project': project,
            'todo': todo,
          });
        }
      }
    }

    if (allTasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No incomplete tasks found to schedule!')),
      );
      return;
    }

    // 2. Sort by Time of Day, then Due Date, then Priority
    allTasks.sort((a, b) {
      final aTodo = a['todo'] as TodoItem;
      final bTodo = b['todo'] as TodoItem;
      
      // 1. Time of Day priority
      // Map categories to sort order
      int getSortOrder(TimeOfDayCategory category) {
        switch (category) {
          case TimeOfDayCategory.morning: return 0;
          case TimeOfDayCategory.midDay: return 1;
          case TimeOfDayCategory.anytime: return 2;
          case TimeOfDayCategory.preBed: return 3;
        }
      }

      final aOrder = getSortOrder(aTodo.timeOfDay);
      final bOrder = getSortOrder(bTodo.timeOfDay);
      
      if (aOrder != bOrder) return aOrder.compareTo(bOrder);
      
      // 2. Due Date priority
      if (aTodo.dueDate != null && bTodo.dueDate == null) return -1;
      if (aTodo.dueDate == null && bTodo.dueDate != null) return 1;
      if (aTodo.dueDate != null && bTodo.dueDate != null) {
        final dateCompare = aTodo.dueDate!.compareTo(bTodo.dueDate!);
        if (dateCompare != 0) return dateCompare;
      }
      
      // 3. Priority priority (High = 2, Medium = 1, Low = 0)
      return bTodo.priority.index.compareTo(aTodo.priority.index);
    });

    // 3. Clear existing blocks for the selected day
    final blocksToRemove = hiveService.timeBlocksBox.values.where((b) => 
      b.startTime.year == _selectedDate.year &&
      b.startTime.month == _selectedDate.month &&
      b.startTime.day == _selectedDate.day
    ).map((b) => b.id).toList();
    
    for (var id in blocksToRemove) {
      await hiveService.deleteTimeBlock(id);
    }

    // 4. Start scheduling
    // If today, start from next hour. If future, start at preferred start time.
    DateTime startTime;
    final now = DateTime.now();
    if (_selectedDate.day == now.day && _selectedDate.month == now.month && _selectedDate.year == now.year) {
      startTime = DateTime(now.year, now.month, now.day, now.hour + 1, 0);
    } else {
      startTime = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, settings.magicScheduleStartTime, 0);
    }

    final taskDuration = Duration(minutes: settings.magicScheduleTaskDuration);
    final breakDuration = Duration(minutes: settings.magicScheduleBreakDuration);
    
    // Schedule based on user preference to avoid overwhelm
    final tasksToSchedule = allTasks.take(settings.magicScheduleTaskCount).toList();
    
    for (int i = 0; i < tasksToSchedule.length; i++) {
      final taskData = tasksToSchedule[i];
      final project = taskData['project'] as Project;
      final todo = taskData['todo'] as TodoItem;
      
      final endTime = startTime.add(taskDuration);
      
      final block = TimeBlock(
        id: const Uuid().v4(),
        title: todo.title,
        projectId: project.id,
        todoId: todo.id,
        startTime: startTime,
        endTime: endTime,
      );
      
      await hiveService.updateTimeBlock(block);
      
      // Add break block? Or just skip to next start time
      startTime = endTime.add(breakDuration);
    }

    HapticService.success();
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Generated ${tasksToSchedule.length} focused sessions for today!'),
          backgroundColor: Colors.teal,
        ),
      );
    }
  }

  void _showMagicScheduleSettings() {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;
    
    int taskCount = settings.magicScheduleTaskCount;
    int taskDuration = settings.magicScheduleTaskDuration;
    int breakDuration = settings.magicScheduleBreakDuration;
    int startTimeHour = settings.magicScheduleStartTime;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.tealAccent),
                  SizedBox(width: 12),
                  Text('Magic Schedule Settings', 
                    style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 8),
              const Text('Personalize how your schedule is built.', 
                style: TextStyle(color: Colors.white54, fontSize: 14)),
              const SizedBox(height: 32),
              
              _buildSettingSlider(
                'Tasks per day',
                '$taskCount tasks',
                taskCount.toDouble(),
                1, 12, 11,
                (val) => setModalState(() => taskCount = val.toInt()),
              ),
              
              _buildSettingSlider(
                'Focus duration',
                '$taskDuration mins',
                taskDuration.toDouble(),
                15, 90, 5,
                (val) => setModalState(() => taskDuration = val.toInt()),
              ),
              
              _buildSettingSlider(
                'Break duration',
                '$breakDuration mins',
                breakDuration.toDouble(),
                0, 60, 12,
                (val) => setModalState(() => breakDuration = val.toInt()),
              ),

              _buildSettingSlider(
                'Preferred start time',
                '${startTimeHour == 0 ? 12 : startTimeHour > 12 ? startTimeHour - 12 : startTimeHour} ${startTimeHour >= 12 ? 'PM' : 'AM'}',
                startTimeHour.toDouble(),
                0, 23, 23,
                (val) => setModalState(() => startTimeHour = val.toInt()),
              ),

              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.tealAccent,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                onPressed: () async {
                  final newSettings = settings.copyWith(
                    magicScheduleTaskCount: taskCount,
                    magicScheduleTaskDuration: taskDuration,
                    magicScheduleBreakDuration: breakDuration,
                    magicScheduleStartTime: startTimeHour,
                  );
                  await hiveService.updateSettings(newSettings);
                  if (context.mounted) Navigator.pop(context);
                  HapticService.success();
                },
                child: const Text('SAVE SETTINGS', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingSlider(String title, String value, double current, double min, double max, int divisions, Function(double) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
            Text(value, style: const TextStyle(color: Colors.tealAccent, fontWeight: FontWeight.bold, fontSize: 14)),
          ],
        ),
        Slider(
          value: current,
          min: min,
          max: max,
          divisions: divisions,
          activeColor: Colors.tealAccent,
          inactiveColor: Colors.white10,
          onChanged: onChanged,
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  void _showAddTimeBoxDialog() {

    _showBlockDialog(null);
  }

  void _showEditBlockDialog(TimeBlock block) {
    _showBlockDialog(block);
  }

  void _showBlockDialog(TimeBlock? existingBlock) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final projects = hiveService.projectsBox.values.toList();
    
    String title = existingBlock?.title ?? '';
    String? selectedProjectId = existingBlock?.projectId ?? (projects.isNotEmpty ? projects.first.id : null);
    String? selectedTodoId = existingBlock?.todoId;

    TimeOfDay startTime = existingBlock != null 
        ? TimeOfDay.fromDateTime(existingBlock.startTime) 
        : TimeOfDay(hour: DateTime.now().hour, minute: 0);
    TimeOfDay endTime = existingBlock != null 
        ? TimeOfDay.fromDateTime(existingBlock.endTime) 
        : TimeOfDay(hour: DateTime.now().hour + 1, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          if (projects.isEmpty) {
            return const Padding(
              padding: EdgeInsets.all(32.0),
              child: Center(child: Text('Please create a project first!', style: TextStyle(color: Colors.white))),
            );
          }
          final selectedProject = projects.firstWhere((p) => p.id == selectedProjectId, orElse: () => projects.first);
          final availableTodos = selectedProject.todos;

          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 24, right: 24, top: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(existingBlock == null ? 'New Time Box' : 'Edit Time Box', 
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                TextField(
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'What are you boxing?',
                    hintStyle: const TextStyle(color: Colors.white24),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.05),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                  onChanged: (v) => title = v,
                  controller: TextEditingController(text: title),
                ),
                const SizedBox(height: 24),
                const Text('Step 1: Select Project', style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final p = projects[index];
                      final isSelected = selectedProjectId == p.id;
                      return GestureDetector(
                        onTap: () {
                          setModalState(() {
                            selectedProjectId = p.id;
                            selectedTodoId = null; // Reset todo when project changes
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Color(p.colorValue).withOpacity(isSelected ? 0.3 : 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Color(p.colorValue).withOpacity(isSelected ? 1 : 0.2)),
                          ),
                          child: Row(
                            children: [
                              Text(p.emoji),
                              const SizedBox(width: 8),
                              Text(p.name, style: TextStyle(color: isSelected ? Colors.white : Colors.white54, fontSize: 12)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (availableTodos.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text('Step 2: Pick a Task (Optional)', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 40,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: availableTodos.length,
                      itemBuilder: (context, index) {
                        final todo = availableTodos[index];
                        final isSelected = selectedTodoId == todo.id;
                        final projectColor = Color(selectedProject.colorValue);
                        
                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              selectedTodoId = isSelected ? null : todo.id;
                              if (selectedTodoId != null) {
                                title = todo.title;
                              }
                            });
                          },
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: isSelected ? projectColor.withOpacity(0.5) : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: isSelected ? projectColor : Colors.white10),
                            ),
                            child: Center(
                              child: Text(
                                todo.title,
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white70,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimePickerField('Start', startTime, () async {
                        final picked = await showTimePicker(context: context, initialTime: startTime);
                        if (picked != null) setModalState(() => startTime = picked);
                      }),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildTimePickerField('End', endTime, () async {
                        final picked = await showTimePicker(context: context, initialTime: endTime);
                        if (picked != null) setModalState(() => endTime = picked);
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    if (existingBlock != null)
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        onPressed: () {
                          hiveService.deleteTimeBlock(existingBlock.id);
                          Navigator.pop(context);
                        },
                      ),
                    const Spacer(),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.tealAccent,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        if (title.isEmpty || selectedProjectId == null) return;
                        
                        final startDT = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, startTime.hour, startTime.minute);
                        final endDT = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day, endTime.hour, endTime.minute);
                        
                        final block = TimeBlock(
                          id: existingBlock?.id ?? const Uuid().v4(),
                          title: title,
                          projectId: selectedProjectId!,
                          todoId: selectedTodoId,
                          startTime: startDT,
                          endTime: endDT,
                        );
                        
                      hiveService.updateTimeBlock(block);
                      HapticService.success();
                      Navigator.pop(context);
                    },
                      child: Text(existingBlock == null ? 'CREATE BOX' : 'SAVE CHANGES', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimePickerField(String label, TimeOfDay time, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _formatTimeOfDay(time),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  String _formatTimeOfDay(TimeOfDay tod) {
    final hour = tod.hour == 0 ? 12 : (tod.hour > 12 ? tod.hour - 12 : tod.hour);
    final ampm = tod.hour >= 12 ? 'PM' : 'AM';
    return '$hour:${tod.minute.toString().padLeft(2, '0')} $ampm';
  }
}
