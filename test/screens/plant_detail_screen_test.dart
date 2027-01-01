import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/models/plant.dart';
import 'package:first_seed/screens/plant_detail_screen.dart';
import 'package:first_seed/widgets/category_badge.dart';
import '../fixtures/sample_plants.dart';

const _tomato = Plant(
  id: 'tomato',
  name: 'Tomato',
  category: 'vegetable',
  icon: 'eco',
  description: 'A common garden vegetable.',
  steps: ['Sow seeds 1cm deep', 'Water daily', 'Harvest in 60-80 days'],
);

void main() {
  testWidgets('shows a loading indicator before the plant loads', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('shows the plant name, description, and all steps once loaded', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsWidgets);
    expect(find.text('A common garden vegetable.'), findsOneWidget);
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
    expect(find.text('Water daily'), findsOneWidget);
    expect(find.text('Harvest in 60-80 days'), findsOneWidget);
  });

  testWidgets('wraps the loaded guide in a SafeArea so the last step clears system bars', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
    ));
    await tester.pumpAndSettle();
    expect(
      find.ancestor(of: find.byType(ListView), matching: find.byType(SafeArea)),
      findsWidgets,
    );
  });

  testWidgets('shows an error message when loading the plant fails', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => 'not valid json');
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
    ));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load plant."), findsOneWidget);
  });

  testWidgets('shows a not-found message for an unknown plant id', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'does_not_exist'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Plant not found.'), findsOneWidget);
  });

  testWidgets('shows a large badge with a Hero tag matching the list screen', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryBadge), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
  });

  testWidgets('renders no badge or Hero in the not-found state', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'does_not_exist'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryBadge), findsNothing);
    expect(find.byType(Hero), findsNothing);
  });

  testWidgets(
      'shows the badge on the very first frame when given an initialPlant, '
      'so the Hero has a partner to animate to on push', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'tomato', initialPlant: _tomato),
    ));
    // Deliberately no pumpAndSettle: this is the very first frame, the one
    // Flutter's Hero flight matches against when the route is pushed.
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(CategoryBadge), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
  });
}
