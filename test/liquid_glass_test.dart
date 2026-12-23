import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/widgets/liquid_glass/liquid_glass.dart';

void main() {
  testWidgets('LiquidGlassSurface renders child', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LiquidGlassSurface(
            child: Text('Glass'),
          ),
        ),
      ),
    );
    expect(find.text('Glass'), findsOneWidget);
  });

  testWidgets('LiquidGlassSurface lightweight mode skips BackdropFilter',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LiquidGlassSurface(
            enableBlur: false,
            child: Text('Lite'),
          ),
        ),
      ),
    );
    expect(find.text('Lite'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('LiquidGlassSurface blur mode uses BackdropFilter',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LiquidGlassSurface(
            enableBlur: true,
            child: Text('Blur'),
          ),
        ),
      ),
    );
    expect(find.text('Blur'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('LiquidGlassChip shows label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: LiquidGlassChip(label: 'Carried over'),
        ),
      ),
    );
    expect(find.text('Carried over'), findsOneWidget);
  });

  testWidgets('LiquidGlassNavBar switches destinations', (tester) async {
    var index = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: LiquidGlassNavBar(
            selectedIndex: index,
            onDestinationSelected: (i) => index = i,
            destinations: const [
              LiquidGlassNavDestination(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
              ),
              LiquidGlassNavDestination(
                icon: Icons.timeline_outlined,
                selectedIcon: Icons.timeline,
                label: 'Schedule',
              ),
            ],
          ),
        ),
      ),
    );
    expect(find.text('Schedule'), findsOneWidget);
    await tester.tap(find.text('Schedule'));
    await tester.pump();
    expect(index, 1);
  });

  testWidgets('LiquidGlassButton invokes onPressed', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiquidGlassButton(
            label: 'Jump',
            onPressed: () => tapped = true,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Jump'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });
}
