import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:polyflow/models/time_block.dart';
import 'package:polyflow/models/time_block_kind.dart';
import 'package:polyflow/services/focus_audio/focus_audio_controller.dart';
import 'package:polyflow/services/wind_down_summary.dart';
import 'package:polyflow/theme/ambient_glass_mood.dart';
import 'package:polyflow/widgets/liquid_glass/ambient_mood_picker.dart';
import 'package:polyflow/widgets/liquid_glass/liquid_glass_nav_bar.dart';
import 'package:polyflow/widgets/schedule/check_off_burst.dart';
import 'package:polyflow/widgets/schedule/focus_audio_controls.dart';
import 'package:polyflow/widgets/schedule/focus_waveform.dart';
import 'package:polyflow/widgets/schedule/wind_down_strip.dart';

void main() {
  testWidgets('AmbientMoodPicker selects a mood', (tester) async {
    AmbientGlassMood? picked;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AmbientMoodPicker(
            selectedId: AmbientGlassMoodId.calmTeal,
            onSelected: (m) => picked = m,
          ),
        ),
      ),
    );
    expect(find.text('Warm Dawn'), findsOneWidget);
    await tester.tap(find.text('Warm Dawn'));
    await tester.pump();
    expect(picked?.id, AmbientGlassMoodId.warmDawn);
  });

  testWidgets('WindDownStrip shows supporting line', (tester) async {
    final day = DateTime(2026, 3, 23, 9);
    final summary = WindDownSummary.fromBlocks([
      TimeBlock(
        id: '1',
        title: 'Deep work',
        projectId: 'p',
        startTime: day,
        endTime: day.add(const Duration(hours: 1)),
        isCompleted: true,
        kind: TimeBlockKind.deepWork,
      ),
    ]);

    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: WindDownStrip(
            summary: summary,
            onOpen: () => opened = true,
          ),
        ),
      ),
    );
    expect(find.text('Wind down'), findsOneWidget);
    expect(find.textContaining('done'), findsOneWidget);
    await tester.tap(find.text('Wind down'));
    await tester.pump();
    expect(opened, isTrue);
  });

  testWidgets('CheckOffBurst toggles and shows completed icon', (tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return CheckOffBurst(
                completed: completed,
                onToggle: () => setState(() => completed = !completed),
              );
            },
          ),
        ),
      ),
    );
    expect(find.byIcon(Icons.circle_outlined), findsOneWidget);
    await tester.tap(find.byType(CheckOffBurst));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
  });

  testWidgets('FocusAudioControls renders without crashing', (tester) async {
    final controller = FocusAudioController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FocusAudioControls(controller: controller),
        ),
      ),
    );
    expect(find.byType(FocusAudioControls), findsOneWidget);
    expect(find.byIcon(Icons.graphic_eq_rounded), findsOneWidget);
  });

  testWidgets('FocusWaveform idle paints without ticker thrash', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: FocusWaveformIdle(),
        ),
      ),
    );
    expect(find.byType(FocusWaveform), findsOneWidget);
  });

  testWidgets('LiquidGlassNavBar still switches destinations', (tester) async {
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
    await tester.tap(find.text('Schedule'));
    await tester.pump();
    expect(index, 1);
  });
}
