import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../domain/entities/card.dart';
import '../../../../application/providers/user_provider.dart';
import '../animated_swipe_indicator.dart';

class TrueFalseCardWidget extends ConsumerStatefulWidget {
  final TrueFalseCard card;

  const TrueFalseCardWidget({super.key, required this.card});

  @override
  ConsumerState<TrueFalseCardWidget> createState() =>
      _TrueFalseCardWidgetState();
}

class _TrueFalseCardWidgetState extends ConsumerState<TrueFalseCardWidget>
    with SingleTickerProviderStateMixin {
  bool? _selectedAnswer;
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

  void _handleAnswer(bool answer) {
    if (_hasAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _hasAnswered = true;
    });

    _explanationController.forward();

    if (answer == widget.card.isTrue) {
      ref.read(userProvider.notifier).addXp(3);
    }
  }

  Color _getButtonColor(bool isTrueButton) {
    if (!_hasAnswered) return Colors.white.withOpacity(0.07);
    if (isTrueButton == widget.card.isTrue) {
      return Colors.green.withOpacity(0.7);
    }
    if (isTrueButton == _selectedAnswer) {
      return Colors.red.withOpacity(0.7);
    }
    return Colors.white.withOpacity(0.03);
  }

  Color _getBorderColor(bool isTrueButton) {
    if (!_hasAnswered) return Colors.white24;
    if (isTrueButton == widget.card.isTrue) return Colors.greenAccent;
    if (isTrueButton == _selectedAnswer) return Colors.redAccent;
    return Colors.transparent;
  }

  double _getOpacity(bool isTrueButton) {
    if (!_hasAnswered) return 1.0;
    if (isTrueButton == widget.card.isTrue ||
        isTrueButton == _selectedAnswer) return 1.0;
    return 0.3;
  }

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = _selectedAnswer == widget.card.isTrue;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base deep color
        Container(color: const Color(0xFF00100C)),

        // Top left teal glow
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
                  const Color(0xFF00BFA5).withOpacity(0.18),
                  const Color(0xFF00BFA5).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),

        // Bottom right emerald glow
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
                  const Color(0xFF00E676).withOpacity(0.12),
                  const Color(0xFF00E676).withOpacity(0.0),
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
                  Color(0xFF64FFDA),
                  Color(0xFF00E676),
                  Color(0xFF1DE9B6)
                ],
              ),
            ),
          ),
        ),

        // Scrollable content — right padding for interaction stack
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 60, 64, 140),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Category Tag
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
                          'TRUE OR FALSE · ${widget.card.category}'
                              .toUpperCase(),
                          style: const TextStyle(
                            color: Color(0xFF64FFDA),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.5,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // The Statement
                Text(
                  widget.card.statement,
                  style:
                      Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            height: 1.4,
                            color: Colors.white,
                          ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 48),

                // True / False Buttons Side-by-Side
                Row(
                  children: [
                    Expanded(
                      child: Opacity(
                        opacity: _getOpacity(true),
                        child: _buildAnswerButton(
                          title: 'TRUE',
                          icon: Icons.check_circle_outline,
                          isTrueButton: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Opacity(
                        opacity: _getOpacity(false),
                        child: _buildAnswerButton(
                          title: 'FALSE',
                          icon: Icons.cancel_outlined,
                          isTrueButton: false,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Explanation Box
                if (_hasAnswered)
                  FadeTransition(
                    opacity: _explanationFade,
                    child: SlideTransition(
                      position: _explanationSlide,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isCorrect
                                ? Colors.greenAccent.withOpacity(0.4)
                                : Colors.redAccent.withOpacity(0.4),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              isCorrect
                                  ? '🎉 You got it!'
                                  : '❌ Not quite',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                                color: isCorrect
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

  Widget _buildAnswerButton({
    required String title,
    required IconData icon,
    required bool isTrueButton,
  }) {
    return InkWell(
      onTap: () => _handleAnswer(isTrueButton),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: _getButtonColor(isTrueButton),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _getBorderColor(isTrueButton),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 32,
              color: Colors.white,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
