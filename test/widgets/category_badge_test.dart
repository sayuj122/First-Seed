import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/category_badge.dart';

void main() {
  testWidgets('renders the icon inside a circular gradient container', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal])),
    ));
    expect(find.byIcon(Icons.eco), findsOneWidget);
    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
  });

  testWidgets('wraps itself in a Hero with the given tag when heroTag is set', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal], heroTag: 'tag-1'),
      ),
    ));
    expect(find.byType(Hero), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'tag-1');
  });

  testWidgets('does not render a Hero when heroTag is null', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal])),
    ));
    expect(find.byType(Hero), findsNothing);
  });
}
