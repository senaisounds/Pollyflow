import 'package:flutter/material.dart';
import 'liquid_glass/liquid_glass.dart';

class Reward3DDialog extends StatefulWidget {
  final String message;
  final int points;

  const Reward3DDialog({
    super.key,
    required this.message,
    required this.points,
  });

  @override
  State<Reward3DDialog> createState() => _Reward3DDialogState();
}

class _Reward3DDialogState extends State<Reward3DDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = LiquidGlassTokens.accent;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: LiquidGlassCard(
        animateIn: true,
        tint: accent,
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
        child: SizedBox(
          height: 360,
          child: Column(
            children: [
              Text(
                'QUEST COMPLETE',
                style: LiquidGlassTokens.caption(color: accent).copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '+${widget.points} XP',
                style: LiquidGlassTokens.monoTime(
                  color: Colors.amberAccent,
                  size: 28,
                ).copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                widget.message,
                textAlign: TextAlign.center,
                style: LiquidGlassTokens.body(
                  color: Colors.white.withValues(alpha: 0.7),
                ),
              ),
              Expanded(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Center(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 180 + (20 * _controller.value),
                            height: 180 + (20 * _controller.value),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  accent.withValues(
                                      alpha: 0.4 * _controller.value),
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white,
                                  accent,
                                  Color.lerp(accent, Colors.black, 0.45)!,
                                ],
                                stops: const [0.0, 0.4, 1.0],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.55),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                )
                              ],
                            ),
                          ),
                          const Icon(Icons.stars, color: Colors.white, size: 50),
                        ],
                      ),
                    );
                  },
                ),
              ),
              LiquidGlassButton(
                label: 'Collect reward',
                expand: true,
                icon: Icons.auto_awesome,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
