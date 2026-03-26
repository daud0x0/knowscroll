import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/user_provider.dart';
import '../../../application/providers/feed_provider.dart';
import '../../../domain/entities/card.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final feedState = ref.watch(feedProvider);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (progress) {
            final savedIds = progress.savedCardIds;

            if (savedIds.isEmpty) {
              return _buildEmptyState(context);
            }

            final allCards = feedState.cards;
            final savedCards =
                allCards.where((c) => savedIds.contains(c.id)).toList();

            final words = savedCards.whereType<WordCard>().toList();
            final facts = savedCards.whereType<FactCard>().toList();
            final quizzes = savedCards.whereType<QuizCard>().toList();

            if (savedCards.isEmpty) {
              return _buildLoadingCards(context, savedIds.length);
            }

            return DefaultTabController(
              length: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: Text(
                      'Saved Cards',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TabBar(
                    indicatorColor: const Color(0xFF03DAC6),
                    indicatorWeight: 3,
                    indicatorSize: TabBarIndicatorSize.label,
                    labelColor: const Color(0xFF03DAC6),
                    unselectedLabelColor: Colors.white38,
                    labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13),
                    tabs: [
                      Tab(text: 'Words (${words.length})'),
                      Tab(text: 'Facts (${facts.length})'),
                      Tab(text: 'Quizzes (${quizzes.length})'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _buildTileList(context, ref, words),
                        _buildTileList(context, ref, facts),
                        _buildTileList(context, ref, quizzes),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.05),
            ),
            child: const Icon(Icons.bookmark_border,
                size: 52, color: Colors.white30),
          ),
          const SizedBox(height: 20),
          Text(
            'Nothing saved yet',
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(color: Colors.white70, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 48),
            child: Text(
              'Tap the bookmark icon on any card to save it here.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.white38),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCards(BuildContext context, int count) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'Loading $count saved card${count == 1 ? '' : 's'}...',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.white54),
          ),
          const SizedBox(height: 8),
          Text(
            'Scroll through the feed to load saved cards.',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.white38),
          ),
        ],
      ),
    );
  }

  Widget _buildTileList(
      BuildContext context, WidgetRef ref, List<KnowledgeCard> cards) {
    if (cards.isEmpty) {
      return Center(
        child: Text(
          'No saved cards of this type',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: Colors.white38),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        return _SavedCardTile(
          card: cards[index],
          onUnsave: () =>
              ref.read(userProvider.notifier).toggleSave(cards[index].id),
        );
      },
    );
  }
}

class _SavedCardTile extends StatelessWidget {
  final KnowledgeCard card;
  final VoidCallback onUnsave;

  const _SavedCardTile({required this.card, required this.onUnsave});

  String get _title {
    if (card is WordCard) return (card as WordCard).word;
    if (card is FactCard) return (card as FactCard).fact;
    if (card is QuizCard) return (card as QuizCard).question;
    return '';
  }

  String get _subtitle {
    if (card is WordCard) return (card as WordCard).definition;
    if (card is FactCard) return (card as FactCard).explanation;
    if (card is QuizCard) {
      final q = card as QuizCard;
      return q.options.join('  ·  ');
    }
    return '';
  }

  List<Color> get _gradientColors {
    switch (card.type) {
      case CardType.word:
        return [const Color(0xFF1A0D3D), const Color(0xFF120A2A)];
      case CardType.fact:
        return [const Color(0xFF0A1628), const Color(0xFF070F1C)];
      case CardType.quiz:
        return [const Color(0xFF1A0D00), const Color(0xFF120A00)];
      default:
        return [const Color(0xFF1E1E1E), const Color(0xFF141414)];
    }
  }

  Color get _accentColor {
    switch (card.type) {
      case CardType.word:
        return const Color(0xFF03DAC6);
      case CardType.fact:
        return const Color(0xFF29B6F6);
      case CardType.quiz:
        return const Color(0xFFFFA000);
      default:
        return Colors.white54;
    }
  }

  String get _typeLabel {
    switch (card.type) {
      case CardType.word:
        return 'VOCABULARY';
      case CardType.fact:
        return card.category.toUpperCase();
      case CardType.quiz:
        return 'QUIZ';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _gradientColors,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _accentColor.withOpacity(0.2)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 8, 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Left accent bar
            Container(
              width: 3,
              height: 70,
              margin: const EdgeInsets.only(right: 14, top: 2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_accentColor, _accentColor.withOpacity(0.2)],
                ),
              ),
            ),

            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _accentColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _typeLabel,
                      style: TextStyle(
                        color: _accentColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Title
                  Text(
                    _title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 5),
                  // Subtitle
                  Text(
                    _subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // Unsave button
            IconButton(
              onPressed: onUnsave,
              icon: Icon(Icons.bookmark, color: _accentColor, size: 22),
              tooltip: 'Remove from saved',
            ),
          ],
        ),
      ),
    );
  }
}
