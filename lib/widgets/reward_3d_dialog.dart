import 'package:flutter/material.dart';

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

class _Reward3DDialogState extends State<Reward3DDialog> with SingleTickerProviderStateMixin {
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
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        height: 400,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E1E).withOpacity(0.9),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.purpleAccent.withOpacity(0.5), width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.purpleAccent.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            )
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text(
              'QUEST COMPLETE!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '+${widget.points} XP',
              style: const TextStyle(
                color: Colors.amberAccent,
                fontSize: 24,
                fontWeight: FontWeight.bold,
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
                        // Giant Glow
                        Container(
                          width: 180 + (20 * _controller.value),
                          height: 180 + (20 * _controller.value),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                Colors.purpleAccent.withOpacity(0.4 * _controller.value),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        // Central Orb
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const RadialGradient(
                              colors: [Colors.white, Colors.purpleAccent, Colors.deepPurple],
                              stops: [0.0, 0.4, 1.0],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.purpleAccent.withOpacity(0.6),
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
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purpleAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Collect Reward'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

