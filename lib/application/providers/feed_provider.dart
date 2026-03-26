import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/card.dart';
import '../../data/repositories/mock_card_repository.dart';
import '../../domain/entities/ugc_card.dart';
import 'user_provider.dart';
import 'ugc_provider.dart';

final cardRepositoryProvider = Provider((ref) => MockCardRepository());

class FeedState {
  final List<KnowledgeCard> cards;
  final bool isLoading;
  final String? error;

  FeedState({
    this.cards = const [],
    this.isLoading = false,
    this.error,
  });

  FeedState copyWith({
    List<KnowledgeCard>? cards,
    bool? isLoading,
    String? error,
  }) {
    return FeedState(
      cards: cards ?? this.cards,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class FeedNotifier extends Notifier<FeedState> {
  late MockCardRepository _repository;
  int _offset = 0;
  static const int _limit = 5;

  @override
  FeedState build() {
    _repository = ref.watch(cardRepositoryProvider);
    // Re-build feed when UGC cards change (new approval)
    ref.listen(ugcProvider, (_, __) => _refreshUgcInjection());
    Future.microtask(() => loadMoreCards());
    return FeedState();
  }

  Future<void> loadMoreCards() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true);
    try {
      final userAsync = ref.read(userProvider);
      final topics = userAsync.value?.selectedTopics ?? [];

      final newCards = await _repository.fetchCards(
        limit: _limit,
        offset: _offset,
        topics: topics.isEmpty ? null : topics,
      );
      _offset += newCards.length;

      final merged = _injectUgcCards([...state.cards, ...newCards]);
      state = state.copyWith(cards: merged, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Injects live UGC cards into the feed at every 5th slot.
  List<KnowledgeCard> _injectUgcCards(List<KnowledgeCard> baseCards) {
    final liveUgc = ref.read(ugcProvider).liveCards;
    if (liveUgc.isEmpty) return baseCards;

    final result = <KnowledgeCard>[];
    int ugcIndex = 0;
    for (int i = 0; i < baseCards.length; i++) {
      result.add(baseCards[i]);
      // Every 5th card (after index), insert a UGC card if not already one
      if ((i + 1) % 5 == 0 && ugcIndex < liveUgc.length) {
        result.add(liveUgc[ugcIndex++]);
      }
    }
    return result;
  }

  void _refreshUgcInjection() {
    // Remove old injected UGC and re-inject updated list
    final withoutUgc = state.cards
        .where((c) => c is! UgcQuizCard && c is! UgcTrueFalseCard)
        .toList();
    state = state.copyWith(cards: _injectUgcCards(withoutUgc));
  }

  void resetFeed() {
    _offset = 0;
    state = FeedState();
    loadMoreCards();
  }
}

final feedProvider = NotifierProvider<FeedNotifier, FeedState>(() {
  return FeedNotifier();
});
