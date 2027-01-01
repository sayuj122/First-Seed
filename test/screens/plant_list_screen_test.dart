import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/plant_list_screen.dart';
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

  testWidgets('shows a loading indicator before plants load', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('lists every plant in the given category', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('shows an empty message for a category with no plants', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'tree', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No plants yet in this category.'), findsOneWidget);
  });

  testWidgets('shows an error message when loading plants fails', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => 'not valid json');
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load plants."), findsOneWidget);
  });

  testWidgets('tapping a plant navigates to its detail screen', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
  });

  testWidgets('shows a gradient badge with a Hero tag matching the plant id', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryBadge), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
  });

  testWidgets('tapping the favorite icon marks a plant as favorite', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(favRepo.isFavorite('tomato'), isFalse);

    await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite_border)));
    await tester.pump();
    expect(favRepo.isFavorite('tomato'), isTrue);
  });

  testWidgets('shows a filled heart for a plant already favorited in an earlier session', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('a favorite toggled on the detail screen still shows updated after popping back', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();

    await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite_border)));
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
