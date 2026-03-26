import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/user_provider.dart';
import '../../../application/providers/feed_provider.dart';
import '../main_shell.dart';

class TopicSelectionScreen extends ConsumerStatefulWidget {
  const TopicSelectionScreen({super.key});

  @override
  ConsumerState<TopicSelectionScreen> createState() => _TopicSelectionScreenState();
}

class _TopicSelectionScreenState extends ConsumerState<TopicSelectionScreen> {
  final List<String> availableTopics = [
    'General Knowledge',
    'Science & Nature',
    'History',
    'Geography',
    'Entertainment: Film',
    'Entertainment: Music',
    'Science: Mathematics',
    'Art',
    'Vocabulary',
    'Technology',
    'Philosophy',
  ];

  final Set<String> selectedTopics = {};

  void _toggleTopic(String topic) {
    setState(() {
      if (selectedTopics.contains(topic)) {
        selectedTopics.remove(topic);
      } else {
        selectedTopics.add(topic);
      }
    });
  }

  void _onContinue() {
    if (selectedTopics.length < 3) return;
    
    // Save to user profile
    ref.read(userProvider.notifier).updateTopics(selectedTopics.toList());
    
    // Reset and reload the feed with the new filters
    ref.read(feedProvider.notifier).resetFeed();

    // Navigate to the main app feed
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = selectedTopics.length >= 3;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 48),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'What do you want to learn?',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Select at least 3 topics to personalize your feed.',
                style: TextStyle(
                  fontSize: 16,
                  color: canContinue ? Colors.greenAccent : Colors.orangeAccent,
                ),
              ),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Wrap(
                  spacing: 12.0,
                  runSpacing: 16.0,
                  children: availableTopics.map((topic) {
                    final isSelected = selectedTopics.contains(topic);
                    return ChoiceChip(
                      label: Text(
                        topic,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.black : Colors.white70,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (_) => _toggleTopic(topic),
                      selectedColor: Colors.blueAccent,
                      backgroundColor: Colors.white10,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side: BorderSide(
                          color: isSelected ? Colors.blueAccent : Colors.white24,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: SizedBox(
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canContinue ? Colors.blueAccent : Colors.white10,
                    foregroundColor: canContinue ? Colors.white : Colors.white38,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  onPressed: canContinue ? _onContinue : null,
                  child: Text(
                    canContinue ? 'Continue' : '${selectedTopics.length}/3 Selected',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
