 import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math';
import '../widgets/brand_logo.dart';
import '../services/hive_service.dart';
import '../models/circle.dart';
import '../widgets/dynamic_background.dart';

class CirclesScreen extends StatefulWidget {
  const CirclesScreen({super.key});

  @override
  State<CirclesScreen> createState() => _CirclesScreenState();
}

class _CirclesScreenState extends State<CirclesScreen> {
  @override
  Widget build(BuildContext context) {
    final hiveService = Provider.of<HiveService>(context);

    return Scaffold(
      appBar: AppBar(title: const BrandLogo(size: 28)),
      body: Stack(
        children: [
          const DynamicBackground(baseColor: Colors.teal),
          ValueListenableBuilder(
            valueListenable: hiveService.circlesBox.listenable(),
            builder: (context, Box<Circle> box, _) {
              if (box.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.groups_outlined, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No circles found. They will appear after sync.', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              final circles = box.values.toList();

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: circles.length + 1, // +1 for the Community Header
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildCommunityHeader();
                  }
                  
                  final circle = circles[index - 1];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {},
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // 3D Avatar Area
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: _Simple3DSphere(
                                color: Colors.primaries[index % Colors.primaries.length],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(circle.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  const SizedBox(height: 4),
                                  Text(circle.description, style: TextStyle(color: Colors.grey[400])),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      const Icon(Icons.person, size: 14, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text('${circle.memberCount} members', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                visualDensity: VisualDensity.compact,
                              ),
                              child: const Text('Join'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().slideX(begin: 0.2, delay: (100 * index).ms, duration: 400.ms);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityHeader() {
    // Random number of "Polymaths" currently focusing
    final activeCount = 124 + Random().nextInt(50);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.teal.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.tealAccent.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.tealAccent.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.sensors, color: Colors.tealAccent, size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'COMMUNITY BODY DOUBLING',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: Colors.tealAccent,
                      ),
                    ),
                    Text(
                      'Focusing Right Now',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$activeCount',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.tealAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'You are not alone. There are over 100 people using their Focus Timers right now. Let\'s get it done together!',
            style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
          ),
        ],
      ),
    ).animate().fadeIn().scale(delay: 200.ms);
  }
}

class _Simple3DSphere extends StatefulWidget {
  final Color color;
  const _Simple3DSphere({required this.color});

  @override
  State<_Simple3DSphere> createState() => _Simple3DSphereState();
}

class _Simple3DSphereState extends State<_Simple3DSphere> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withValues(alpha: 0.2),
                widget.color.withValues(alpha: 0.8),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withValues(alpha: 0.3),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: Center(
            child: Container(
              width: 20 * _controller.value,
              height: 20 * _controller.value,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.3 * _controller.value),
              ),
            ),
          ),
        );
      }
    );
  }
}
