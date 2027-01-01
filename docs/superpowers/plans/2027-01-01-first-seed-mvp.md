# First Seed MVP Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a Flutter Android app where a user picks a category (Vegetables/Trees/Fruits), picks a specific plant, and sees a step-by-step planting guide for it, using 7 bundled starter plants.

**Architecture:** A single Flutter project. Plant content lives in a bundled JSON asset, loaded and parsed by a small `PlantRepository` that every screen receives as an explicit constructor parameter (no state-management package). Three screens form a forward navigation stack via Flutter's built-in `Navigator`: Home → Plant list (by category) → Plant detail.

**Tech Stack:** Flutter/Dart, Material 3 widgets, `flutter_test` for unit and widget tests. No database, no backend, no third-party packages beyond the Flutter SDK defaults.

**Spec:** `docs/superpowers/specs/2027-01-01-first-seed-mvp-design.md`

## Global Constraints

- Platform: Flutter (Dart); this phase targets Android only (iOS build deferred — needs a Mac).
- No backend, no database (Hive/sqflite), no state-management package (Provider/Riverpod/Bloc), no routing package (go_router).
- Plant content lives in `assets/data/plants.json`, not hardcoded Dart objects, not a database.
- Exactly 3 fixed categories: `vegetable` → "Vegetables", `fruit` → "Fruits", `tree` → "Trees".
- Exactly 7 starter plants: Tomato, Chili, Spinach (vegetable); Mango, Guava (fruit); Neem, Coconut (tree).
- Icons are Flutter's built-in Material Icons only — no photographic images, no downloaded assets.
- The app makes no network calls; everything needed is bundled.
- Placeholder app id: `com.firstseed.app`.

## Review Focus

1. The JSON asset fails to load or parse (missing file, malformed JSON, or a `pubspec.yaml` assets misconfiguration) — the repository and screens must surface this as an error state, not spin forever.
2. A category has zero matching plants (possible today for any category if content changes) — the list screen must show a friendly empty message, not a blank screen or a crash.
3. A plant id that doesn't exist in the loaded data (stale or mistyped id) — the detail screen must show a not-found message, not crash.
4. A plant JSON entry is missing a required field (`id`/`name`/`category`/`icon`/`description`/`steps`) — `Plant.fromJson` must fail loudly with a message naming the missing field, not silently produce nulls.
5. An unknown category string reaches `getPlantsByCategory` (defensive, in case data grows before the UI catches up) — it must return an empty list, not throw.

---

## File Structure

```
first_seed/                              (Flutter project root = repo root)
├── pubspec.yaml                         (modify: declare assets/data/plants.json)
├── assets/data/plants.json              (new: 7 starter plants)
├── lib/
│   ├── main.dart                        (modify: FirstSeedApp + main())
│   ├── models/plant.dart                (new)
│   ├── data/plant_repository.dart       (new)
│   ├── constants/plant_ui.dart          (new: category + icon lookups)
│   └── screens/
│       ├── home_screen.dart             (new)
│       ├── plant_list_screen.dart       (new)
│       └── plant_detail_screen.dart     (new)
└── test/
    ├── fixtures/sample_plants.dart      (new: shared JSON fixture for tests)
    ├── models/plant_test.dart           (new)
    ├── data/plant_repository_test.dart  (new)
    ├── constants/plant_ui_test.dart     (new)
    ├── screens/
    │   ├── plant_detail_screen_test.dart (new)
    │   ├── plant_list_screen_test.dart   (new)
    │   └── home_screen_test.dart         (new)
    └── app_test.dart                    (new: end-to-end navigation test)
```

---

### Task 1: Project scaffold + git

**Files:**
- Create: entire default Flutter scaffold (via `flutter create`) at repo root.
- Create: `.git/` (via `git init`).

**Interfaces:**
- Consumes: nothing.
- Produces: a runnable Flutter project at `C:\Users\LENOVO\Desktop\First Seed`, a git repository with the design doc and this plan committed.

- [ ] **Step 1: Create the Flutter project in place**

Run: `flutter create --org com.firstseed --project-name first_seed .`
(run from `C:\Users\LENOVO\Desktop\First Seed`)

- [ ] **Step 2: Verify dependencies resolve**

