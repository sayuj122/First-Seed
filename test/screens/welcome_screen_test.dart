import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/screens/welcome_screen.dart';
import 'package:first_seed/widgets/growing_plant_icon.dart';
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

  // The welcome screen's growing-plant icon loops its animation forever, so
  // these tests use bounded pump() calls instead of pumpAndSettle(), which
  // would never find a moment with no frames scheduled.

  testWidgets('shows the First Seed title', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    expect(find.text('First Seed'), findsOneWidget);
  });

  testWidgets('shows the growing plant icon animation', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    expect(find.byType(GrowingPlantIcon), findsOneWidget);
  });

  testWidgets('shows a Start planting button', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    expect(find.text('Start planting'), findsOneWidget);
  });

  testWidgets('tapping the login icon shows a coming-soon message, not a real login', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    await tester.tap(find.byIcon(Icons.login));
    await tester.pump();
    expect(find.text('Login coming soon!'), findsOneWidget);
  });

  testWidgets('tapping Start planting navigates to the existing Home screen', (tester) async {
    await tester.pumpWidget(buildScreen());
    await tester.pump();
    await tester.tap(find.text('Start planting'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
  });
}
