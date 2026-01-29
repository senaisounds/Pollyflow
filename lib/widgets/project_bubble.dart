import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math' as math;
import '../models/project.dart';
import '../services/hive_service.dart';
import '../services/haptic_service.dart';

class ProjectBubble extends StatefulWidget {
  final Project project;
  final VoidCallback onTap;
  final bool isDragging;

  const ProjectBubble({
    super.key,
    required this.project,
    required this.onTap,
    this.isDragging = false,
  });

  @override
  State<ProjectBubble> createState() => _ProjectBubbleState();
}

class _ProjectBubbleState extends State<ProjectBubble> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _orbitController;
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3 + math.Random().nextInt(3)),
    );

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    );

    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    if (!widget.isDragging) {
      _startAnimations();
    }
  }

  void _startAnimations() {
    _pulseController.repeat(reverse: true);
    _floatController.repeat(reverse: true);
    _orbitController.repeat();
    _checkUrgency();
  }

  void _checkUrgency() {
    final now = DateTime.now();
    final urgent = widget.project.todos.any((t) => 
      !t.isCompleted && 
      t.dueDate != null && 
      t.dueDate!.difference(now).inHours <= 24);
    
    if (urgent) {
      _flashController.repeat(reverse: true);
    } else {
      _flashController.stop();
    }
  }

  void _stopAnimations() {
    _pulseController.stop();
    _floatController.stop();
    _orbitController.stop();
    _flashController.stop();
  }

  @override
  void didUpdateWidget(ProjectBubble oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDragging != oldWidget.isDragging) {
      if (widget.isDragging) {
        _stopAnimations();
      } else {
        _startAnimations();
      }
    } else {
      _checkUrgency();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _orbitController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  void _showIdeaPeek(BuildContext context, String ideaId) async {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final idea = hiveService.ideasBox.get(ideaId);
    
    if (idea == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E).withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Color(widget.project.colorValue).withValues(alpha: 0.5)),
              boxShadow: [
                BoxShadow(
                  color: Color(widget.project.colorValue).withValues(alpha: 0.2),
                  blurRadius: 20,
                  spreadRadius: 5,
                )
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: Color(widget.project.colorValue)),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Idea Peek',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                  ],
                ),
                const Divider(color: Colors.white10, height: 24),
                Text(
                  idea.content,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.7), height: 1.5),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              const SizedBox(height: 20),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('CLOSE', style: TextStyle(color: Color(widget.project.colorValue))),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hiveService = Provider.of<HiveService>(context);
    
    return ValueListenableBuilder(
      valueListenable: hiveService.settingsBox.listenable(),
      builder: (context, box, child) {
        final settings = hiveService.settings;
        final color = Color(widget.project.colorValue);

        // SAFE ACCESS: Fallback for todos and ideas
        final todos = widget.project.todos;
        final linkedIdeaIds = widget.project.linkedIdeaIds;
        final tags = widget.project.tags;
        
        final totalTasks = todos.length;
        final completedTasks = todos.where((t) => t.isCompleted).length;
        final incompleteTasks = totalTasks - completedTasks;
        
        // "Complexity Score" instead of flat pixels
        final complexityScore = (incompleteTasks * 2.0) + 
                                (linkedIdeaIds.length * 1.5) + 
                                (tags.length * 1.0) + 
                                (completedTasks * 0.5);
        
        final double progress = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

        // Proportional Growth: Base + (Sqrt of complexity * Multiplier)
        // This makes growth feel more natural (like volume)
        final double size = settings.dynamicSizing 
            ? (100 + (math.sqrt(complexityScore) * 35)).clamp(100.0, 300.0)
            : 120.0;
        
        // Orbital path radius (just outside the bubble)
        final double orbitRadius = (size / 2) + 15;

        return RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_floatController, _orbitController, _pulseController, _flashController]),
            builder: (context, child) {
            // SAFE ACCESS: Fallback for linked ideas
            final linkedIdeaIds = widget.project.linkedIdeaIds;

            return Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Urgent Flashing Glow
                if (_flashController.isAnimating)
                  Container(
                    width: size + 20,
                    height: size + 20,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.redAccent.withValues(alpha: 0.5 * _flashController.value),
                          blurRadius: 20,
                          spreadRadius: 10,
                        )
                      ],
                    ),
                  ),
                
                // Satellites (Orbiting Mini-Bubbles)
                if (settings.satelliteMode)
                  ...List.generate(linkedIdeaIds.length, (index) {
                    final double angle = (_orbitController.value * 2 * math.pi) + (index * (2 * math.pi / widget.project.linkedIdeaIds.length));
                    final double x = math.cos(angle) * orbitRadius;
                    final double y = math.sin(angle) * orbitRadius;
                    
                    return Positioned(
                      left: (size / 2) + x - 10, // Slightly larger hit area
                      top: (size / 2) + y - 10,
                      child: GestureDetector(
                        onTap: () => _showIdeaPeek(context, linkedIdeaIds[index]),
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.transparent, // Invisible larger hit area
                          ),
                          child: Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: color.withValues(alpha: 0.8),
                                boxShadow: [
                                  BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 4, spreadRadius: 1)
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),

                // Main Bubble
                Transform.translate(
                  offset: Offset(0, settings.floatingAnimations ? math.sin(_floatController.value * 2 * math.pi) * 5 : 0),
                  child: child,
                ),
              ],
            );
          },
          child: GestureDetector(
            onTapDown: (_) => HapticService.light(),
            onTap: widget.onTap,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.0), // Deep center
                      color.withValues(alpha: 0.3), // Soft mid
                      color.withValues(alpha: 0.8), // Vibrant edge
                    ],
                    stops: const [0.0, 0.6, 1.0],
                    center: const Alignment(0, 0),
                  ),
                  boxShadow: settings.showBackgroundGlow
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.4),
                            blurRadius: size * 0.3,
                            spreadRadius: -2,
                            offset: Offset(0, size * 0.05),
                          ),
                          // Inner Glow effect
                          BoxShadow(
                            color: Colors.white.withValues(alpha: 0.1),
                            blurRadius: 10,
                            spreadRadius: -size * 0.4,
                            offset: const Offset(0, 0),
                          ),
                        ]
                      : [],
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.2),
                    width: 1.0,
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Liquid Progress Filling Core
                    ClipOval(
                      child: Stack(
                        children: [
                          // The filling "liquid"
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: size * progress,
                              width: size,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    color.withValues(alpha: 0.7),
                                    color.withValues(alpha: 0.1),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Pulsing Energy Core
                          Center(
                            child: AnimatedBuilder(
                              animation: _pulseController,
                              builder: (context, _) {
                                return Container(
                                  width: size * 0.5,
                                  height: size * 0.5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: RadialGradient(
                                      colors: [
                                        color.withValues(alpha: 0.5 * _pulseController.value),
                                        color.withValues(alpha: 0.0),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Gloss Reflection (Top)
                    Positioned(
                      top: size * 0.1,
                      left: size * 0.2,
                      child: Container(
                        width: size * 0.3,
                        height: size * 0.1,
                        decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.white.withValues(alpha: 0.1), blurRadius: 4)]),
                      ),
                    ),

                    // Project Name / Initial
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Opacity(
                          opacity: 0.5, // Make emoji more "dull" and integrated
                          child: Text(
                            widget.project.emoji,
                            style: TextStyle(
                              fontSize: size * 0.35,
                              shadows: [
                                Shadow(
                                  color: color.withValues(alpha: 0.2),
                                  blurRadius: 5,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            widget.project.name,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontWeight: FontWeight.bold,
                              fontSize: size * 0.09,
                              letterSpacing: 0.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
}
