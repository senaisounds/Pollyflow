import 'package:flutter/material.dart';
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
    return Scaffold(
      backgroundColor: LiquidGlassTokens.voidBlack,
      extendBody: true,
      body: Stack(
        children: [
          // Soft atmospheric wash behind every tab
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF141821),
                    LiquidGlassTokens.voidBlack,
                    Color(0xFF0D1218),
                  ],
                ),
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(opacity: animation, child: child);
            },
            child: KeyedSubtree(
              key: ValueKey(_selectedIndex),
              child: _screens[_selectedIndex],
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
