import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/entities/card.dart';
import '../../../../application/providers/user_provider.dart';
import '../animated_swipe_indicator.dart';

class QuizCardWidget extends ConsumerStatefulWidget {
  final QuizCard card;

  const QuizCardWidget({super.key, required this.card});

  @override
  ConsumerState<QuizCardWidget> createState() => _QuizCardWidgetState();
}

class _QuizCardWidgetState extends ConsumerState<QuizCardWidget>
    with SingleTickerProviderStateMixin {
  int? _selectedIndex;
  bool _hasAnswered = false;
  late AnimationController _explanationController;
  late Animation<double> _explanationFade;
  late Animation<Offset> _explanationSlide;

  @override
  void initState() {
    super.initState();
    _explanationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _explanationFade = CurvedAnimation(
        parent: _explanationController, curve: Curves.easeOut);
    _explanationSlide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _explanationController, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _explanationController.dispose();
    super.dispose();
  }

  void _handleOptionTap(int index) {
    if (_hasAnswered) return;

    setState(() {
      _selectedIndex = index;
      _hasAnswered = true;
    });

    _explanationController.forward();

    if (index == widget.card.correctOptionIndex) {
      ref.read(userProvider.notifier).addXp(5);
    }
  }

  Color _getOptionBgColor(int index) {
    if (!_hasAnswered) return Colors.white.withOpacity(0.07);
    if (index == widget.card.correctOptionIndex) {
      return const Color(0xFF1B5E20).withOpacity(0.7);
    } else if (index == _selectedIndex) {
      return const Color(0xFF7F0000).withOpacity(0.7);
    }
    return Colors.white.withOpacity(0.03);
  }

  Color _getOptionBorderColor(int index) {
    if (!_hasAnswered) return Colors.white.withOpacity(0.15);
    if (index == widget.card.correctOptionIndex) return Colors.greenAccent;
    if (index == _selectedIndex) return Colors.redAccent;
    return Colors.white12;
  }

  double _getOptionOpacity(int index) {
    if (!_hasAnswered) return 1.0;
    if (index == widget.card.correctOptionIndex) return 1.0;
    if (index == _selectedIndex) return 1.0;
    return 0.4;
  }

  Widget? _getOptionTrailing(int index) {
    if (!_hasAnswered) return null;
    if (index == widget.card.correctOptionIndex) {
      return const Icon(Icons.check_circle, color: Colors.green, size: 22);
    }
    if (index == _selectedIndex) {
      return const Icon(Icons.cancel, color: Colors.red, size: 22);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Base deep color
        Container(color: const Color(0xFF100500)),

        // Top left orange glow
        Positioned(
          top: -100,
          left: -150,
          child: Container(
            width: 500,
            height: 500,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFFF6D00).withOpacity(0.18),
                  const Color(0xFFFF6D00).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),

        // Bottom right deep red glow
        Positioned(
          bottom: -150,
          right: -100,
          child: Container(
            width: 450,
            height: 450,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFFD50000).withOpacity(0.15),
                  const Color(0xFFD50000).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),

        // Top accent line
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 4,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFFF9100),
                  Color(0xFFFF6D00),
                  Color(0xFFFF3D00)
                ],
              ),
            ),
          ),
        ),

        // Scrollable content — right padding leaves room for interaction stack
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 60, 64, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Category chip
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.2),
                            width: 1.2,
                          ),
                        ),
                        child: Text(
                          'QUIZ · ${widget.card.category}'.toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFFFFD180),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Question
                Text(
                  widget.card.question,
                  style:
                      Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            height: 1.4,
                            color: Colors.white,
                          ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                // Options
                ...List.generate(
                  widget.card.options.length,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Opacity(
                      opacity: _getOptionOpacity(index),
                      child: InkWell(
                        onTap: () => _handleOptionTap(index),
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 350),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 16),
                          decoration: BoxDecoration(
                            color: _getOptionBgColor(index),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _getOptionBorderColor(index),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.card.options[index],
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              if (_getOptionTrailing(index) != null) ...[
                                const SizedBox(width: 8),
                                _getOptionTrailing(index)!,
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // Animated explanation
                if (_hasAnswered)
                  FadeTransition(
                    opacity: _explanationFade,
                    child: SlideTransition(
                      position: _explanationSlide,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.15)),
                          ),
                          child: Column(
                            children: [
                              Text(
                                _selectedIndex ==
                                        widget.card.correctOptionIndex
                                    ? '🎉 Correct!'
                                    : '❌ Not quite',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                  color: _selectedIndex ==
                                          widget.card.correctOptionIndex
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                widget.card.explanation,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 1.6,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Bottom swipe hint
        const Positioned(
          bottom: 80,
          left: 0,
          right: 0,
          child: AnimatedSwipeIndicator(),
        ),
      ],
    );
  }
}
