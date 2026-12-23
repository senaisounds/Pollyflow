import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math';
import '../widgets/brand_logo.dart';
import '../services/hive_service.dart';
import '../models/circle.dart';
import '../widgets/dynamic_background.dart';
import '../widgets/liquid_glass/liquid_glass.dart';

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
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const BrandLogo(size: 28),
      ),
      body: Stack(
        children: [
          DynamicBackground(baseColor: LiquidGlassTokens.accent),
          ValueListenableBuilder(
            valueListenable: hiveService.circlesBox.listenable(),
            builder: (context, Box<Circle> box, _) {
              if (box.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: LiquidGlassCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.groups_outlined,
                              size: 48, color: LiquidGlassTokens.accent),
                          const SizedBox(height: 14),
                          Text(
                            'No circles yet',
                            style: LiquidGlassTokens.title(),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'They will appear after sync.',
                            style: LiquidGlassTokens.caption(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final circles = box.values.toList();

              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                itemCount: circles.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _buildCommunityHeader();
                  }

                  final circle = circles[index - 1];
                  final color =
                      Colors.primaries[index % Colors.primaries.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LiquidGlassSurface(
                      enableBlur: false,
                      showChromatic: false,
                      tint: color,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: _Simple3DSphere(color: color),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  circle.name,
                                  style: LiquidGlassTokens.title(size: 15),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  circle.description,
                                  style: LiquidGlassTokens.caption(
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${circle.memberCount} members',
                                  style: LiquidGlassTokens.monoTime(
                                    color: Colors.white54,
                                    size: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LiquidGlassButton(
                            label: 'Join',
                            style: LiquidGlassButtonStyle.glass,
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .slideX(
                        begin: 0.08,
                        delay: (80 * index).ms,
                        duration: 360.ms,
                      );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCommunityHeader() {
    final activeCount = 124 + Random().nextInt(50);
    final accent = LiquidGlassTokens.accent;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: LiquidGlassCard(
        tint: accent,
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.sensors, color: accent, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'COMMUNITY BODY DOUBLING',
                        style: LiquidGlassTokens.caption(color: accent)
                            .copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        'Focusing right now',
                        style: LiquidGlassTokens.title(size: 16),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$activeCount',
                  style: LiquidGlassTokens.monoTime(
                    color: accent,
                    size: 24,
                  ).copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              'You are not alone. There are over 100 people using their Focus Timers right now. Let\'s get it done together!',
              style: LiquidGlassTokens.body(
                size: 13,
                color: Colors.white70,
              ),
            ),
          ],
        ),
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

class _Simple3DSphereState extends State<_Simple3DSphere>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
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
      },
    );
  }
}
