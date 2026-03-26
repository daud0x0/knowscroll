import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/feed_provider.dart';
import '../../../application/providers/user_provider.dart';
import '../../../application/providers/analytics_provider.dart';
import '../../../domain/entities/card.dart';
import '../../widgets/cards/fact_card_widget.dart';
import '../../widgets/cards/quiz_card_widget.dart';
import '../../widgets/cards/word_card_widget.dart';
import '../../widgets/cards/true_false_card_widget.dart';
import '../challenge/challenge_screen.dart';
import '../ugc/create_card_screen.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildCardWidget(KnowledgeCard card) {
    switch (card.type) {
      case CardType.fact:
        return FactCardWidget(card: card as FactCard);
      case CardType.quiz:
        return QuizCardWidget(card: card as QuizCard);
      case CardType.word:
        return WordCardWidget(card: card as WordCard);
      case CardType.trueFalse:
        return TrueFalseCardWidget(card: card as TrueFalseCard);
      default:
        return Center(child: Text('Unknown card type: ${card.type}'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(feedProvider);
    final userAsync = ref.watch(userProvider);
    final userProgress = userAsync.value;

    // Calculate progress to next level
    double progress = 0.0;
    if (userProgress != null) {
      final currentXp = userProgress.xp;
      final currentLevel = userProgress.level;
      // Simple formula: each level needs (level * 100) XP. 
      // Base XP for current level: sum of 100*i for i=1..level-1
      int baseXP = 0;
      for (int i = 1; i < currentLevel; i++) baseXP += (i * 100);
      int xpForNextLevel = currentLevel * 100;
      int xpIntoLevel = currentXp - baseXP;
      progress = (xpIntoLevel / xpForNextLevel).clamp(0.0, 1.0);
    }

    return Scaffold(
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FloatingActionButton.small(
              heroTag: 'create_card',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CreateCardScreen()),
                );
              },
              backgroundColor: const Color(0xFF6200EA),
              child: const Icon(Icons.add_card_rounded, color: Colors.white),
            ),
            FloatingActionButton.extended(
              heroTag: 'daily_challenge',
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const ChallengeScreen(),
                    fullscreenDialog: true,
                  ),
                );
              },
              backgroundColor: Colors.orange,
              icon: const Icon(Icons.flash_on, color: Colors.white),
              label: const Text('Daily Challenge', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          if (feedState.cards.isEmpty && feedState.isLoading)
            const Center(child: CircularProgressIndicator())
          else if (feedState.cards.isEmpty && feedState.error != null)
            Center(child: Text('Error: ${feedState.error}'))
          else
            PageView.builder(
              controller: _pageController,
              scrollDirection: Axis.vertical,
              itemCount: feedState.cards.length + (feedState.isLoading ? 1 : 0),
              onPageChanged: (index) {
                // Grant XP and track card view
                ref.read(userProvider.notifier).addXp(1);
                ref.read(userProvider.notifier).incrementCardsViewed();
                // Track in analytics session
                ref.read(analyticsProvider.notifier).onCardSwiped();

                // Load more when reaching near the end
                if (index >= feedState.cards.length - 2) {
                  ref.read(feedProvider.notifier).loadMoreCards();
                }
              },
              itemBuilder: (context, index) {
                if (index == feedState.cards.length) {
                  return const Center(child: CircularProgressIndicator());
                }
                final card = feedState.cards[index];
                
                return Stack(
                  children: [
                    // Card wrapped in a TweenAnimationBuilder for entrance animation
                    TweenAnimationBuilder<double>(
                      key: ValueKey(card.id),
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutBack,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: 0.90 + (0.10 * value),
                          child: Opacity(
                            opacity: value,
                            child: child,
                          ),
                        );
                      },
                      child: _buildCardWidget(card),
                    ),
                    
                    // Right Interaction Stack
                    Positioned(
                      bottom: 120, // Sit above the bottom app bar slightly
                      right: 16,
                      child: _InteractionStack(cardId: card.id),
                    ),
                  ],
                );
              },
            ),

          // User Stats Overlay (top)
          Positioned(
            top: 50,
            left: 20,
            right: 20,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              userProgress != null
                                  ? 'Level ${userProgress.level} • ${userProgress.xp} XP'
                                  : 'Loading...',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: progress,
                                backgroundColor: Colors.white24,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                    Colors.greenAccent),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.orangeAccent.withOpacity(0.4),
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_fire_department_rounded,
                              color: Colors.orange, size: 20),
                          const SizedBox(width: 4),
                          Text(
                            '${userProgress?.streakCount ?? 0}',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractionStack extends StatelessWidget {
  final String cardId;
  const _InteractionStack({required this.cardId});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withOpacity(0.15),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _InteractionButton(
                icon: Icons.favorite_border_rounded,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Liked!'), duration: Duration(seconds: 1)),
                  );
                },
              ),
              const SizedBox(height: 14),
              _SaveButton(cardId: cardId),
              const SizedBox(height: 14),
              _InteractionButton(
                icon: Icons.ios_share_rounded,
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    backgroundColor: Colors.transparent,
                    isScrollControlled: true,
                    builder: (context) => _buildShareBottomSheet(context),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShareBottomSheet(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E1E),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Share this knowledge',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ShareOption(
                icon: Icons.camera_alt,
                label: 'IG Story',
                color: Colors.purpleAccent,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening Instagram...')),
                  );
                },
              ),
              _ShareOption(
                icon: Icons.music_note,
                label: 'TikTok',
                color: Colors.cyanAccent,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening TikTok...')),
                  );
                },
              ),
              _ShareOption(
                icon: Icons.link,
                label: 'Copy Link',
                color: Colors.grey,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Link copied to clipboard!')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _ShareOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShareOption({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withOpacity(0.5)),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _InteractionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _InteractionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, color: Colors.white.withOpacity(0.9), size: 24),
      ),
    );
  }
}

class _SaveButton extends ConsumerWidget {
  final String cardId;
  const _SaveButton({required this.cardId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved =
        ref.watch(userProvider).value?.savedCardIds.contains(cardId) ??
            false;

    return GestureDetector(
      onTap: () => ref.read(userProvider.notifier).toggleSave(cardId),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: isSaved
              ? Theme.of(context).colorScheme.secondary
              : Colors.white.withOpacity(0.9),
          size: 24,
        ),
      ),
    );
  }
}
