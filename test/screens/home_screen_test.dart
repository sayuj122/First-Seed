import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/home_screen.dart';
import 'package:first_seed/widgets/category_badge.dart';
import '../fixtures/sample_plants.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late FavoritesRepository favRepo;
  late ProgressRepository progressRepo;

  setUp(() async {
    env = await HiveTestEnv.create();
    final box = await Hive.openBox<bool>('favorites');
    favRepo = FavoritesRepository(box: box);
    final progressBox = await Hive.openBox<bool>('progress');
    progressRepo = ProgressRepository(box: progressBox);
  });

  tearDown(() => env.dispose());

  testWidgets('shows a header banner with the app name', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('First Seed'), findsOneWidget);
  });

  testWidgets('shows all 3 category options with a badge each', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    // 3 categories + the Favorites tile, which also uses a CategoryBadge.
    expect(find.byType(CategoryBadge), findsNWidgets(4));
  });

  testWidgets("tapping Vegetables navigates to that category's plant list", (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('tapping a category tile navigates even mid entrance-animation', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('header banner background is dark enough for white text to read at 4.5:1',
      (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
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

  testWidgets('shows a Favorites tile alongside the 3 categories', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Favorites'), findsOneWidget);
  });

  testWidgets('tapping the dark-mode toggle calls onDarkModeChanged with the opposite value', (tester) async {
    bool? calledWith;
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(
        repository: repo,
        favoritesRepository: favRepo,
        progressRepository: progressRepo,
        isDarkMode: false,
        onDarkModeChanged: (v) => calledWith = v,
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.dark_mode));
    expect(calledWith, isTrue);
  });

  testWidgets('tapping the search icon opens the search screen', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: HomeScreen(repository: repo, favoritesRepository: favRepo, progressRepository: progressRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search));
    await tester.pumpAndSettle();
    expect(find.text('Type to search'), findsOneWidget);
  });
}
