import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import 'dart:async';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/liquid_glass.dart';

class InspirationScreen extends StatefulWidget {
  const InspirationScreen({super.key});

  @override
  State<InspirationScreen> createState() => _InspirationScreenState();
}

class _InspirationScreenState extends State<InspirationScreen> {
  final Random _random = Random();
  Timer? _quoteTimer;
  Timer? _mythTimer;

  final List<Map<String, String>> _quotes = [
    {
      'text':
          'Every action you take is a vote for the type of person you wish to become.',
      'author': 'James Clear (Atomic Habits)',
    },
    {
      'text':
          'You do not rise to the level of your goals. You fall to the level of your systems.',
      'author': 'James Clear',
    },
    {
      'text':
          'Done is better than perfect — especially when your brain needs a win to keep going.',
      'author': 'ADHD wisdom',
    },
    {
      'text':
          'Start before you feel ready. Momentum is kinder than motivation.',
      'author': 'Bubble',
    },
    {
      'text':
          'Your brain is not broken. It just needs a different runway.',
      'author': 'Bubble',
    },
  ];

  final List<Map<String, String>> _myths = [
    {
      'myth': 'ADHD is just a lack of willpower.',
      'fact':
          'ADHD is a neurobiological condition involving dopamine regulation and executive function.',
    },
    {
      'myth': 'Only children have ADHD.',
      'fact':
          'ADHD is a lifelong condition; symptoms often persist into adulthood, though they may manifest differently.',
    },
    {
      'myth': 'People with ADHD can\'t focus.',
      'fact':
          'People with ADHD can hyperfocus on things they find interesting; the struggle is regulating focus toward non-preferred tasks.',
    },
    {
      'myth': 'ADHD is caused by bad parenting.',
      'fact':
          'ADHD is highly heritable and has clear biological markers in brain structure and function.',
    },
  ];

  final List<String> _microTasks = [
    'Set a timer for 2 minutes and just clear your desk.',
    'Open your most important task and write just one word.',
    'Drink a full glass of water and take 3 deep breaths.',
    'Stand up and stretch for 30 seconds.',
    'Put away 3 items that are out of place in your room.',
    'Write down the very first tiny step of your next task.',
    'Tell yourself: "I don\'t have to finish, I just have to start."',
  ];

  final List<Map<String, dynamic>> _skills = [
    {
      'title': 'Body Doubling',
      'description':
          'Work alongside someone (in person or virtually). Shared presence quietly lowers activation energy for starting.',
      'icon': Icons.people_outline,
      'color': const Color(0xFF38BDF8),
    },
    {
      'title': 'Time Blindness Hacks',
      'description':
          'Externalize time with visible timers, alarms, and calendar blocks. Make the clock something you can see and feel.',
      'icon': Icons.hourglass_bottom,
      'color': const Color(0xFFFBBF24),
    },
    {
      'title': 'Interest-Based Nervous System',
      'description':
          'Pair boring tasks with novelty — music, a new café, or a tiny reward after the first 5 minutes.',
      'icon': Icons.auto_awesome,
      'color': const Color(0xFFA78BFA),
    },
    {
      'title': 'Overcoming Self-Sabotage',
      'description':
          'ADHD self-sabotage often stems from a fear of failure. Combat it by practicing self-compassion, breaking tasks into "micro-steps," and focusing on progress over perfection.',
      'icon': Icons.shield_outlined,
      'color': const Color(0xFFF87171),
    },
  ];

  late Map<String, String> _dailyQuote;
  late Map<String, String> _currentMyth;
  String? _currentMicroTask;

