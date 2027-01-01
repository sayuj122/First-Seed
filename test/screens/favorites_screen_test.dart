import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/favorites_screen.dart';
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

  PlantRepository plantRepo() => PlantRepository(jsonLoader: () async => samplePlantsJson);

  testWidgets('shows only the favorited plants', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('shows an empty message when nothing is favorited', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('skips a favorited id that no longer matches any plant', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('does_not_exist', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('un-favoriting from this screen removes the plant immediately', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);

    await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite)));
    await tester.pump();
    expect(find.text('Tomato'), findsNothing);
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('tapping a favorited plant navigates to its detail screen', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
  });

  testWidgets('un-favoriting from the detail screen updates this list after popping back',
      (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();

    await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite)));
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsNothing);
    expect(find.text('No favorites yet.'), findsOneWidget);
  });
}
