import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/home_screen.dart';
import 'package:first_seed/widgets/category_badge.dart';
import '../fixtures/sample_plants.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late FavoritesRepository favRepo;

  setUp(() async {
    env = await HiveTestEnv.create();
    final box = await Hive.openBox<bool>('favorites');
    favRepo = FavoritesRepository(box: box);
  });

  tearDown(() => env.dispose());

  testWidgets('shows a header banner with the app name', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('First Seed'), findsOneWidget);
  });

  testWidgets('shows all 3 category options with a badge each', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.byType(CategoryBadge), findsNWidgets(3));
  });

  testWidgets("tapping Vegetables navigates to that category's plant list", (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('tapping a category tile navigates even mid entrance-animation', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo),
    ));
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('header banner background is dark enough for white text to read at 4.5:1',
      (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();

    final containers = tester.widgetList<Container>(find.byType(Container));
    final banner = containers.firstWhere(
      (c) => c.decoration is BoxDecoration && (c.decoration as BoxDecoration).shape != BoxShape.circle,
    );
    final gradient = (banner.decoration as BoxDecoration).gradient as LinearGradient;
    // luminance <= 0.1833 keeps white-text contrast at or above the WCAG AA
    // minimum of 4.5:1 for normal text, at every stop of the gradient.
    for (final color in gradient.colors) {
      expect(color.computeLuminance(), lessThanOrEqualTo(0.1833));
    }
  });
}
