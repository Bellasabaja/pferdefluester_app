import 'dart:math';

import 'package:flutter/material.dart';

class PawAnimation extends StatefulWidget {
  const PawAnimation({
    super.key,
    required this.pawController,
    required this.index,
  });

  final AnimationController pawController;
  final int index;

  @override
  State<PawAnimation> createState() => _PawAnimationState();
}

class _PawAnimationState extends State<PawAnimation> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.pawController,
      builder: (context, child) {
        double progress =
            (widget.pawController.value + widget.index * 0.25) % 1.0;

        double x = progress * MediaQuery.of(context).size.width;
        double y = sin(progress * pi) * -10;
        double rotation = (progress - 0.5) * 0.5;

        double opacity = progress < 0.2
            ? progress * 5
            : (progress > 0.8 ? (1 - progress) * 5 : 1);

        return Opacity(
          opacity: opacity.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(x, y),
            child: Transform.rotate(
              angle: rotation,
              child: const Text('🧲', style: TextStyle(fontSize: 60)),
            ),
          ),
        );
      },
    );
  }
}
