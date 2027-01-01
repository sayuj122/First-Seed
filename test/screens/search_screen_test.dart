import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/search_screen.dart';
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

  testWidgets('shows a placeholder before anything is typed', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Type to search'), findsOneWidget);
  });

  testWidgets('shows matching plants as the query changes', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mango');
    await tester.pumpAndSettle();

    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Tomato'), findsNothing);
  });

  testWidgets('shows a no-results message when nothing matches', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();

    expect(find.text('No plants found.'), findsOneWidget);
  });

  testWidgets('clearing the query back to empty returns to the placeholder', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'mango');
    await tester.pumpAndSettle();
    expect(find.text('Mango'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pumpAndSettle();
    expect(find.text('Type to search'), findsOneWidget);
  });

  testWidgets('tapping a result navigates to its detail screen', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tomato');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();

    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
  });

  testWidgets('can favorite a plant directly from search results', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: SearchScreen(repository: plantRepo(), favoritesRepository: favRepo, progressRepository: progressRepo),
    ));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'tomato');
    await tester.pumpAndSettle();

    await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite_border)));
    await tester.pump();

    expect(favRepo.isFavorite('tomato'), isTrue);
  });
}
