import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/user_provider.dart';
import '../../../application/providers/feed_provider.dart';

const List<Map<String, dynamic>> kTopics = [
  {'name': 'Science', 'icon': Icons.science, 'color': Color(0xFF00BCD4)},
  {'name': 'Psychology', 'icon': Icons.psychology, 'color': Color(0xFFAB47BC)},
  {'name': 'Philosophy', 'icon': Icons.lightbulb, 'color': Color(0xFFFFA726)},
  {'name': 'Vocabulary', 'icon': Icons.menu_book, 'color': Color(0xFF26A69A)},
  {'name': 'History', 'icon': Icons.account_balance, 'color': Color(0xFFEF5350)},
  {'name': 'Technology', 'icon': Icons.computer, 'color': Color(0xFF42A5F5)},
  {'name': 'Random', 'icon': Icons.shuffle, 'color': Color(0xFF66BB6A)},
];

class TopicsScreen extends ConsumerWidget {
  const TopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Text(
                'Choose Your Topics',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your feed will be personalized based on selected topics. Select all to see everything.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.white60,
                    ),
              ),
              const SizedBox(height: 32),
              userAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (progress) {
                  final selected = progress.selectedTopics;
                  return Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: kTopics.length,
                      itemBuilder: (context, i) {
                        final topic = kTopics[i];
                        final name = topic['name'] as String;
                        final isSelected = selected.contains(name);
                        final color = topic['color'] as Color;
                        final icon = topic['icon'] as IconData;

                        return GestureDetector(
                          onTap: () {
                            ref.read(userProvider.notifier).toggleTopic(name);
                            // Reset feed so it picks up new filter
                            ref.read(feedProvider.notifier).resetFeed();
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: isSelected
                                  ? color.withOpacity(0.25)
                                  : const Color(0xFF1E1E1E),
                              border: Border.all(
                                color: isSelected ? color : Colors.white12,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(icon,
                                    color: isSelected ? color : Colors.white38,
                                    size: 32),
                                const SizedBox(height: 8),
                                Text(
                                  name,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: isSelected ? color : Colors.white54,
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    margin: const EdgeInsets.only(top: 6),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: color.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Selected',
                                      style: TextStyle(
                                          fontSize: 10, color: color),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
