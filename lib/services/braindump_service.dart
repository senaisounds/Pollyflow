class BrainDumpResult {
  final String projectName;
  final String description;
  final List<String> microTasks;

  BrainDumpResult({
    required this.projectName,
    required this.description,
    required this.microTasks,
  });
}

class BrainDumpService {
  // In a production app, this would call OpenAI or Gemini API
  // For now, we use a rule-based mock to demonstrate the power of the feature
  Future<BrainDumpResult> processChaos(String input) async {
    // Simulate API delay
    await Future.delayed(const Duration(seconds: 2));

    final String text = input.toLowerCase();
    
    if (text.contains('kitchen') || text.contains('remodel') || text.contains('paint')) {
      return BrainDumpResult(
        projectName: 'Kitchen Refresh',
        description: 'Transforming the kitchen into a modern cooking space.',
        microTasks: ['Buy paint samples', 'Clear countertops', 'Choose new cabinet handles'],
      );
    } else if (text.contains('vacation') || text.contains('trip') || text.contains('flight')) {
      return BrainDumpResult(
        projectName: 'Summer Escape',
        description: 'Planning the perfect stress-free summer vacation.',
        microTasks: ['Check passport expiry', 'Book flight to Hawaii', 'Pack light clothes'],
      );
    } else if (text.contains('app') || text.contains('code') || text.contains('flutter')) {
      return BrainDumpResult(
        projectName: 'Polyflow Dev',
        description: 'Building the ultimate neurodivergent productivity tool.',
        microTasks: ['Test gravity physics', 'Refine focus timer', 'Upload to TestFlight'],
      );
    }

    // Default Fallback
    return BrainDumpResult(
      projectName: 'New Mission',
      description: 'A new adventure born from a brain dump.',
      microTasks: ['Take the first tiny step', 'Clear mental space', 'Stay in flow'],
    );
  }
}

