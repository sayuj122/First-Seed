import 'package:flutter/material.dart';

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.icon,
    required this.colors,
    this.size = 56,
    this.heroTag,
  });

  final IconData icon;
  final List<Color> colors;
  final double size;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final badge = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(icon, color: Colors.white, size: size * 0.5),
    );

    final tag = heroTag;
    if (tag == null) return badge;
    return Hero(tag: tag, child: badge);
  }
}
