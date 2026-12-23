import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import '../models/wins_vault_entry.dart';
import '../services/hive_service.dart';
import '../services/haptic_service.dart';
import '../widgets/brand_logo.dart';
import '../widgets/liquid_glass/liquid_glass.dart';
import 'package:flutter_animate/flutter_animate.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _triggerWinCelebration() {
    _confettiController.play();
  }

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
          ValueListenableBuilder(
            valueListenable: hiveService.winsBox.listenable(),
            builder: (context, Box<WinsVaultEntry> box, _) {
              if (box.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: LiquidGlassCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.inventory_2_outlined,
                            size: 48,
                            color: LiquidGlassTokens.accent,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No wins recorded yet',
                            style: LiquidGlassTokens.title(),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Celebrate the small stuff — it compounds.',
                            textAlign: TextAlign.center,
                            style: LiquidGlassTokens.caption(),
                          ),
                          const SizedBox(height: 18),
                          LiquidGlassButton(
                            label: 'Log a Win',
                            icon: Icons.emoji_events_outlined,
                            onPressed: () => _showAddWinDialog(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final wins = box.values.toList()
                ..sort((a, b) => b.date.compareTo(a.date));

              return ListView.builder(
                itemCount: wins.length,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                itemBuilder: (context, index) {
                  final win = wins[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: LiquidGlassSurface(
                      enableBlur: false,
                      showChromatic: false,
                      borderRadius: LiquidGlassTokens.continuousRadius(
                        LiquidGlassTokens.radiusMd,
                      ),
                      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
                      tint: const Color(0xFFFBBF24),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFFFBBF24)
                                  .withValues(alpha: 0.18),
                              border: Border.all(
                                color: const Color(0xFFFBBF24)
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: const Icon(
                              Icons.emoji_events,
                              color: Color(0xFFFBBF24),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  win.title,
                                  style: LiquidGlassTokens.title(size: 15),
                                ),
                                if (win.description.trim().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    win.description,
                                    style: LiquidGlassTokens.body(size: 13),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Text(
                                  DateFormat.yMMMd().format(win.date),
                                  style: LiquidGlassTokens.monoTime(
                                    color: Colors.white54,
                                    size: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          LiquidGlassIconButton(
                            icon: Icons.delete_outline_rounded,
                            size: 34,
                            tooltip: 'Remove',
                            onPressed: () {
                              HapticService.light();
                              box.delete(win.id);
                            },
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 320.ms)
                      .slideY(begin: 0.06, curve: Curves.easeOut);
                },
              );
            },
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                LiquidGlassTokens.accent,
                Colors.amber,
                Colors.orangeAccent,
                Colors.tealAccent,
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: LiquidGlassFab(
        icon: Icons.add_rounded,
        onPressed: () => _showAddWinDialog(context),
      ),
    );
  }

  void _showAddWinDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 12,
            right: 12,
          ),
          child: LiquidGlassCard(
            animateIn: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Celebrate a win', style: LiquidGlassTokens.display(size: 22)),
                const SizedBox(height: 6),
                Text(
                  'No win is too small to stash.',
                  style: LiquidGlassTokens.caption(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Finished the API',
                    labelStyle: TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  style: const TextStyle(color: Colors.white),
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: 'Details',
                    hintText: 'What felt good about it?',
                    labelStyle: TextStyle(color: Colors.white54),
                    filled: true,
                    fillColor: Colors.white.withValues(alpha: 0.05),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                LiquidGlassButton(
                  label: 'Save win',
                  icon: Icons.emoji_events_outlined,
                  expand: true,
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) return;
                    final hive =
                        Provider.of<HiveService>(context, listen: false);
                    final win = WinsVaultEntry(
                      id: const Uuid().v4(),
                      title: titleController.text.trim(),
                      description: descController.text.trim(),
                      date: DateTime.now(),
                    );
                    hive.winsBox.put(win.id, win);
                    Navigator.pop(context);
                    _triggerWinCelebration();
                    HapticService.success();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
