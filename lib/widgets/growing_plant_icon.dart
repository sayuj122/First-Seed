import 'package:flutter/material.dart';

class GrowingPlantIcon extends StatelessWidget {
  const GrowingPlantIcon({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/animations/growing_plant.gif',
      width: size,
      height: size,
      fit: BoxFit.contain,
    );
  }
}
