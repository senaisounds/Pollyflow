import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../services/hive_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/liquid_glass.dart';
import 'main_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Your World in Bubbles',
      description:
          'Every bubble is a project. Drag them around, turn on gravity to focus, and watch your world grow.',
      icon: Icons.bubble_chart,
      color: const Color(0xFF38BDF8),
    ),
    OnboardingData(
      title: 'Break the Friction',
      description:
          'Big tasks feel heavy. Use Micro-tasks to break them into tiny, easy steps and use the Visual Timer to stay in flow.',
      icon: Icons.timer_outlined,
      color: const Color(0xFF2DD4BF),
    ),
    OnboardingData(
      title: 'Celebrate Every Win',
      description:
          'Your brain thrives on progress. Log your wins in the Vault and earn XP as you complete your daily quests.',
      icon: Icons.emoji_events,
      color: const Color(0xFFFBBF24),
    ),
  ];

  void _finishOnboarding() async {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final settings = hiveService.settings;

    await hiveService.initializeDefaultData();
    await hiveService.updateSettings(settings.copyWith(hasSeenOnboarding: true));

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LiquidGlassTokens.voidBlack,
      body: Stack(
        children: [
          // Soft atmosphere wash
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -0.35),
                  radius: 1.1,
                  colors: [
                    _pages[_currentPage].color.withValues(alpha: 0.18),
                    LiquidGlassTokens.voidBlack,
                  ],
                ),
              ),
            ),
          ),
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentPage = index),
            itemCount: _pages.length,
            itemBuilder: (context, index) {
              final page = _pages[index];
              return Padding(
                padding: const EdgeInsets.fromLTRB(36, 80, 36, 140),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    LiquidGlassSurface(
                      enableBlur: true,
                      borderRadius: BorderRadius.circular(999),
                      tint: page.color,
                      padding: const EdgeInsets.all(36),
                      child: Icon(page.icon, size: 88, color: page.color),
                    )
                        .animate(key: ValueKey(index))
                        .scale(duration: 600.ms, curve: Curves.easeOutBack)
                        .fadeIn(),
                    const SizedBox(height: 48),
                    Text(
                      page.title,
                      style: LiquidGlassTokens.display(size: 30),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.15),
                    const SizedBox(height: 18),
                    Text(
                      page.description,
                      style: LiquidGlassTokens.body(
                        size: 16,
                        color: Colors.white.withValues(alpha: 0.72),
                      ),
                      textAlign: TextAlign.center,
                    ).animate().fadeIn(delay: 360.ms).slideY(begin: 0.12),
                  ],
                ),
              );
            },
          ),
          Positioned(
            bottom: 52,
            left: 28,
            right: 28,
            child: Row(
              children: [
                Row(
                  children: List.generate(_pages.length, (index) {
                    final active = _currentPage == index;
                    return AnimatedContainer(
                      duration: LiquidGlassTokens.springDuration,
                      curve: LiquidGlassTokens.springCurve,
                      margin: const EdgeInsets.only(right: 8),
                      width: active ? 28 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: active
                            ? _pages[_currentPage].color
                            : Colors.white24,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
                const Spacer(),
                LiquidGlassButton(
                  label: _currentPage == _pages.length - 1
                      ? 'Get started'
                      : 'Next',
                  accent: _pages[_currentPage].color,
                  onPressed: () {
                    if (_currentPage == _pages.length - 1) {
                      _finishOnboarding();
                    } else {
                      _pageController.nextPage(
                        duration: LiquidGlassTokens.springDuration,
                        curve: LiquidGlassTokens.springCurve,
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          Positioned(
            top: 56,
            left: 24,
            child: const BrandLogo(size: 28, showText: false),
          ),
          Positioned(
            top: 52,
            right: 16,
            child: LiquidGlassButton(
              label: 'Skip',
              style: LiquidGlassButtonStyle.ghost,
              onPressed: _finishOnboarding,
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingData {
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}
