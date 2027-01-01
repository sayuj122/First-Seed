import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AnimatedPlantIllustration extends StatefulWidget {
  const AnimatedPlantIllustration({super.key, this.size = 220});

  final double size;

  @override
  State<AnimatedPlantIllustration> createState() => _AnimatedPlantIllustrationState();
}

class _AnimatedPlantIllustrationState extends State<AnimatedPlantIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Lottie.asset(
        'assets/animations/plant_growth.json',
        controller: _controller,
        fit: BoxFit.contain,
        onLoaded: (composition) {
          _controller
            ..duration = composition.duration
            ..forward();
        },
      ),
    );
  }
}
