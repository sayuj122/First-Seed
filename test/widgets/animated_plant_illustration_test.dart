import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/animated_plant_illustration.dart';

void main() {
  testWidgets('renders at the default size', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: AnimatedPlantIllustration()),
    ));
    final box = tester.getSize(find.byType(AnimatedPlantIllustration));
    expect(box, const Size(220, 220));
    await tester.pumpAndSettle();
  });

  testWidgets('renders at a custom size', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: AnimatedPlantIllustration(size: 120)),
    ));
    final box = tester.getSize(find.byType(AnimatedPlantIllustration));
    expect(box, const Size(120, 120));
    await tester.pumpAndSettle();
  });

  testWidgets('its entrance animation settles to a steady state', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: AnimatedPlantIllustration()),
    ));
    // The entrance animation is a one-shot grow-and-settle, so pumpAndSettle
    // must terminate rather than spin forever on a repeating animation.
    await tester.pumpAndSettle();
    expect(find.byType(CustomPaint), findsWidgets);
  });
}