Run: `flutter pub get`
Expected: completes with no errors.

- [ ] **Step 3: Verify static analysis is clean**

Run: `flutter analyze`
Expected: "No issues found!"

- [ ] **Step 4: Verify the default scaffold test passes**

Run: `flutter test`
Expected: 1 test passed (the default counter-app widget test that `flutter create` generates).

- [ ] **Step 5: Initialize git and commit the scaffold**

```bash
git init
git add .
git commit -m "Scaffold First Seed Flutter project"
```

---

### Task 2: Plant model

**Files:**
- Create: `lib/models/plant.dart`
- Test: `test/models/plant_test.dart`

**Interfaces:**
- Consumes: nothing.
- Produces: `class Plant { id, name, category, icon, description, steps }` and `factory Plant.fromJson(Map<String, dynamic> json)`, used by every later task.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/models/plant.dart';

void main() {
  test('Plant.fromJson parses a complete plant entry', () {
    final json = {
      'id': 'tomato',
      'name': 'Tomato',
      'category': 'vegetable',
      'icon': 'eco',
      'description': 'A common garden vegetable.',
      'steps': ['Sow seeds 1cm deep', 'Water daily', 'Harvest in 60-80 days'],
    };
    final plant = Plant.fromJson(json);
    expect(plant.id, 'tomato');
    expect(plant.name, 'Tomato');
    expect(plant.category, 'vegetable');
    expect(plant.icon, 'eco');
    expect(plant.description, 'A common garden vegetable.');
    expect(plant.steps, ['Sow seeds 1cm deep', 'Water daily', 'Harvest in 60-80 days']);
  });

  test('Plant.fromJson throws FormatException naming the first missing required field', () {
    final json = {'id': 'tomato', 'name': 'Tomato'};
    expect(
      () => Plant.fromJson(json),
      throwsA(isA<FormatException>().having((e) => e.message, 'message', contains('category'))),
    );
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/models/plant_test.dart`
Expected: FAIL — `Plant` is undefined.

- [ ] **Step 3: Implement `Plant` and `Plant.fromJson` in `lib/models/plant.dart`**

Required fields, checked for presence in this order — `id`, `name`, `category`, `icon`, `description`, `steps` — throwing `FormatException('Plant json missing required field: <field>')` on the first one absent. `steps` must be cast to `List<String>`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/models/plant_test.dart`
Expected: 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/models/plant.dart test/models/plant_test.dart
git commit -m "Add Plant model with JSON parsing"
```

---

### Task 3: Starter content + PlantRepository

**Files:**
- Create: `assets/data/plants.json`
- Create: `test/fixtures/sample_plants.dart`
- Create: `lib/data/plant_repository.dart`
- Test: `test/data/plant_repository_test.dart`
- Modify: `pubspec.yaml` (declare the asset)

**Interfaces:**
- Consumes: `Plant`, `Plant.fromJson` (Task 2).
- Produces: `class PlantRepository({Future<String> Function()? jsonLoader})` with `Future<List<Plant>> loadAll()`, `Future<List<String>> getCategories()`, `Future<List<Plant>> getPlantsByCategory(String category)`, `Future<Plant?> getPlantById(String id)`. Also `test/fixtures/sample_plants.dart` exporting `const String samplePlantsJson`, reused by Tasks 3, 5, 6, 7, 8.

- [ ] **Step 1: Write `assets/data/plants.json` with the 7 starter plants**

```json
{
  "plants": [
    {
      "id": "tomato",
      "name": "Tomato",
      "category": "vegetable",
      "icon": "eco",
      "description": "A fast-growing vegetable that fruits best with warm weather and steady watering.",
      "steps": [
        "Fill a pot or bed with loose, well-draining soil mixed with compost.",
        "Sow seeds about 1 cm deep, or transplant a young seedling, spacing plants 40-50 cm apart.",
        "Place in a spot that gets at least 6 hours of sunlight a day.",
        "Water at the base every 1-2 days, keeping soil moist but not waterlogged.",
        "Stake or cage the plant as it grows, and harvest fruits once they turn fully red, usually 60-80 days after planting."
      ]
    },
    {
      "id": "chili",
      "name": "Chili",
      "category": "vegetable",
      "icon": "local_fire_department",
      "description": "A heat-loving vegetable that rewards patience with a long harvesting season.",
      "steps": [
        "Start seeds indoors or in a seed tray filled with light, well-draining soil, sown 0.5 cm deep.",
        "Keep the soil consistently moist and warm until seedlings reach 10-15 cm tall.",
        "Transplant seedlings outdoors or into a larger pot, spacing them 30-40 cm apart, in full sun.",
        "Water every 2-3 days, letting the topsoil dry slightly between waterings.",
        "Pick pods once they reach full color (green, red, or yellow depending on variety), usually 75-100 days after sowing."
      ]
    },
    {
      "id": "spinach",
      "name": "Spinach",
      "category": "vegetable",
      "icon": "grass",
      "description": "A quick, cool-season leafy green that's easy to grow in containers or beds.",
      "steps": [
        "Loosen the soil and mix in some compost; spinach prefers cool weather and partial shade in hot climates.",
        "Scatter seeds thinly, about 1-2 cm deep, in rows 20-30 cm apart.",
        "Keep the soil consistently moist until seedlings emerge, usually within 5-10 days.",
        "Thin seedlings to about 8-10 cm apart once they have their first true leaves.",
        "Harvest outer leaves as needed starting around 30-40 days, letting the inner leaves keep growing."
      ]
    },
    {
      "id": "mango",
      "name": "Mango",
      "category": "fruit",
      "icon": "local_florist",
      "description": "A long-lived tropical fruit tree best started from a healthy grafted sapling.",
      "steps": [
        "Choose a sunny spot with deep, well-draining soil, away from strong winds.",
        "Dig a hole about twice the width of the sapling's root ball and just as deep.",
        "Place the sapling in the hole, backfill with soil mixed with compost, and water thoroughly.",
        "Water young trees every 2-3 days for the first few months, then taper off once established.",
        "Protect the young tree from strong sun and animals with a stake or guard, and expect first fruit in 3-5 years."
      ]
    },
    {
      "id": "guava",
      "name": "Guava",
      "category": "fruit",
      "icon": "spa",
      "description": "A hardy, fast-fruiting tree that tolerates a wide range of soils.",
      "steps": [
        "Pick a sunny location with well-draining soil; guava tolerates poor soil but grows best with some compost mixed in.",
        "Dig a hole slightly larger than the sapling's root ball and place the sapling at the same depth it was in its container.",
        "Backfill with soil, firm gently, and water well immediately after planting.",
        "Water every 2-3 days for the first month, then reduce to weekly once the tree is established.",
        "Prune lightly to shape the tree in its first year; guava trees often begin fruiting within 2-4 years."
      ]
    },
    {
      "id": "neem",
      "name": "Neem",
      "category": "tree",
      "icon": "forest",
      "description": "A hardy, drought-tolerant shade tree valued for its medicinal leaves.",
      "steps": [
        "Choose an open, sunny spot with enough room for a large canopy; neem tolerates poor and dry soil well.",
        "Dig a hole about 45 cm wide and deep, and mix the removed soil with a little compost.",
        "Place the sapling in the hole at the same depth as its nursery pot, backfill, and water thoroughly.",
        "Water every 2-3 days for the first 2-3 months until the roots establish.",
        "Once established, neem needs little care; water only during long dry spells."
      ]
    },
    {
      "id": "coconut",
      "name": "Coconut",
      "category": "tree",
      "icon": "park",
      "description": "A tropical palm that needs plenty of warmth, sun, and space to grow.",
      "steps": [
        "Choose a sunny, open spot with sandy, well-draining soil, ideally near the coast or in a warm climate.",
        "Dig a hole about 1m wide and deep, and part-fill it with a mix of soil, sand, and compost.",
        "Place the sprouted seed nut or sapling so the top is level with the ground, then backfill and water well.",
        "Water generously every 2-3 days for the first year while the root system develops.",
        "Keep the area around the base weed-free; coconut palms typically begin bearing fruit after 6-10 years."
      ]
    }
  ]
}
```

- [ ] **Step 2: Declare the asset in `pubspec.yaml`**

Add under `flutter:` → `assets:` → `- assets/data/plants.json`.

- [ ] **Step 3: Write the shared test fixture `test/fixtures/sample_plants.dart`**

```dart
const String samplePlantsJson = '''
{
  "plants": [
    {
      "id": "tomato",
      "name": "Tomato",
      "category": "vegetable",
      "icon": "eco",
      "description": "A common garden vegetable.",
      "steps": ["Sow seeds 1cm deep", "Water daily", "Harvest in 60-80 days"]
    },
    {
      "id": "mango",
      "name": "Mango",
      "category": "fruit",
      "icon": "local_florist",
      "description": "A tropical fruit tree.",
      "steps": ["Plant sapling in a sunny spot", "Water every 2-3 days", "Harvest after 3-5 years"]
    }
  ]
}
''';
```

Note: this fixture deliberately has no `tree` entries, so it doubles as the empty-category fixture for later tasks.

- [ ] **Step 4: Write the failing repository tests**

```dart
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import '../fixtures/sample_plants.dart';

void main() {
  test('loadAll parses all plants from the loader', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plants = await repo.loadAll();
    expect(plants.length, 2);
    expect(plants.map((p) => p.id), containsAll(['tomato', 'mango']));
  });

  test('loadAll caches: the loader is only called once across multiple calls', () async {
    var calls = 0;
    final repo = PlantRepository(jsonLoader: () async {
      calls++;
      return samplePlantsJson;
    });
    await repo.loadAll();
    await repo.loadAll();
    expect(calls, 1);
  });

  test('getPlantsByCategory returns only matching plants', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final vegetables = await repo.getPlantsByCategory('vegetable');
    expect(vegetables.map((p) => p.id), ['tomato']);
  });

  test('getPlantsByCategory returns an empty list for a category with no plants', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final trees = await repo.getPlantsByCategory('tree');
    expect(trees, isEmpty);
  });

  test('getPlantsByCategory returns an empty list for an unknown category', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final result = await repo.getPlantsByCategory('not_a_real_category');
    expect(result, isEmpty);
  });

  test('getPlantById finds the matching plant', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plant = await repo.getPlantById('mango');
    expect(plant?.name, 'Mango');
  });

  test('getPlantById returns null for an unknown id', () async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    final plant = await repo.getPlantById('does_not_exist');
    expect(plant, isNull);
  });

  test('loadAll propagates a FormatException for malformed JSON', () async {
    final repo = PlantRepository(jsonLoader: () async => 'not valid json');
    expect(repo.loadAll(), throwsFormatException);
  });
}
```

- [ ] **Step 5: Run tests to verify they fail**

Run: `flutter test test/data/plant_repository_test.dart`
Expected: FAIL — `PlantRepository` is undefined.

- [ ] **Step 6: Implement `PlantRepository` in `lib/data/plant_repository.dart`**

Default `jsonLoader` uses `rootBundle.loadString('assets/data/plants.json')` (`import 'package:flutter/services.dart'`). `loadAll()` caches its parsed result in an instance field so the loader runs at most once. Decode with `jsonDecode`, read the `plants` array, map each entry through `Plant.fromJson`.

- [ ] **Step 7: Run tests to verify they pass**

Run: `flutter test test/data/plant_repository_test.dart`
Expected: 7 tests passed.

- [ ] **Step 8: Commit**

```bash
git add assets/data/plants.json pubspec.yaml lib/data/plant_repository.dart test/fixtures/sample_plants.dart test/data/plant_repository_test.dart
git commit -m "Add starter plant content and PlantRepository"
```

---

### Task 4: Category and icon lookups

**Files:**
- Create: `lib/constants/plant_ui.dart`
- Test: `test/constants/plant_ui_test.dart`

**Interfaces:**
- Consumes: nothing.
- Produces: `const List<String> allCategories` (`['vegetable', 'fruit', 'tree']`), `const Map<String, String> categoryDisplayNames`, `const Map<String, IconData> categoryIcons`, and `IconData plantIconFor(String key)` — all used by the screens in Tasks 5-7.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/constants/plant_ui.dart';

void main() {
  test('allCategories lists exactly the 3 fixed categories in order', () {
    expect(allCategories, ['vegetable', 'fruit', 'tree']);
  });

  test('every category has a display name and an icon', () {
    for (final category in allCategories) {
      expect(categoryDisplayNames[category], isNotNull);
      expect(categoryIcons[category], isNotNull);
    }
  });

  test('categoryDisplayNames maps to the expected labels', () {
    expect(categoryDisplayNames['vegetable'], 'Vegetables');
    expect(categoryDisplayNames['fruit'], 'Fruits');
    expect(categoryDisplayNames['tree'], 'Trees');
  });

  test('plantIconFor falls back to a default icon for an unknown key', () {
    expect(plantIconFor('not_a_real_icon_key'), isA<IconData>());
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/constants/plant_ui_test.dart`
Expected: FAIL — symbols undefined.

