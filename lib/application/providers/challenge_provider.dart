import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/card.dart';
import '../../data/repositories/mock_card_repository.dart';
import 'feed_provider.dart';
import 'user_provider.dart';

class ChallengeState {
  final List<KnowledgeCard> questions;
  final int currentIndex;
  final int score;
  final int timeRemaining;
  final bool isFinished;
  final bool isPlaying;

  ChallengeState({
    this.questions = const [],
    this.currentIndex = 0,
    this.score = 0,
    this.timeRemaining = 30, // 30 seconds for 5 questions
    this.isFinished = false,
    this.isPlaying = false,
  });

  ChallengeState copyWith({
    List<KnowledgeCard>? questions,
    int? currentIndex,
    int? score,
    int? timeRemaining,
    bool? isFinished,
    bool? isPlaying,
  }) {
    return ChallengeState(
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      score: score ?? this.score,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      isFinished: isFinished ?? this.isFinished,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }
}

class ChallengeNotifier extends Notifier<ChallengeState> {
  Timer? _timer;

  @override
  ChallengeState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    return ChallengeState();
  }

  Future<void> startChallenge() async {
    // Stop any existing session
    _timer?.cancel();
    
    // Fetch 5 random cards that are strictly Quiz or TrueFalse
    final repo = ref.read(cardRepositoryProvider);
    // Since we're mocking, we just fetch a handful and filter
    final allCards = await repo.fetchCards(limit: 50);
    final eligible = allCards
        .where((c) => c.type == CardType.quiz || c.type == CardType.trueFalse)
        .toList();
    
    // Shuffle and pick 5
    eligible.shuffle();
    final questions = eligible.take(5).toList();

    state = ChallengeState(
      questions: questions,
      isPlaying: true,
      timeRemaining: 30,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.timeRemaining > 0 && !state.isFinished) {
        state = state.copyWith(timeRemaining: state.timeRemaining - 1);
      } else {
        _endChallenge();
      }
    });
  }

  void submitAnswer(bool isCorrect) {
    if (state.isFinished || !state.isPlaying) return;

    final newScore = isCorrect ? state.score + 1 : state.score;
    
    if (state.currentIndex < state.questions.length - 1) {
      state = state.copyWith(
        score: newScore,
        currentIndex: state.currentIndex + 1,
      );
    } else {
      // Finished all questions
      state = state.copyWith(score: newScore);
      _endChallenge();
    }
  }

  void _endChallenge() {
    _timer?.cancel();
    state = state.copyWith(isFinished: true, isPlaying: false);
    
    // Grant XP linearly based on score. If 5/5, they get a bonus (e.g. 20XP total)
    int xpEarned = state.score * 3; 
    if (state.score == state.questions.length) xpEarned = 20;

    if (xpEarned > 0) {
      ref.read(userProvider.notifier).addXp(xpEarned);
    }
  }
}

final challengeProvider =
    NotifierProvider<ChallengeNotifier, ChallengeState>(() {
  return ChallengeNotifier();
});
