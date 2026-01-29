import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:confetti/confetti.dart';
import '../models/wins_vault_entry.dart';
import '../services/hive_service.dart';
import '../widgets/brand_logo.dart';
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
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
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
      appBar: AppBar(
        title: const BrandLogo(size: 28),
      ),
      body: Stack(
        children: [
          ValueListenableBuilder(
            valueListenable: hiveService.winsBox.listenable(),
            builder: (context, Box<WinsVaultEntry> box, _) {
              if (box.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('No wins recorded yet.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        onPressed: () => _showAddWinDialog(context),
                        child: const Text('Log a Win'),
                      ),
                    ],
                  ),
                );
              }

              final wins = box.values.toList()..sort((a, b) => b.date.compareTo(a.date));

              return ListView.builder(
                itemCount: wins.length,
                padding: const EdgeInsets.all(16),
                itemBuilder: (context, index) {
                  final win = wins[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.amber.withOpacity(0.2),
                        child: const Icon(Icons.emoji_events, color: Colors.amber),
                      ),
                      title: Text(win.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(win.description),
                          const SizedBox(height: 4),
                          Text(
                            DateFormat.yMMMd().format(win.date),
                            style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                          ),
                        ],
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () {
                          box.delete(win.id);
                        },
                      ),
                    ),
                  ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, curve: Curves.easeOut);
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
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
                Colors.amber,
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'vault_fab',
        onPressed: () => _showAddWinDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddWinDialog(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Celebrate a Win!'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  hintText: 'e.g. Finished the API',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Details about your win...',
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty) {
                  _addWin(context, titleController.text, descController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add to Vault'),
            ),
          ],
        );
      },
    );
  }

  void _addWin(BuildContext context, String title, String description) {
    final hiveService = Provider.of<HiveService>(context, listen: false);
    final newWin = WinsVaultEntry(
      id: const Uuid().v4(),
      title: title,
      description: description,
      date: DateTime.now(),
    );
    hiveService.updateWin(newWin);
    
    _triggerWinCelebration();
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Win added to the Vault! 🎉')),
    );
  }
}