- [ ] **Step 3: Implement `lib/constants/plant_ui.dart`**

`categoryIcons`: `{'vegetable': Icons.eco, 'fruit': Icons.local_florist, 'tree': Icons.park}`. `plantIconFor` looks up a small map keyed by the same icon-key strings used in `plants.json` (`eco`, `local_fire_department`, `grass`, `local_florist`, `spa`, `forest`, `park`), defaulting to `Icons.eco` for any unrecognized key.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/constants/plant_ui_test.dart`
Expected: 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/constants/plant_ui.dart test/constants/plant_ui_test.dart
git commit -m "Add category and plant icon lookups"
```

---

### Task 5: PlantDetailScreen

**Files:**
- Create: `lib/screens/plant_detail_screen.dart`
- Test: `test/screens/plant_detail_screen_test.dart`

**Interfaces:**
- Consumes: `PlantRepository.getPlantById` (Task 3), `samplePlantsJson` (Task 3), `plantIconFor` (Task 4).
- Produces: `class PlantDetailScreen({required PlantRepository repository, required String plantId})`, used by Task 6.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/plant_detail_screen.dart';
import '../fixtures/sample_plants.dart';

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

  testWidgets('shows a not-found message for an unknown plant id', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(
      home: PlantDetailScreen(repository: repo, plantId: 'does_not_exist'),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Plant not found.'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/plant_detail_screen_test.dart`
Expected: FAIL — `PlantDetailScreen` is undefined.

- [ ] **Step 3: Implement `PlantDetailScreen` in `lib/screens/plant_detail_screen.dart`**

`StatefulWidget`; `initState` calls `widget.repository.getPlantById(widget.plantId)` and stores the result (or caught error) in state. Three body states: loading → `CircularProgressIndicator`; not found (`null` result) → `Text('Plant not found.')`; loaded → `AppBar` titled with the plant's name, body with the description and a `ListView` of steps, each as a `ListTile(leading: CircleAvatar(child: Text('${index + 1}')), title: Text(step))`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/plant_detail_screen_test.dart`
Expected: 3 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/plant_detail_screen.dart test/screens/plant_detail_screen_test.dart
git commit -m "Add PlantDetailScreen"
```

---

### Task 6: PlantListScreen

**Files:**
- Create: `lib/screens/plant_list_screen.dart`
- Test: `test/screens/plant_list_screen_test.dart`

**Interfaces:**
- Consumes: `PlantRepository.getPlantsByCategory` (Task 3), `plantIconFor` (Task 4), `PlantDetailScreen` (Task 5), `samplePlantsJson` (Task 3).
- Produces: `class PlantListScreen({required PlantRepository repository, required String category})`, used by Task 7.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/plant_list_screen.dart';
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
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/plant_list_screen_test.dart`
Expected: FAIL — `PlantListScreen` is undefined.

- [ ] **Step 3: Implement `PlantListScreen` in `lib/screens/plant_list_screen.dart`**

`StatefulWidget`; `initState` calls `widget.repository.getPlantsByCategory(widget.category)`. Three body states: loading → `CircularProgressIndicator`; empty list → `Text('No plants yet in this category.')`; non-empty → `ListView` of `ListTile(leading: Icon(plantIconFor(plant.icon)), title: Text(plant.name), subtitle: Text(plant.description), onTap: () => Navigator.push(..., MaterialPageRoute(builder: (_) => PlantDetailScreen(repository: widget.repository, plantId: plant.id))))`. `AppBar` title from `categoryDisplayNames[widget.category] ?? widget.category`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/plant_list_screen_test.dart`
Expected: 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/plant_list_screen.dart test/screens/plant_list_screen_test.dart
git commit -m "Add PlantListScreen"
```

---

### Task 7: HomeScreen

**Files:**
- Create: `lib/screens/home_screen.dart`
- Test: `test/screens/home_screen_test.dart`

**Interfaces:**
- Consumes: `allCategories`, `categoryDisplayNames`, `categoryIcons` (Task 4), `PlantListScreen` (Task 6).
- Produces: `class HomeScreen({required PlantRepository repository})`, used by Task 8.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/home_screen.dart';
import '../fixtures/sample_plants.dart';

void main() {
  testWidgets('shows all 3 category options', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(repository: repo)));
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
  });

  testWidgets('tapping Vegetables navigates to that category\'s plant list', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(repository: repo)));
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/home_screen_test.dart`
Expected: FAIL — `HomeScreen` is undefined.

- [ ] **Step 3: Implement `HomeScreen` in `lib/screens/home_screen.dart`**

`StatelessWidget`. `AppBar` titled `'First Seed'`. Body is a `ListView` (or `Column`) built from `allCategories`, one `Card`/`ListTile` per category showing `Icon(categoryIcons[category])` and `Text(categoryDisplayNames[category]!)`, `onTap: () => Navigator.push(..., MaterialPageRoute(builder: (_) => PlantListScreen(repository: widget.repository, category: category)))`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/home_screen_test.dart`
Expected: 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/home_screen.dart test/screens/home_screen_test.dart
git commit -m "Add HomeScreen"
```

---

### Task 8: App wiring + end-to-end test

**Files:**
- Modify: `lib/main.dart`
- Create: `test/app_test.dart`

**Interfaces:**
- Consumes: `PlantRepository` (Task 3), `HomeScreen` (Task 7), `samplePlantsJson` (Task 3).
- Produces: `class FirstSeedApp({required PlantRepository repository})`, `void main()`.

- [ ] **Step 1: Write the failing end-to-end test**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/main.dart';
import 'fixtures/sample_plants.dart';

void main() {
  testWidgets('full flow: home -> category -> plant -> planting steps', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(FirstSeedApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);

    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);

    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
    expect(find.text('Harvest in 60-80 days'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/app_test.dart`
