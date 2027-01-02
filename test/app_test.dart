import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/data/progress_repository.dart';
import 'package:first_seed/data/settings_repository.dart';
import 'package:first_seed/main.dart';
import 'fixtures/sample_plants.dart';
import 'helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;

  setUp(() async {
    env = await HiveTestEnv.create();
  });

  tearDown(() => env.dispose());

  Future<FirstSeedApp> buildApp({bool startDarkMode = false}) async {
    final favBox = await Hive.openBox<bool>('favorites');
    final settingsBox = await Hive.openBox('settings');
    final progressBox = await Hive.openBox<bool>('progress');
    final settings = SettingsRepository(box: settingsBox);
    if (startDarkMode) await settings.setDarkMode(true);
    return FirstSeedApp(
      repository: PlantRepository(jsonLoader: () async => samplePlantsJson),
      favoritesRepository: FavoritesRepository(box: favBox),
      settingsRepository: settings,
      progressRepository: ProgressRepository(box: progressBox),
    );
  }

  // The welcome screen's growing-plant icon loops its animation forever, so
  // these tests use bounded pump() calls while it's on screen instead of
  // pumpAndSettle(), which would never find a moment with no frames scheduled.

  testWidgets('shows the welcome screen first, with a Start planting button', (tester) async {
    final app = await tester.runAsync(buildApp);
    await tester.pumpWidget(app!);
    await tester.pump();
    expect(find.text('First Seed'), findsOneWidget);
    expect(find.text('Start planting'), findsOneWidget);
    expect(find.text('Vegetables'), findsNothing);
  });

  testWidgets('full flow: welcome -> home -> category -> plant -> planting steps', (tester) async {
    final app = await tester.runAsync(buildApp);
    await tester.pumpWidget(app!);
    await tester.pump();

    await tester.tap(find.text('Start planting'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Vegetables'), findsOneWidget);

    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);

    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
    expect(find.text('Harvest in 60-80 days'), findsOneWidget);
  });

  testWidgets('starts in dark mode when SettingsRepository already says so', (tester) async {
    final app = await tester.runAsync(() => buildApp(startDarkMode: true));
    await tester.pumpWidget(app!);
    await tester.pump();
    final widget = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(widget.themeMode, ThemeMode.dark);
  });
}
