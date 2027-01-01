import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/plant_list_screen.dart';
import 'package:first_seed/widgets/category_badge.dart';
import '../fixtures/sample_plants.dart';

void main() {
  testWidgets('shows a loading indicator before plants load', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable'),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('lists every plant in the given category', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('shows an empty message for a category with no plants', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'tree'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No plants yet in this category.'), findsOneWidget);
  });

  testWidgets('shows an error message when loading plants fails', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => 'not valid json');
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable'),
    ));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load plants."), findsOneWidget);
  });

  testWidgets('tapping a plant navigates to its detail screen', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable'),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
  });

  testWidgets('shows a gradient badge with a Hero tag matching the plant id', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable'),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryBadge), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
  });
}
