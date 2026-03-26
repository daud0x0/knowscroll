import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../domain/entities/card.dart';
import '../animated_swipe_indicator.dart';

class FactCardWidget extends StatefulWidget {
  final FactCard card;

  const FactCardWidget({super.key, required this.card});

  @override
  State<FactCardWidget> createState() => _FactCardWidgetState();
}

class _FactCardWidgetState extends State<FactCardWidget> {
  bool _isRevealed = false;

  void _handleTap() {
    if (!_isRevealed) {
      setState(() {
        _isRevealed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Base deep color
          Container(color: const Color(0xFF070B14)),

          // Top left aurora glow
          Positioned(
            top: -150,
            left: -100,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF29B6F6).withOpacity(0.25),
                    const Color(0xFF29B6F6).withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          // Bottom right deep indigo glow
          Positioned(
            bottom: -200,
            right: -150,
            child: Container(
              width: 500,
              height: 500,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF3F51B5).withOpacity(0.2),
                    const Color(0xFF3F51B5).withOpacity(0.0),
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
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF81D4FA).withOpacity(0.8),
                    const Color(0xFF29B6F6),
                    const Color(0xFF0288D1).withOpacity(0.8),
                  ],
                ),
              ),
            ),
          ),

          // Main scrollable content — padded to avoid overlays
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
                            widget.card.category.toUpperCase(),
                            style: const TextStyle(
                              color: Color(0xFFB3E5FC),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2.5,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Fact text
                  Text(
                    widget.card.fact,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          height: 1.35,
                          color: Colors.white,
                        ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // CTA or explanation
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 350),
                    crossFadeState: _isRevealed
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF29B6F6).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                              color:
                                  const Color(0xFF29B6F6).withOpacity(0.25)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.touch_app_rounded,
                                color: Color(0xFF81D4FA), size: 18),
                            SizedBox(width: 8),
                            Text(
                              "Tap to Reveal Context",
                              style: TextStyle(
                                color: Color(0xFF81D4FA),
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    secondChild: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.15),
                                ),
                              ),
                              child: Text(
                                widget.card.explanation,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      height: 1.6,
                                      color: Colors.white.withOpacity(0.9),
                                      fontWeight: FontWeight.w400,
                                    ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.public,
                                size: 14, color: Colors.white38),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Source: ${widget.card.source}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: Colors.white54,
                                      letterSpacing: 0.5,
                                    ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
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
      ),
    );
  }
}