  @override
  void initState() {
    super.initState();
    _dailyQuote = _quotes[_random.nextInt(_quotes.length)];
    _currentMyth = _myths[_random.nextInt(_myths.length)];
    _startTimers();
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _mythTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _quoteTimer?.cancel();
    _quoteTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (!mounted || !TickerMode.of(context)) return;
      _refreshQuote();
    });

    _mythTimer?.cancel();
    _mythTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!mounted || !TickerMode.of(context)) return;
      _refreshMyth();
    });
  }

  void _refreshQuote() {
    if (!mounted) return;
    setState(() {
      Map<String, String> nextQuote;
      do {
        nextQuote = _quotes[_random.nextInt(_quotes.length)];
      } while (nextQuote == _dailyQuote && _quotes.length > 1);
      _dailyQuote = nextQuote;
    });
  }

  void _refreshMyth() {
    if (!mounted) return;
    setState(() {
      Map<String, String> nextMyth;
      do {
        nextMyth = _myths[_random.nextInt(_myths.length)];
      } while (nextMyth == _currentMyth && _myths.length > 1);
      _currentMyth = nextMyth;
    });
  }

  void _showStuckAction() {
    setState(() {
      _currentMicroTask = _microTasks[_random.nextInt(_microTasks.length)];
    });

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
          child: LiquidGlassCard(
            animateIn: true,
            tint: Colors.orangeAccent,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.auto_awesome, color: Colors.orangeAccent),
                    const SizedBox(width: 10),
                    Text('Tiny win found', style: LiquidGlassTokens.title()),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  _currentMicroTask!,
                  style: LiquidGlassTokens.body(size: 17),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: LiquidGlassButton(
                        label: 'Another',
                        style: LiquidGlassButtonStyle.ghost,
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _showStuckAction();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: LiquidGlassButton(
                        label: "I'll do it",
                        accent: Colors.orangeAccent,
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionLabel(String text, Color color) {
    return Text(
      text,
      style: LiquidGlassTokens.caption(color: color).copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.6,
        fontSize: 11,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = LiquidGlassTokens.accent;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const BrandLogo(size: 28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LiquidGlassButton(
              label: "I'm stuck / paralyzed",
              icon: Icons.flash_on_rounded,
              accent: Colors.orangeAccent,
              expand: true,
              onPressed: _showStuckAction,
            ).animate().shimmer(delay: 1.seconds, duration: 2.seconds),
            const SizedBox(height: 28),
            _sectionLabel('DAILY DOPAMINE', accent),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _refreshQuote,
              child: LiquidGlassCard(
                tint: accent,
                child: Column(
                  children: [
                    Icon(Icons.format_quote, color: accent, size: 36),
                    const SizedBox(height: 14),
                    Text(
                      _dailyQuote['text']!,
                      textAlign: TextAlign.center,
                      style: LiquidGlassTokens.title(size: 18).copyWith(
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '— ${_dailyQuote['author']}',
                      style: LiquidGlassTokens.caption(
                        color: Colors.white.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate(key: ValueKey(_dailyQuote))
                .fadeIn()
                .scale(duration: 400.ms, curve: Curves.easeOutBack),
            const SizedBox(height: 32),
            _sectionLabel('BRAIN REFRAMING', const Color(0xFF60A5FA)),
            const SizedBox(height: 12),
            LiquidGlassSurface(
              enableBlur: false,
              showChromatic: false,
              tint: const Color(0xFF60A5FA),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.psychology,
                          color: Color(0xFF60A5FA), size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'MYTH',
                        style: LiquidGlassTokens.caption(
                          color: const Color(0xFF60A5FA).withValues(alpha: 0.8),
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentMyth['myth']!,
                    style: LiquidGlassTokens.body(size: 15).copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.white10),
                  ),
                  Row(
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: LiquidGlassTokens.health, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'FACT',
                        style: LiquidGlassTokens.caption(
                          color: LiquidGlassTokens.health,
                        ).copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentMyth['fact']!,
                    style: LiquidGlassTokens.body(size: 14),
                  ),
                ],
              ),
            )
                .animate(key: ValueKey(_currentMyth))
                .fadeIn()
                .slideX(begin: -0.04),
            const SizedBox(height: 32),
            _sectionLabel('SKILLS & STRATEGIES', LiquidGlassTokens.deepWork),
            const SizedBox(height: 12),
            ..._skills.asMap().entries.map((entry) {
              final skill = entry.value;
              final index = entry.key;
              final color = skill['color'] as Color;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: LiquidGlassSurface(
                  enableBlur: false,
                  showChromatic: false,
                  tint: color,
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(skill['icon'] as IconData,
                            color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              skill['title'] as String,
                              style: LiquidGlassTokens.title(size: 15),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              skill['description'] as String,
                              style: LiquidGlassTokens.body(
                                size: 13,
                                color: Colors.white.withValues(alpha: 0.72),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: (80 * index).ms)
                  .slideY(begin: 0.06);
            }),
          ],
        ),
      ),
    );
  }
}
