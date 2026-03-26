import 'package:flutter/material.dart';

class AnimatedSwipeIndicator extends StatefulWidget {
  final String text;
  
  const AnimatedSwipeIndicator({
    super.key,
    this.text = 'Swipe up for next',
  });

  @override
  State<AnimatedSwipeIndicator> createState() => _AnimatedSwipeIndicatorState();
}

class _AnimatedSwipeIndicatorState extends State<AnimatedSwipeIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: 0.0, end: -8.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _animation.value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.keyboard_arrow_down_rounded,
                  color: Colors.white24, size: 28),
              if (widget.text.isNotEmpty)
                Text(
                  widget.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white24, fontSize: 11),
                ),
            ],
          ),
        );
      },
    );
  }
}
