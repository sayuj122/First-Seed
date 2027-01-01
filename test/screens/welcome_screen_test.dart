import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/welcome_screen.dart';
import 'package:first_seed/widgets/animated_plant_illustration.dart';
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

  Widget buildScreen() {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    return MaterialApp(
      home: WelcomeScreen(
        repository: repo,
        favoritesRepository: favRepo,
        progressRepository: progressRepo,
        isDarkMode: false,
        onDarkModeChanged: (_) {},
      ),
    );
  }

  testWidgets('shows the First Seed title', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();
    expect(find.text('First Seed'), findsOneWidget);
  });

  testWidgets('shows the animated plant illustration', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();
    expect(find.byType(AnimatedPlantIllustration), findsOneWidget);
  });

  testWidgets('shows a Start planting button', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();
    expect(find.text('Start planting'), findsOneWidget);
  });

  testWidgets('tapping the login icon shows a coming-soon message, not a real login', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.login));
    await tester.pump();
    expect(find.text('Login coming soon!'), findsOneWidget);
  });

  testWidgets('tapping Start planting navigates to the existing Home screen', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start planting'));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });
}
