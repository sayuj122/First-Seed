import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedPlantIllustration extends StatefulWidget {
  const AnimatedPlantIllustration({super.key, this.size = 220});

  final double size;

  @override
  State<AnimatedPlantIllustration> createState() => _AnimatedPlantIllustrationState();
}

class _AnimatedPlantIllustrationState extends State<AnimatedPlantIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _growth;
  late final Animation<double> _wobble;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
    _growth = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _wobble = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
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
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _PlantPainter(growth: _growth.value, wobble: 1 - _wobble.value),
          );
        },
      ),
    );
  }
}

class _PlantPainter extends CustomPainter {
  _PlantPainter({required this.growth, required this.wobble});

  final double growth;
  final double wobble;

  static const _stemColor = Color(0xFF1B5E20);
  static const _leafColors = [Color(0xFF7BC67E), Color(0xFF1B5E20)];
  static const _soilColor = Color(0xFF4E342E);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.82);
    final sway = wobble * 0.18;

    _drawSoil(canvas, size, center);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(sway);

    _drawStem(canvas, size);
    _drawLeaves(canvas, size);

    canvas.restore();
  }

  void _drawSoil(Canvas canvas, Size size, Offset center) {
    final paint = Paint()..color = _soilColor;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: size.width * 0.6, height: size.height * 0.08),
      paint,
    );
  }

  void _drawStem(Canvas canvas, Size size) {
    final stemHeight = size.height * 0.55 * growth;
    final paint = Paint()
      ..color = _stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.03
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(0, 0)
      ..cubicTo(
        -size.width * 0.05,
        -stemHeight * 0.5,
        size.width * 0.05,
        -stemHeight * 0.6,
        0,
        -stemHeight,
      );
    canvas.drawPath(path, paint);
  }

  void _drawLeaves(Canvas canvas, Size size) {
    final top = Offset(0, -size.height * 0.55 * growth);
    final leafLength = size.width * 0.38 * growth;
    final gradient = Paint()
      ..shader = const LinearGradient(colors: _leafColors).createShader(
        Rect.fromCircle(center: top, radius: leafLength),
      );

    for (final angle in [-0.9, -0.3, 0.3, 0.9]) {
      final path = Path()..moveTo(top.dx, top.dy);
      final tip = Offset(top.dx + leafLength * math.cos(angle), top.dy + leafLength * math.sin(angle) - leafLength * 0.3);
      final ctrl1 = Offset(top.dx + leafLength * 0.3, top.dy - leafLength * 0.5);
      final ctrl2 = Offset(tip.dx - leafLength * 0.1, tip.dy + leafLength * 0.1);
      path.cubicTo(ctrl1.dx, ctrl1.dy, ctrl2.dx, ctrl2.dy, tip.dx, tip.dy);
      path.cubicTo(top.dx, top.dy - leafLength * 0.15, top.dx, top.dy - leafLength * 0.05, top.dx, top.dy);
      canvas.drawPath(path, gradient);
    }
  }

  @override
  bool shouldRepaint(covariant _PlantPainter oldDelegate) =>
      oldDelegate.growth != growth || oldDelegate.wobble != wobble;
}
