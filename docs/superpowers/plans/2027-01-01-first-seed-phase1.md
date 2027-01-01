# First Seed Phase 1: Persistence + Favorites + Dark Mode Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the app its first local-storage layer (Hive), then build Favorites (star a plant, see them all in one place) and a Dark mode toggle on top of it — the foundation every later phase (My Garden, reminders, growth progress) will also use.

**Architecture:** Two small repositories (`FavoritesRepository`, `SettingsRepository`) over Hive boxes opened once in `main()`, injected the same explicit way `PlantRepository` already is — no state-management package. `FirstSeedApp` becomes stateful to own the current `ThemeMode`.

**Tech Stack:** Flutter/Dart, `hive` (pure-Dart local DB), `path_provider` (locate the app's writable directory on-device; tests point Hive at a temp directory instead).

**Spec:** `docs/superpowers/specs/2027-01-01-first-seed-phase1-design.md`

## Global Constraints

- No state-management package (Provider/Riverpod/Bloc) — repositories are
  threaded through constructors the same explicit way as `PlantRepository`.
- No real photos, no backend/sync — Hive is purely local.
- Every existing screen's test file that gains a new required constructor
  parameter must have **every** existing `pumpWidget` call in it updated to
  pass the new parameter(s), not just get new tests appended.
- `FavoritesRepository`/`SettingsRepository` take an already-opened `Box`
  (or `Box<bool>`) — they never call `Hive.init`/`Hive.openBox` themselves,
  so tests can inject a box opened in a temp directory.
- `setUp`/`tearDown` run outside `testWidgets`'s fake-async zone, so Hive's
  real disk I/O (`HiveTestEnv.create`, `Hive.openBox`, `env.dispose`) is
  safe there. Any code that triggers real Hive disk I/O **inside** a
  `testWidgets` body — whether awaited directly (e.g.
  `await favRepo.setFavorite(...)` to pre-seed a favorite before
  `pumpWidget`) or fired fire-and-forget by production code in response to
  a `tester.tap(...)` (e.g. an `onPressed` that calls
  `favoritesRepository.setFavorite(...)` without awaiting it) — hangs for
  flutter_test's full default timeout during the test's teardown/settling
  check, confirmed by reproducing it directly. Fix: wrap the triggering
  call in `await tester.runAsync(() => ...)` — `await favRepo.setFavorite(...)`
  becomes `await tester.runAsync(() => favRepo.setFavorite(...))`, and
  `await tester.tap(find.byIcon(...))` becomes
  `await tester.runAsync(() => tester.tap(find.byIcon(...)))`. In real
  (non-test) use this fire-and-forget pattern is fine, since there is no
  fake-async zone to hang in.
- Popping back from a pushed route does **not** itself rebuild the screen
  that pushed it, even though that screen's `isFavorite(...)` check reads
  live repository state at build time — confirmed by reproducing the
  Review Focus item 1 scenario as a real test failure. `PlantListScreen`'s
  `onTap` must `await Navigator.push(...)` and call `setState(() {})`
  (`if (mounted)`) once it returns, so the row's favorite icon refreshes
  after a toggle made on the detail screen.

## Review Focus

1. Toggling a plant's favorite star on the detail screen, then popping back
   to the list screen, must show the updated star immediately — not stale
   until some unrelated rebuild happens.
2. Un-favoriting a plant from the Favorites screen itself must remove it
   from that screen's own list right away, without leaving and returning.
3. The dark-mode choice from a previous `SettingsRepository` state must be
   honored the moment `FirstSeedApp` is constructed fresh (this is what
   "remembered after an app restart" actually reduces to, since the real
   restart itself isn't something a widget test can do).
4. A favorited plant id that no longer matches any plant in the current
   data must be silently skipped by the Favorites screen, not crash it.
5. Opening the list or detail screen for a plant that's *already*
   favorited (favorited in an earlier session, not toggled just now) must
   show the filled heart icon immediately on load.

---

## File Structure

```
first_seed/
├── pubspec.yaml                          (modify: add hive, path_provider)
├── lib/
│   ├── main.dart                         (modify: Hive init, stateful FirstSeedApp)
│   ├── data/
│   │   ├── favorites_repository.dart     (new)
│   │   └── settings_repository.dart      (new)
│   └── screens/
│       ├── favorites_screen.dart         (new)
│       ├── home_screen.dart              (modify: Favorites tile, dark-mode toggle)
│       ├── plant_list_screen.dart        (modify: favorite toggle per row)
│       └── plant_detail_screen.dart      (modify: favorite toggle in app bar)
└── test/
    ├── helpers/
    │   └── hive_test_env.dart            (new)
    ├── data/
    │   ├── favorites_repository_test.dart (new)
    │   └── settings_repository_test.dart  (new)
    ├── screens/
    │   ├── favorites_screen_test.dart     (new)
    │   ├── home_screen_test.dart          (modify)
    │   ├── plant_list_screen_test.dart    (modify)
    │   └── plant_detail_screen_test.dart  (modify)
    └── app_test.dart                      (modify)
```

---

### Task 1: Hive test helper + `FavoritesRepository`

**Files:**
- Create: `test/helpers/hive_test_env.dart`, `lib/data/favorites_repository.dart`
- Test: `test/data/favorites_repository_test.dart`
- Modify: `pubspec.yaml` (add `hive`, `path_provider`)

**Interfaces:**
- Produces: `class HiveTestEnv` with `static Future<HiveTestEnv> create()` and
  `Future<void> dispose()`, used by every later task's Hive-backed tests.
  `class FavoritesRepository({required Box<bool> box})` with
  `bool isFavorite(String plantId)`, `Future<void> setFavorite(String plantId, bool isFavorite)`,
  `List<String> get favoriteIds` — used by Tasks 4, 5, 6.

- [ ] **Step 1: Add the dependencies**

Run: `flutter pub add hive path_provider`
Expected: `pubspec.yaml` gains `hive: ^<latest>` and `path_provider: ^<latest>` under `dependencies`.

- [ ] **Step 2: Write the failing tests**

Create `test/helpers/hive_test_env.dart`:

```dart
import 'dart:io';
import 'package:hive/hive.dart';

/// Points Hive at a fresh temp directory so each test is isolated from
/// every other test and from the real app's data.
class HiveTestEnv {
  HiveTestEnv._(this._dir);
  final Directory _dir;

  static Future<HiveTestEnv> create() async {
    final dir = await Directory.systemTemp.createTemp('first_seed_hive_test_');
    Hive.init(dir.path);
    return HiveTestEnv._(dir);
  }

  Future<void> dispose() async {
    await Hive.close();
    await _dir.delete(recursive: true);
  }
}
```

Create `test/data/favorites_repository_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late Box<bool> box;
  late FavoritesRepository repo;

  setUp(() async {
    env = await HiveTestEnv.create();
    box = await Hive.openBox<bool>('favorites');
    repo = FavoritesRepository(box: box);
  });

  tearDown(() => env.dispose());

  test('a plant is not a favorite until marked', () {
    expect(repo.isFavorite('tomato'), isFalse);
  });

  test('setFavorite(true) marks a plant favorite', () async {
    await repo.setFavorite('tomato', true);
    expect(repo.isFavorite('tomato'), isTrue);
  });

  test('setFavorite(false) un-marks a favorite plant', () async {
    await repo.setFavorite('tomato', true);
    await repo.setFavorite('tomato', false);
    expect(repo.isFavorite('tomato'), isFalse);
  });

  test('favoriteIds lists every marked plant id', () async {
    await repo.setFavorite('tomato', true);
    await repo.setFavorite('mango', true);
    expect(repo.favoriteIds.toSet(), {'tomato', 'mango'});
  });

  test('favorites persist across repository instances sharing the same box', () async {
    await repo.setFavorite('tomato', true);
    final reopened = FavoritesRepository(box: box);
    expect(reopened.isFavorite('tomato'), isTrue);
  });
}
```

- [ ] **Step 3: Run tests to verify they fail**

Run: `flutter test test/data/favorites_repository_test.dart`
Expected: FAIL — `FavoritesRepository` (and the `hive` import) undefined.

- [ ] **Step 4: Implement `FavoritesRepository` in `lib/data/favorites_repository.dart`**

```dart
import 'package:hive/hive.dart';

class FavoritesRepository {
  FavoritesRepository({required Box<bool> box}) : _box = box;
  final Box<bool> _box;

  bool isFavorite(String plantId) => _box.get(plantId, defaultValue: false) ?? false;

  Future<void> setFavorite(String plantId, bool isFavorite) {
    return isFavorite ? _box.put(plantId, true) : _box.delete(plantId);
  }

  List<String> get favoriteIds => _box.keys.cast<String>().toList();
}
```

- [ ] **Step 5: Run tests to verify they pass**

Run: `flutter test test/data/favorites_repository_test.dart`
Expected: 5 tests passed.

- [ ] **Step 6: Commit**

```bash
git add pubspec.yaml pubspec.lock test/helpers/hive_test_env.dart lib/data/favorites_repository.dart test/data/favorites_repository_test.dart
git commit -m "Add Hive, FavoritesRepository, and a Hive test helper"
```

---

### Task 2: `SettingsRepository`

**Files:**
- Create: `lib/data/settings_repository.dart`
- Test: `test/data/settings_repository_test.dart`

**Interfaces:**
- Consumes: `HiveTestEnv` (Task 1).
- Produces: `class SettingsRepository({required Box box})` with
  `bool get isDarkMode`, `Future<void> setDarkMode(bool value)` — used by Task 3.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:first_seed/data/settings_repository.dart';
import '../helpers/hive_test_env.dart';

void main() {
  late HiveTestEnv env;
  late SettingsRepository repo;

  setUp(() async {
    env = await HiveTestEnv.create();
    final box = await Hive.openBox('settings');
    repo = SettingsRepository(box: box);
  });

  tearDown(() => env.dispose());

  test('defaults to light mode', () {
    expect(repo.isDarkMode, isFalse);
  });

  test('setDarkMode(true) switches to dark mode', () async {
    await repo.setDarkMode(true);
    expect(repo.isDarkMode, isTrue);
  });

  test('setDarkMode(false) switches back to light mode', () async {
    await repo.setDarkMode(true);
    await repo.setDarkMode(false);
    expect(repo.isDarkMode, isFalse);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/data/settings_repository_test.dart`
Expected: FAIL — `SettingsRepository` undefined.

- [ ] **Step 3: Implement `SettingsRepository` in `lib/data/settings_repository.dart`**

```dart
import 'package:hive/hive.dart';

class SettingsRepository {
  SettingsRepository({required Box box}) : _box = box;
  final Box _box;

  static const _darkModeKey = 'dark_mode';

  bool get isDarkMode => (_box.get(_darkModeKey, defaultValue: false) as bool?) ?? false;

  Future<void> setDarkMode(bool value) => _box.put(_darkModeKey, value);
}
```

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/data/settings_repository_test.dart`
Expected: 3 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/data/settings_repository.dart test/data/settings_repository_test.dart
git commit -m "Add SettingsRepository"
```

---

### Task 3: Wire Hive + dark mode into `main.dart` / `FirstSeedApp`

**Files:**
- Modify: `lib/main.dart`, `test/app_test.dart`

**Interfaces:**
- Consumes: `FavoritesRepository`, `SettingsRepository` (Tasks 1, 2); `HomeScreen` gains new
  required params in Task 6, so `FirstSeedApp` passes them through once Task 6 lands — for
  this task, update the call site to pass only the params `HomeScreen` already has today
  (`repository:`) plus whatever Task 6 will add; since Task 6 runs later, `FirstSeedApp` must
  still compile against `HomeScreen`'s *current* signature here — do not add the Task 6
  params to `HomeScreen`'s call in this task.
- Produces: `FirstSeedApp({required PlantRepository repository, required FavoritesRepository favoritesRepository, required SettingsRepository settingsRepository})`,
  now a `StatefulWidget`, with a `ThemeMode` it owns — used by Task 6 when `HomeScreen` needs
  the current mode and a change callback.

- [ ] **Step 1: Write the failing test**

Replace `test/app_test.dart`'s imports and add a new test (keep the existing full-flow test,
updating its `FirstSeedApp(...)` call to the new constructor):

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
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
    final settings = SettingsRepository(box: settingsBox);
    if (startDarkMode) await settings.setDarkMode(true);
    return FirstSeedApp(
      repository: PlantRepository(jsonLoader: () async => samplePlantsJson),
      favoritesRepository: FavoritesRepository(box: favBox),
      settingsRepository: settings,
    );
  }

  // buildApp() does real Hive disk I/O, so it must run via tester.runAsync()
  // inside a testWidgets body (see Global Constraints).
  testWidgets('full flow: home -> category -> plant -> planting steps', (tester) async {
    final app = await tester.runAsync(buildApp);
    await tester.pumpWidget(app!);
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

  testWidgets('starts in dark mode when SettingsRepository already says so', (tester) async {
    final app = await tester.runAsync(() => buildApp(startDarkMode: true));
    await tester.pumpWidget(app!);
    await tester.pumpAndSettle();
    final widget = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(widget.themeMode, ThemeMode.dark);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/app_test.dart`
Expected: FAIL — `FirstSeedApp` has no `favoritesRepository`/`settingsRepository` parameters yet.

- [ ] **Step 3: Implement in `lib/main.dart`**

```dart
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import 'data/favorites_repository.dart';
import 'data/plant_repository.dart';
import 'data/settings_repository.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = await getApplicationDocumentsDirectory();
  Hive.init(dir.path);
  final favoritesBox = await Hive.openBox<bool>('favorites');
  final settingsBox = await Hive.openBox('settings');

  runApp(FirstSeedApp(
    repository: PlantRepository(),
    favoritesRepository: FavoritesRepository(box: favoritesBox),
    settingsRepository: SettingsRepository(box: settingsBox),
  ));
}

class FirstSeedApp extends StatefulWidget {
  const FirstSeedApp({
    super.key,
    required this.repository,
    required this.favoritesRepository,
    required this.settingsRepository,
  });

  final PlantRepository repository;
  final FavoritesRepository favoritesRepository;
  final SettingsRepository settingsRepository;

  @override
  State<FirstSeedApp> createState() => _FirstSeedAppState();
}

class _FirstSeedAppState extends State<FirstSeedApp> {
  late ThemeMode _themeMode = widget.settingsRepository.isDarkMode ? ThemeMode.dark : ThemeMode.light;

  void _setDarkMode(bool isDark) {
    widget.settingsRepository.setDarkMode(isDark);
    setState(() => _themeMode = isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'First Seed',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green),
      darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green, brightness: Brightness.dark),
      themeMode: _themeMode,
      home: HomeScreen(repository: widget.repository),
    );
  }
}
```

Leave `HomeScreen(repository: widget.repository)` exactly as `HomeScreen`'s current signature
requires — Task 6 is what adds the other params, and updates this call site then.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/app_test.dart`
Expected: 2 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/main.dart test/app_test.dart
git commit -m "Wire Hive and dark mode into main.dart / FirstSeedApp"
```

---

### Task 4: Favorite toggle on `PlantListScreen` and `PlantDetailScreen`

**Files:**
- Modify: `lib/screens/plant_list_screen.dart`, `lib/screens/plant_detail_screen.dart`,
  `test/screens/plant_list_screen_test.dart`, `test/screens/plant_detail_screen_test.dart`

**Interfaces:**
- Consumes: `FavoritesRepository` (Task 1).
- Produces: `PlantListScreen` and `PlantDetailScreen` both gain a required
  `favoritesRepository: FavoritesRepository` constructor param — used by Task 5 (`FavoritesScreen`'s
  navigation call into `PlantDetailScreen`) and Task 6.

- [ ] **Step 1: Update the existing tests and add new ones**

In both test files: add `import 'package:hive/hive.dart';`, `import 'package:first_seed/data/favorites_repository.dart';`,
`import '../helpers/hive_test_env.dart';`; add a `late HiveTestEnv env; late FavoritesRepository favRepo;` pair with
`setUp`/`tearDown` opening a fresh `Box<bool>` per test, same as Task 1's `favorites_repository_test.dart`; update
**every** existing `PlantListScreen(...)`/`PlantDetailScreen(...)` construction in each file to also pass
`favoritesRepository: favRepo`.

Ruling (made during execution): `PlantListScreen` is also constructed by `HomeScreen`
(`lib/screens/home_screen.dart`), which has no `FavoritesRepository` to forward until Task 6's
UI work lands. Since `favoritesRepository` is now required on `PlantListScreen`, the whole
project fails to compile unless `HomeScreen` also gains a required `favoritesRepository` field
and threads it into its `PlantListScreen(...)` call — and `main.dart`'s `HomeScreen(...)` call
(from Task 3) must pass `widget.favoritesRepository` through. This task's **Files** therefore
also cover `lib/screens/home_screen.dart`, `lib/main.dart`, and `test/screens/home_screen_test.dart`
(update every existing `HomeScreen(...)` construction there to also pass
`favoritesRepository: favRepo`, same setup pattern as the other two test files). Task 6 only
adds the Favorites tile and dark-mode toggle *UI* on top of this already-threaded param.

Add to `test/screens/plant_list_screen_test.dart`:

```dart
testWidgets('tapping the favorite icon marks a plant as favorite', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo),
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
    home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo),
  ));
  await tester.pumpAndSettle();
  expect(find.byIcon(Icons.favorite), findsOneWidget);
});

testWidgets('a favorite toggled on the detail screen still shows updated after popping back', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantListScreen(repository: repo, category: 'vegetable', favoritesRepository: favRepo),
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
```

Add to `test/screens/plant_detail_screen_test.dart`:

```dart
testWidgets('tapping the favorite icon marks the plant as favorite', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantDetailScreen(repository: repo, plantId: 'tomato', favoritesRepository: favRepo),
  ));
  await tester.pumpAndSettle();
  expect(find.byIcon(Icons.favorite_border), findsOneWidget);

  await tester.runAsync(() => tester.tap(find.byIcon(Icons.favorite_border)));
  await tester.pump();
  expect(favRepo.isFavorite('tomato'), isTrue);
  expect(find.byIcon(Icons.favorite), findsOneWidget);
});

testWidgets('shows a filled heart for a plant already favorited in an earlier session', (tester) async {
  await tester.runAsync(() => favRepo.setFavorite('tomato', true));
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantDetailScreen(repository: repo, plantId: 'tomato', favoritesRepository: favRepo),
  ));
  await tester.pumpAndSettle();
  expect(find.byIcon(Icons.favorite), findsOneWidget);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/plant_list_screen_test.dart test/screens/plant_detail_screen_test.dart`
Expected: FAIL — neither screen accepts `favoritesRepository` yet.

- [ ] **Step 3: Implement**

In `lib/screens/plant_list_screen.dart`: add required `favoritesRepository` field/param; give
each `ListTile` a `trailing: IconButton(icon: Icon(widget.favoritesRepository.isFavorite(plant.id) ? Icons.favorite : Icons.favorite_border, color: widget.favoritesRepository.isFavorite(plant.id) ? Colors.red : null), onPressed: () { widget.favoritesRepository.setFavorite(plant.id, !widget.favoritesRepository.isFavorite(plant.id)); setState(() {}); })`;
make `onTap` an `async` callback that `await`s `Navigator.push(...)` (passing
`favoritesRepository: widget.favoritesRepository` into the `PlantDetailScreen(...)` navigation
call) and then, `if (mounted)`, calls `setState(() {})` — see the Global Constraints note on
why popping back needs this to refresh the row's icon.

In `lib/screens/plant_detail_screen.dart`: add required `favoritesRepository` field/param; add
an `actions: [IconButton(...)]` to the loaded-state `AppBar` using the same icon/color/onPressed
pattern (reading/writing `plant.id`, calling `setState(() {})` after toggling — no separate
bool field needed since the icon is computed from `widget.favoritesRepository.isFavorite(plant.id)`
at build time).

In `lib/screens/home_screen.dart`: add required `favoritesRepository` field; pass
`favoritesRepository: favoritesRepository` into the existing `PlantListScreen(...)` call.

In `lib/main.dart`: update the `HomeScreen(repository: widget.repository)` call (from Task 3) to
also pass `favoritesRepository: widget.favoritesRepository`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test`
Expected: the whole suite passes (existing + new) — `HomeScreen`'s signature change means every
test file that constructs it must compile, not just the two named above.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/plant_list_screen.dart lib/screens/plant_detail_screen.dart lib/screens/home_screen.dart lib/main.dart test/screens/plant_list_screen_test.dart test/screens/plant_detail_screen_test.dart test/screens/home_screen_test.dart
git commit -m "Add favorite toggle to PlantListScreen and PlantDetailScreen"
```

---

### Task 5: `FavoritesScreen`

**Files:**
- Create: `lib/screens/favorites_screen.dart`
- Test: `test/screens/favorites_screen_test.dart`

**Interfaces:**
- Consumes: `PlantRepository` (existing), `FavoritesRepository` (Task 1), `CategoryBadge`/`StaggeredFadeIn` (existing),
  `PlantDetailScreen(repository, plantId, initialPlant, favoritesRepository)` (Task 4's signature).
- Produces: `class FavoritesScreen({required PlantRepository repository, required FavoritesRepository favoritesRepository})` — used by Task 6.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:first_seed/data/favorites_repository.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/favorites_screen.dart';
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

  PlantRepository plantRepo() => PlantRepository(jsonLoader: () async => samplePlantsJson);

  testWidgets('shows only the favorited plants', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Mango'), findsNothing);
  });

  testWidgets('shows an empty message when nothing is favorited', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('skips a favorited id that no longer matches any plant', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('does_not_exist', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    expect(find.text('No favorites yet.'), findsOneWidget);
  });

  testWidgets('un-favoriting from this screen removes the plant immediately', (tester) async {
    await tester.runAsync(() => favRepo.setFavorite('tomato', true));
    await tester.pumpWidget(MaterialApp(
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo),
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
      home: FavoritesScreen(repository: plantRepo(), favoritesRepository: favRepo),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato'));
    await tester.pumpAndSettle();
    expect(find.text('Sow seeds 1cm deep'), findsOneWidget);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/favorites_screen_test.dart`
Expected: FAIL — `FavoritesScreen` undefined.

- [ ] **Step 3: Implement `FavoritesScreen` in `lib/screens/favorites_screen.dart`**

A `StatefulWidget` that mirrors `PlantListScreen`'s loading/error pattern: `initState` calls
`repository.loadAll()`, then filters to `plant.id` in `favoritesRepository.favoriteIds`; title
`'Favorites'`; empty state text `'No favorites yet.'`; each row is a `StaggeredFadeIn`-wrapped
`ListTile` with a `CategoryBadge` leading (`plantIconFor(plant.icon)`,
`categoryGradients[plant.category] ?? categoryGradients['vegetable']!`, no `heroTag` — this
screen isn't part of the list↔detail Hero pair) and a trailing favorite `IconButton`
(`Icons.favorite`, since every row here is by definition favorited) that calls
`favoritesRepository.setFavorite(plant.id, false)` then `setState` to remove it from the
displayed list immediately. Tapping a row navigates to
`PlantDetailScreen(repository:, plantId: plant.id, initialPlant: plant, favoritesRepository:)`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/favorites_screen_test.dart`
Expected: 5 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/favorites_screen.dart test/screens/favorites_screen_test.dart
git commit -m "Add FavoritesScreen"
```

---

### Task 6: Home screen's Favorites tile + dark-mode toggle, and final regression pass

**Files:**
- Modify: `lib/screens/home_screen.dart`, `lib/main.dart`, `test/screens/home_screen_test.dart`

**Interfaces:**
- Consumes: `FavoritesScreen` (Task 5); `HomeScreen`'s existing `favoritesRepository` field
  (already added in Task 4, to unblock that task's build — see its Ruling); `FirstSeedApp`'s
  `ThemeMode`/callback shape (Task 3).
- Produces: `HomeScreen` gains 2 more required params on top of Task 4's:
  `required bool isDarkMode, required ValueChanged<bool> onDarkModeChanged`.

- [ ] **Step 1: Update the existing tests and add new ones**

In `test/screens/home_screen_test.dart`: the `HiveTestEnv`/`FavoritesRepository` setup and
`favoritesRepository: favRepo` argument already exist from Task 4 — update **every** existing
`HomeScreen(...)` construction to also pass `isDarkMode: false, onDarkModeChanged: (_) {}`.
Ruling (made during execution): the existing "shows all 3 category options with a badge each"
test's `expect(find.byType(CategoryBadge), findsNWidgets(3))` must become `findsNWidgets(4)`,
since the new Favorites tile (Step 3) also renders a `CategoryBadge` — a pre-existing test's
count assumption changing as a direct, intended consequence of this task's own UI addition, not
a defect.

Add:

```dart
testWidgets('shows a Favorites tile alongside the 3 categories', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: HomeScreen(repository: repo, favoritesRepository: favRepo, isDarkMode: false, onDarkModeChanged: (_) {}),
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
      isDarkMode: false,
      onDarkModeChanged: (v) => calledWith = v,
    ),
  ));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.dark_mode));
  expect(calledWith, isTrue);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/home_screen_test.dart`
Expected: FAIL — `HomeScreen` doesn't accept the new params yet.

- [ ] **Step 3: Implement**

In `lib/screens/home_screen.dart`: add the 2 new required params (`isDarkMode`,
`onDarkModeChanged`); add an `IconButton` to `_HeaderBanner` (pass `isDarkMode`/
`onDarkModeChanged` into it, or keep it in `HomeScreen.build` directly via a `Stack`/`Row` over
the banner — implementer's call) showing
`Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode, color: Colors.white)`, calling
`onDarkModeChanged(!isDarkMode)` on tap. Add a 4th tile after the category loop: a
`StaggeredFadeIn(index: 3, child: Card(ListTile(leading: CategoryBadge(icon: Icons.favorite, colors: const [Color(0xFFE57373), Color(0xFFB71C1C)]), title: const Text('Favorites'), onTap: () => Navigator.push(..., FavoritesScreen(repository: repository, favoritesRepository: favoritesRepository)))))`.

In `lib/main.dart`: update `HomeScreen(repository: widget.repository, favoritesRepository: widget.favoritesRepository)`
(from Task 4) to also pass `isDarkMode: _themeMode == ThemeMode.dark, onDarkModeChanged: _setDarkMode`.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/home_screen_test.dart`
Expected: all tests passed (existing + 2 new).

- [ ] **Step 5: Run the full project suite**

Run: `flutter test`
Expected: all tests pass — read the final summary line for the true count.

- [ ] **Step 6: Run analysis**

Run: `flutter analyze`
Expected: "No issues found!"

- [ ] **Step 7: Commit**

```bash
git add lib/screens/home_screen.dart lib/main.dart test/screens/home_screen_test.dart
git commit -m "Add Favorites tile and dark-mode toggle to Home screen"
```

---

## Self-Review Notes

- **Spec coverage:** Hive foundation (Tasks 1, 2), main.dart wiring + dark theme (Task 3),
  favorite toggle on list/detail (Task 4), Favorites screen (Task 5), Home's Favorites tile +
  dark-mode toggle (Task 6) — every Goal in the spec maps to a task. Real photos and every
  other phase's features are explicitly out of scope here (Non-goals).
- **Review Focus coverage:** item 1 → Task 4's "popping back" test; item 2 → Task 5's
  "un-favoriting from this screen" test; item 3 → Task 3's "starts in dark mode" test;
  item 4 → Task 5's "skips a favorited id" test; item 5 → Task 4's two "already favorited"
  tests (list and detail).
- **Type consistency:** `FavoritesRepository`/`SettingsRepository` constructor shapes and
  method names are identical everywhere they're consumed (Tasks 3, 4, 5, 6).
- **Task ordering:** Task 4 adds `favoritesRepository` to `PlantDetailScreen`/`PlantListScreen`
  before Task 5 (`FavoritesScreen`) navigates into `PlantDetailScreen` with that same param, so
  tasks compile cleanly in numbered order (1→6) with no forward reference.
- **Found and fixed during execution (Task 3/4):** both corrected in the Global Constraints
  above and in every affected task's test code in this document: (1) real Hive I/O triggered
  inside a `testWidgets` body, whether directly awaited or fired by a tap, hangs for the full
  default timeout unless wrapped in `tester.runAsync(...)` — reproduced directly with a scratch
  test before fixing; (2) `PlantListScreen`'s Review Focus item 1 scenario genuinely failed
  before `onTap` was made to `await Navigator.push(...)` and rebuild on return — reproduced as
  a real test failure, not just a theoretical risk.

## Final Review

Fresh reviewer (Opus) on the whole branch, range `0854b1a..e4188ef`. Ran `flutter test` (65/65
passed) and `flutter analyze` (no issues) independently before reviewing.

**Fixed (Important):** `FavoritesScreen`'s own `onTap` had the identical staleness bug as
Review Focus item 1, just on its own navigation into `PlantDetailScreen` instead of
`PlantListScreen`'s — un-favoriting from the detail screen left the plant still listed (with a
filled heart) on `FavoritesScreen` after popping back, since nothing rebuilt that screen on
return either. Reproduced as a failing test
("un-favoriting from the detail screen updates this list after popping back"), then fixed with
the same `await Navigator.push(...)` + `if (mounted) setState(() {})` pattern. RED→GREEN,
full suite 66/66 green after the fix.

**Deferred minors** (not fixed — recorded for a later pass, not this phase):
- `main.dart`'s Hive/`path_provider` startup calls aren't wrapped in error handling; a storage
  failure would currently prevent the app from opening at all.
- Favorite/dark-mode writes are fire-and-forget with no error handling; a failed write would
  leave the UI showing a state that wasn't actually saved.
- The new favorite/dark-mode `IconButton`s have no `tooltip:` for accessibility.
- No end-to-end test exercises `_setDarkMode` actually switching `FirstSeedApp`'s theme and
  persisting it (existing tests cover a stubbed callback and start-up state only).
- `favorites_repository_test.dart`'s "persist across instances" test shares one open box
  between two repository instances, so it would pass even without a real disk write — it should
  close and reopen Hive to prove persistence.
- The design doc describes `favoriteIds` as `ValueListenable`-backed; the implementation (matching
  the plan) returns a plain `List<String>` instead. A reactive box would make the
  "rebuild on return" pattern used three times in this phase unnecessary for future screens —
  worth considering before My Garden adds more navigation paths over shared Hive state.
- The favorite-toggle `IconButton` is duplicated across 3 screens; a small shared widget would
  also centralize the missing tooltip/error-handling fixes above.

**Ruling:** web support (a `web/` folder exists, but `path_provider`'s documents-directory call
doesn't support it) is out of scope — the design doc scopes storage to "a real device", and this
phase's Non-goals already exclude platforms beyond Android-first. Not fixed, not tested; a future
phase targeting web would need to address it.
