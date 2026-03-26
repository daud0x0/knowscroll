import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/user_provider.dart';

class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final currentProgress = userAsync.value;

    final int userXp = currentProgress?.xp ?? 0;
    
    // Mock Leaderboard Data
    final List<Map<String, dynamic>> topUsers = [
      {'name': 'Alex_Einstein', 'xp': 4520, 'avatar': Icons.person},
      {'name': 'HistoryBuff99', 'xp': 3900, 'avatar': Icons.face},
      {'name': 'ScienceGuy', 'xp': 3150, 'avatar': Icons.sentiment_satisfied},
      {'name': 'LunaLove', 'xp': 2800, 'avatar': Icons.mood},
      {'name': 'TriviaMaster', 'xp': 2100, 'avatar': Icons.cruelty_free},
    ];

    // Insert current user into the sorted list for visualization
    final List<Map<String, dynamic>> combined = List.from(topUsers);
    combined.add({'name': 'You', 'xp': userXp, 'avatar': Icons.account_circle, 'isCurrentUser': true});
    combined.sort((a, b) => b['xp'].compareTo(a['xp']));

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Global Leaderboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Text(
                'Top Learners This Week',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: combined.length,
                itemBuilder: (context, index) {
                  final user = combined[index];
                  final isCurrentUser = user['isCurrentUser'] == true;
                  
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isCurrentUser ? Colors.blueAccent.withOpacity(0.2) : Colors.white10,
                      borderRadius: BorderRadius.circular(16),
                      border: isCurrentUser 
                        ? Border.all(color: Colors.blueAccent.withOpacity(0.5))
                        : null,
                    ),
                    child: Row(
                      children: [
                        Text(
                          '#${index + 1}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: index < 3 ? Colors.amber : Colors.white54,
                          ),
                        ),
                        const SizedBox(width: 16),
                        CircleAvatar(
                          backgroundColor: Colors.white24,
                          child: Icon(user['avatar'] as IconData, color: Colors.white),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            user['name'] as String,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: isCurrentUser ? FontWeight.bold : FontWeight.w500,
                              color: isCurrentUser ? Colors.blueAccent : Colors.white,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${user['xp']} XP',
                            style: const TextStyle(
                              color: Colors.orangeAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
