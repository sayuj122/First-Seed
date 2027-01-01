import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/staggered_fade_in.dart';

void main() {
  testWidgets('renders its child immediately', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 0, child: Text('Hello'))),
    ));
    expect(find.text('Hello'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('settles to fully visible once its animation completes', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 0, child: Text('Hello'))),
    ));
    await tester.pumpAndSettle();
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('caps the stagger delay so a far-down index still settles quickly', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 20, child: Text('Hello'))),
    ));
    // Capped delay is 6 * 60ms = 360ms; pump past the delay, then past the
    // 300ms animation, well short of the uncapped 20 * 60ms = 1200ms delay.
    await tester.pump(const Duration(milliseconds: 360));
    await tester.pump(const Duration(milliseconds: 300));
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1.0);
    await tester.pumpAndSettle();
  });

  testWidgets('does not block taps on its child even mid-animation', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StaggeredFadeIn(
          index: 0,
          child: GestureDetector(onTap: () => tapped = true, child: const Text('Hello')),
        ),
      ),
    ));
    await tester.tap(find.text('Hello'));
    expect(tapped, isTrue);
    await tester.pumpAndSettle();
  });
}
