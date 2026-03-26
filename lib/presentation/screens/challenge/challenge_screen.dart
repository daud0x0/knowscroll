import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/challenge_provider.dart';
import '../../../domain/entities/card.dart';
import 'challenge_result_screen.dart';

class ChallengeScreen extends ConsumerStatefulWidget {
  const ChallengeScreen({super.key});

  @override
  ConsumerState<ChallengeScreen> createState() => _ChallengeScreenState();
}

class _ChallengeScreenState extends ConsumerState<ChallengeScreen> {
  @override
  void initState() {
    super.initState();
    // Start game on mount
    Future.microtask(
        () => ref.read(challengeProvider.notifier).startChallenge());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(challengeProvider);

    // If finished, navigate to results (using a simple post-frame callback for demo)
    if (state.isFinished && state.questions.isNotEmpty) {
      Future.delayed(Duration.zero, () {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ChallengeResultScreen()),
        );
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Daily Challenge',
            style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Row(
              children: [
                const Icon(Icons.timer_outlined, color: Colors.orangeAccent),
                const SizedBox(width: 4),
                Text(
                  '${state.timeRemaining}s',
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orangeAccent),
                ),
              ],
            ),
          )
        ],
      ),
      body: SafeArea(
        child: state.questions.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  // Progress indicator across the 5 questions
                  LinearProgressIndicator(
                    value: state.questions.isEmpty
                        ? 0
                        : (state.currentIndex) / state.questions.length,
                    backgroundColor: Colors.white12,
                    valueColor: const AlwaysStoppedAnimation(Colors.blueAccent),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Question ${state.currentIndex + 1} of ${state.questions.length}',
                    style: const TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: _buildCurrentQuestion(
                          state.questions[state.currentIndex]),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildCurrentQuestion(KnowledgeCard card) {
    if (card is QuizCard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            card.question,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, height: 1.3),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          ...List.generate(card.options.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  backgroundColor: Colors.white10,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  ref.read(challengeProvider.notifier).submitAnswer(
                      index == card.correctOptionIndex);
                },
                child: Text(
                  card.options[index],
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            );
          }),
        ],
      );
    } else if (card is TrueFalseCard) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            card.statement,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, height: 1.3),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 60),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    backgroundColor: Colors.green.withOpacity(0.2),
                    foregroundColor: Colors.greenAccent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.greenAccent.withOpacity(0.5))),
                  ),
                  icon: const Icon(Icons.check_circle_outline, size: 28),
                  label: const Text('TRUE',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                  onPressed: () => ref
                      .read(challengeProvider.notifier)
                      .submitAnswer(card.isTrue == true),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    backgroundColor: Colors.red.withOpacity(0.2),
                    foregroundColor: Colors.redAccent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(color: Colors.redAccent.withOpacity(0.5))),
                  ),
                  icon: const Icon(Icons.cancel_outlined, size: 28),
                  label: const Text('FALSE',
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2)),
                  onPressed: () => ref
                      .read(challengeProvider.notifier)
                      .submitAnswer(card.isTrue == false),
                ),
              ),
            ],
          )
        ],
      );
    }

    return const Center(child: Text('Unsupported card type'));
  }
}