Expected: FAIL — `FirstSeedApp` is undefined.

- [ ] **Step 3: Implement `FirstSeedApp` and `main()` in `lib/main.dart`**

`FirstSeedApp` is a `StatelessWidget` wrapping `MaterialApp(title: 'First Seed', theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green), home: HomeScreen(repository: repository))`. `main()` calls `runApp(FirstSeedApp(repository: PlantRepository()))`. Remove the default counter-app code `flutter create` generated.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/app_test.dart`
Expected: 1 test passed.

- [ ] **Step 5: Run the full test suite**

Run: `flutter test`
Expected: all tests across every task pass (the default scaffold test from Task 1 will have been replaced by this point — confirm no leftover default test remains).

- [ ] **Step 6: Run analysis one more time**

Run: `flutter analyze`
Expected: "No issues found!"

- [ ] **Step 7: Commit**

```bash
git add lib/main.dart test/app_test.dart
git commit -m "Wire up FirstSeedApp and verify end-to-end navigation"
```

---

## Self-Review Notes

- **Spec coverage:** Home→category→plant→steps flow (Tasks 5-8), 3 fixed categories (Task 4), 7 starter plants with drafted instructions (Task 3), JSON-asset content behind a repository seam (Task 3), Material icons only (Task 4), no backend/db/state-management/routing packages (honored throughout, never introduced), offline-only (no network code anywhere), Android-first via plain `flutter create` (Task 1). All design-doc goals are covered.
- **Review Focus coverage:** item 1 (load/parse failure) → Task 3 Step 4 last test; items 2, 3, 5 (empty category, unknown id, unknown category) → Task 3 Step 4 tests + Task 5/6 not-found and empty-state tests; item 4 (missing required field) → Task 2 Step 1 second test.
- **Type consistency:** `PlantRepository` methods (`loadAll`, `getCategories`, `getPlantsByCategory`, `getPlantById`) and `Plant` fields are named identically everywhere they're consumed, across Tasks 3 and 5-8.
