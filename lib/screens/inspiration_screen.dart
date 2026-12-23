import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:math';
import 'dart:async';
import '../widgets/brand_logo.dart';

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
// ... (existing quotes)
    {
      'text': 'Every action you take is a vote for the type of person you wish to become.',
      'author': 'James Clear (Atomic Habits)'
    },
  ];

  final List<Map<String, String>> _myths = [
    {
      'myth': 'ADHD is just a lack of willpower.',
      'fact': 'ADHD is a neurobiological condition involving dopamine regulation and executive function.'
    },
    {
      'myth': 'Only children have ADHD.',
      'fact': 'ADHD is a lifelong condition; symptoms often persist into adulthood, though they may manifest differently.'
    },
    {
      'myth': 'People with ADHD can\'t focus.',
      'fact': 'People with ADHD can hyperfocus on things they find interesting; the struggle is regulating focus toward non-preferred tasks.'
    },
    {
      'myth': 'ADHD is caused by bad parenting.',
      'fact': 'ADHD is highly heritable and has clear biological markers in brain structure and function.'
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
// ... (existing skills)
    {
      'title': 'Overcoming Self-Sabotage',
      'description': 'ADHD self-sabotage often stems from a fear of failure. Combat it by practicing self-compassion, breaking tasks into "micro-steps," and focusing on progress over perfection.',
      'icon': Icons.shield_outlined,
      'color': Colors.redAccent,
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
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
      _refreshQuote();
    });
    
    _mythTimer?.cancel();
    _mythTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!mounted || !TickerMode.valuesOf(context).enabled) return;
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
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Colors.orangeAccent),
            SizedBox(width: 12),
            Text('Tiny Win Found', style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Text(
          _currentMicroTask!,
          style: const TextStyle(color: Colors.white70, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('I\'ll do it!', style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _showStuckAction();
            },
            child: Text('Give me another', style: TextStyle(color: Colors.white.withOpacity(0.5))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const BrandLogo(size: 28),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // I'm Stuck Button
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 32),
              child: ElevatedButton.icon(
                onPressed: _showStuckAction,
                icon: const Icon(Icons.flash_on, color: Colors.black),
                label: const Text(
                  'I\'M STUCK / PARALYZED',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 8,
                  shadowColor: Colors.orangeAccent.withOpacity(0.5),
                ),
              ),
            ).animate().shimmer(delay: 1.seconds, duration: 2.seconds),

            const Text(
              'DAILY DOPAMINE',
// ... (rest of the build method)
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.purpleAccent,
              ),
            ),
            const SizedBox(height: 16),
            
            // Daily Quote Card
            GestureDetector(
              onTap: _refreshQuote,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.purple.shade900.withOpacity(0.5), Colors.black],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: Colors.purpleAccent.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.purpleAccent.withOpacity(0.1),
                      blurRadius: 20,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: Column(
                  children: [
                    const Icon(Icons.format_quote, color: Colors.purpleAccent, size: 40),
                    const SizedBox(height: 16),
                    Text(
                      _dailyQuote['text']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '— ${_dailyQuote['author']}',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 14,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ).animate(key: ValueKey(_dailyQuote)).fadeIn().scale(duration: 400.ms, curve: Curves.easeOutBack),
            
            const SizedBox(height: 40),

            const Text(
              'BRAIN REFRAMING',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.blueAccent,
              ),
            ),
            const SizedBox(height: 16),

            // Myth vs Fact Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withOpacity(0.05),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.psychology, color: Colors.blueAccent, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'MYTH',
                        style: TextStyle(
                          color: Colors.blueAccent.withOpacity(0.7),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentMyth['myth']!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(color: Colors.white10),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'FACT',
                        style: TextStyle(
                          color: Colors.greenAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentMyth['fact']!,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ).animate(key: ValueKey(_currentMyth)).fadeIn().slideX(begin: -0.05),
            
            const SizedBox(height: 40),
            
            const Text(
              'SKILLS & STRATEGIES',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Colors.tealAccent,
              ),
            ),
            const SizedBox(height: 16),
            
            // Skills List
            ..._skills.asMap().entries.map((entry) {
              final skill = entry.value;
              final index = entry.key;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: skill['color'].withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(skill['icon'], color: skill['color'], size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            skill['title'],
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            skill['description'],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.7),
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: (100 * index).ms).slideX(begin: 0.1);
            }).toList(),
            
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }
}

