import 'dart:math';
import '../../domain/entities/card.dart';
import '../../domain/repositories/card_repository.dart';

import 'mock_knowledge_data.dart';

class MockCardRepository implements CardRepository {
  // Shuffle once and keep the shuffled order for the whole session
  static final List<KnowledgeCard> _shuffledCards = _buildShuffled();

  static List<KnowledgeCard> _buildShuffled() {
    final cards = List<KnowledgeCard>.from(generatedCardsData);
    cards.shuffle(Random());
    return cards;
  }

  @override
  Future<List<KnowledgeCard>> fetchCards({
    int limit = 10,
    int offset = 0,
    String? topic,
    List<String>? topics,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 400));

    // Build filtered pool
    List<KnowledgeCard> pool = _shuffledCards;
    if (topics != null && topics.isNotEmpty) {
      final lowerTopics = topics.map((t) => t.toLowerCase()).toList();
      pool = _shuffledCards.where((c) {
        return lowerTopics.contains(c.category.toLowerCase());
      }).toList();
      // Fall back to full pool if no matching cards found
      if (pool.isEmpty) pool = _shuffledCards;
    }

    final List<KnowledgeCard> result = [];
    for (int i = 0; i < limit; i++) {
      result.add(pool[(offset + i) % pool.length]);
    }
    return result;
  }
}
