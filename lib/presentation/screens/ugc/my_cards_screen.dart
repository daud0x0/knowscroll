import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../application/providers/ugc_provider.dart';
import '../../../domain/entities/ugc_card.dart';
import 'create_card_screen.dart';

class MyCardsScreen extends ConsumerWidget {
  const MyCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ugcState = ref.watch(ugcProvider);
    final cards = ugcState.cards.reversed.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D14),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'My Cards',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const CreateCardScreen()),
          );
        },
        backgroundColor: const Color(0xFF6200EA),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Create Card', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: cards.isEmpty
          ? _buildEmptyState(context)
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              itemCount: cards.length,
              itemBuilder: (context, index) {
                final card = cards[index];
                return _UgcCardTile(card: card);
              },
            ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFF6200EA).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.add_card_rounded,
              color: Color(0xFF6200EA),
              size: 38,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No cards yet',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap the button below to create\nyour first knowledge card.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateCardScreen()),
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6200EA), Color(0xFF03DAC6)],
                ),
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF6200EA).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Text(
                'Create Your First Card',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UgcCardTile extends ConsumerStatefulWidget {
  final dynamic card;
  const _UgcCardTile({required this.card});

  @override
  ConsumerState<_UgcCardTile> createState() => _UgcCardTileState();
}

class _UgcCardTileState extends ConsumerState<_UgcCardTile> {
  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final isQuiz = card is UgcQuizCard;
    final isTF = card is UgcTrueFalseCard;
    final status = isQuiz ? card.status : (isTF ? card.status : UgcStatus.pending);
    final isLive = status == UgcStatus.live;

    String question = '';
    String category = '';
    if (isQuiz) { question = card.question; category = card.category; }
    if (isTF)   { question = card.statement; category = card.category; }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF161620),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isLive
              ? const Color(0xFF4CAF50).withOpacity(0.3)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Type icon
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isQuiz
                  ? const Color(0xFF6200EA).withOpacity(0.15)
                  : const Color(0xFF03DAC6).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isQuiz ? Icons.format_list_numbered_rounded : Icons.balance_rounded,
              color: isQuiz ? const Color(0xFF6200EA) : const Color(0xFF03DAC6),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category chip
                Text(
                  category.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    letterSpacing: 1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  question,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600, height: 1.4),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 10),
                // Status badge
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: isLive
                      ? _StatusChip(
                          key: const ValueKey('live'),
                          label: '🟢  Live in Feed',
                          color: const Color(0xFF4CAF50),
                        )
                      : _StatusChip(
                          key: const ValueKey('pending'),
                          label: '🟡  Pending Review',
                          color: Colors.orange,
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

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatusChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
