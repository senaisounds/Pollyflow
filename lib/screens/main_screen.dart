import 'package:flutter/material.dart';
import '../theme/ambient_glass_mood.dart';
import '../theme/liquid_glass_tokens.dart';
import '../widgets/liquid_glass/liquid_glass_nav_bar.dart';
import 'home_screen.dart';
import 'quests_screen.dart';
import 'vault_screen.dart';
import 'inspiration_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  /// Floating glass bar height + breathing room above the home indicator.
  static const double _navClearance = 96;

  final List<Widget> _screens = const [
    HomeScreen(),
    QuestsScreen(),
    VaultScreen(),
    InspirationScreen(),
  ];

  static const _destinations = [
    LiquidGlassNavDestination(
      icon: Icons.bubble_chart_outlined,
      selectedIcon: Icons.bubble_chart,
      label: 'Home',
    ),
    LiquidGlassNavDestination(
      icon: Icons.view_timeline_outlined,
      selectedIcon: Icons.view_timeline,
      label: 'Schedule',
    ),
    LiquidGlassNavDestination(
      icon: Icons.inventory_2_outlined,
      selectedIcon: Icons.inventory_2,
      label: 'Vault',
    ),
    LiquidGlassNavDestination(
      icon: Icons.lightbulb_outline,
      selectedIcon: Icons.lightbulb,
      label: 'Inspire',
    ),
  ];

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final bottomInset = media.padding.bottom + _navClearance;

    return Scaffold(
      backgroundColor: LiquidGlassTokens.voidBlack,
      extendBody: true,
      body: Stack(
        children: [
          // Soft atmospheric wash behind every tab — tracks Ambient Glass Mood.
          Positioned.fill(
            child: ValueListenableBuilder<AmbientGlassMood>(
              valueListenable: AmbientGlass.notifier,
              builder: (context, mood, _) {
                return AnimatedContainer(
                  duration: LiquidGlassTokens.springDuration,
                  curve: LiquidGlassTokens.springCurve,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.55),
                      radius: 1.15,
                      colors: [
                        Color.lerp(mood.backdropTop, mood.accent, 0.16) ??
                            mood.backdropTop,
                        mood.backdropMid,
                        mood.backdropBottom,
                      ],
                      stops: const [0.0, 0.55, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),
          // Keep tabs mounted for instant switching; TickerMode pauses
          // off-tab animations (home lava wash, gravity, etc.).
          MediaQuery(
            data: media.copyWith(
              padding: media.padding.copyWith(bottom: bottomInset),
            ),
            child: IndexedStack(
              index: _selectedIndex,
              children: [
                for (var i = 0; i < _screens.length; i++)
                  TickerMode(
                    enabled: i == _selectedIndex,
                    child: _screens[i],
                  ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: LiquidGlassNavBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: _destinations,
      ),
    );
  }
}
