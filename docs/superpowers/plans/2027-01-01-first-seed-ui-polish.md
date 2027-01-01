# First Seed UI Polish Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the existing Home/PlantList/PlantDetail screens a nicer look — a decorated Home header, colorful gradient icon badges for categories and plants, a `Hero` transition from list to detail, and a light staggered fade/slide-in for lists — with no new packages and no downloaded images.

**Architecture:** Two new small reusable widgets (`CategoryBadge`, `StaggeredFadeIn`) built from plain Flutter primitives (`Container`/gradient/`Icon`, `AnimationController`), wired into the three existing screens. No changes to `Plant`, `PlantRepository`, navigation structure, or data.

**Tech Stack:** Flutter/Dart, Material 3, `flutter_test`. No new pub packages.

**Spec:** `docs/superpowers/specs/2027-01-01-first-seed-ui-polish-design.md`

## Global Constraints

- No new pub packages — animations use Flutter's own `AnimationController`/implicit-animation widgets.
- No real or downloaded photos — every visual is Flutter-drawn (`Icon` + gradient `Container`).
- Must not regress the existing 27 tests; where a screen's structure changes, update the test that asserts on it rather than deleting coverage.
- Every animation has a bounded duration so `pumpAndSettle()` resolves in tests.
- Shared `Hero` tag format: `'plant-icon-${plant.id}'`, used by both the list row's badge and the detail screen's header badge for the same plant.
- Category gradient colors (from the spec): `vegetable` → green, `fruit` → orange, `tree` → brown.

## Review Focus

1. A plant list longer than the stagger's delay cap must still render and let widget tests settle quickly, not hang waiting on an uncapped delay.
2. Every bundled plant has a unique `id`, so two badges can never share a `Hero` tag on the same screen (which crashes Flutter with a duplicate-hero-tag error).
3. The detail screen's not-found and load-error states must never render a `CategoryBadge`/`Hero` with no matching partner on the list screen.
4. Each category's gradient must be dark enough that the white icon drawn on top of it stays legible (a reasonable person must be able to see the icon, not just a gradient blob).
5. Tapping a tile during its entrance fade/slide animation (before it settles) must still navigate — the animation must never block touch input.

---

## File Structure

```
first_seed/
├── lib/
│   ├── constants/plant_ui.dart          (modify: add categoryGradients)
│   ├── widgets/
│   │   ├── category_badge.dart          (new)
│   │   └── staggered_fade_in.dart       (new)
│   └── screens/
│       ├── home_screen.dart             (modify: header banner + badge tiles + stagger)
│       ├── plant_list_screen.dart       (modify: badge leading + hero tag + stagger)
│       └── plant_detail_screen.dart     (modify: large hero badge header)
└── test/
    ├── constants/plant_ui_test.dart     (modify: gradient coverage + legibility)
    ├── widgets/
    │   ├── category_badge_test.dart     (new)
    │   └── staggered_fade_in_test.dart  (new)
    └── screens/
        ├── home_screen_test.dart        (modify)
        ├── plant_list_screen_test.dart  (modify)
        └── plant_detail_screen_test.dart (modify)
```

---

### Task 1: Category gradients + `CategoryBadge` widget

**Files:**
- Modify: `lib/constants/plant_ui.dart`
- Create: `lib/widgets/category_badge.dart`
- Test: `test/constants/plant_ui_test.dart` (add cases), `test/widgets/category_badge_test.dart` (new)

**Interfaces:**
- Consumes: `allCategories` (existing).
- Produces: `const Map<String, List<Color>> categoryGradients` in `plant_ui.dart`; `class CategoryBadge({required IconData icon, required List<Color> colors, double size = 56, Object? heroTag})` in `category_badge.dart`, used by Tasks 3, 4, 5.

- [ ] **Step 1: Write the failing tests**

Add to `test/constants/plant_ui_test.dart`:

```dart
test('every category has a 2-color gradient', () {
  for (final category in allCategories) {
    expect(categoryGradients[category]?.length, 2);
  }
});

test('every category gradient is dark enough for a white icon to stay legible', () {
  for (final category in allCategories) {
    final darker = categoryGradients[category]!.last;
    expect(darker.computeLuminance(), lessThan(0.5));
  }
});

test('every bundled plant has a unique id (no Hero tag can collide)', () async {
  final repo = PlantRepository();
  final plants = await repo.loadAll();
  final ids = plants.map((p) => p.id).toList();
  expect(ids.toSet().length, ids.length);
});
```
(the third test needs `import 'package:first_seed/data/plant_repository.dart';` added to the test file's imports — it loads the real bundled asset, not a fixture.)

Create `test/widgets/category_badge_test.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/category_badge.dart';

void main() {
  testWidgets('renders the icon inside a circular gradient container', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal])),
    ));
    expect(find.byIcon(Icons.eco), findsOneWidget);
    final container = tester.widget<Container>(find.byType(Container).first);
    final decoration = container.decoration as BoxDecoration;
    expect(decoration.shape, BoxShape.circle);
  });

  testWidgets('wraps itself in a Hero with the given tag when heroTag is set', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal], heroTag: 'tag-1'),
      ),
    ));
    expect(find.byType(Hero), findsOneWidget);
    expect(tester.widget<Hero>(find.byType(Hero)).tag, 'tag-1');
  });

  testWidgets('does not render a Hero when heroTag is null', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: CategoryBadge(icon: Icons.eco, colors: [Colors.green, Colors.teal])),
    ));
    expect(find.byType(Hero), findsNothing);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/constants/plant_ui_test.dart test/widgets/category_badge_test.dart`
Expected: FAIL — `categoryGradients` and `CategoryBadge` undefined.

- [ ] **Step 3: Implement**

In `lib/constants/plant_ui.dart`, add:

```dart
const Map<String, List<Color>> categoryGradients = {
  'vegetable': [Color(0xFF81C784), Color(0xFF2E7D32)],
  'fruit': [Color(0xFFFFB74D), Color(0xFFEF6C00)],
  'tree': [Color(0xFFA1887F), Color(0xFF4E342E)],
};
```

In `lib/widgets/category_badge.dart`, implement `CategoryBadge` as a `StatelessWidget`: a `Container` of `width`/`height` = `size`, `BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: colors, begin: Alignment.topLeft, end: Alignment.bottomRight))`, centering `Icon(icon, color: Colors.white, size: size * 0.5)`. When `heroTag != null`, wrap the container in `Hero(tag: heroTag!, child: ...)`; otherwise return the container directly.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/constants/plant_ui_test.dart test/widgets/category_badge_test.dart`
Expected: 7 tests passed (4 existing + 3 new in `plant_ui_test.dart`, 3 new in `category_badge_test.dart` — run both files to confirm the full combined count in their output).

- [ ] **Step 5: Commit**

```bash
git add lib/constants/plant_ui.dart lib/widgets/category_badge.dart test/constants/plant_ui_test.dart test/widgets/category_badge_test.dart
git commit -m "Add category gradients and CategoryBadge widget"
```

---

### Task 2: `StaggeredFadeIn` widget

**Files:**
- Create: `lib/widgets/staggered_fade_in.dart`
- Test: `test/widgets/staggered_fade_in_test.dart`

**Interfaces:**
- Consumes: nothing.
- Produces: `class StaggeredFadeIn({required int index, required Widget child})`, used by Tasks 3 and 4.

- [ ] **Step 1: Write the failing tests**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/widgets/staggered_fade_in.dart';

void main() {
  testWidgets('renders its child immediately', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 0, child: Text('Hello'))),
    ));
    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('settles to fully visible once its animation completes', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 0, child: Text('Hello'))),
    ));
    await tester.pumpAndSettle();
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('caps the stagger delay so a far-down index still settles quickly', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: StaggeredFadeIn(index: 20, child: Text('Hello'))),
    ));
    await tester.pump(const Duration(milliseconds: 700));
    final fade = tester.widget<FadeTransition>(find.byType(FadeTransition));
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('does not block taps on its child even mid-animation', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: StaggeredFadeIn(
          index: 0,
          child: GestureDetector(onTap: () => tapped = true, child: const Text('Hello')),
        ),
      ),
    ));
    await tester.tap(find.text('Hello'));
    expect(tapped, isTrue);
  });
}
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/widgets/staggered_fade_in_test.dart`
Expected: FAIL — `StaggeredFadeIn` is undefined.

- [ ] **Step 3: Implement `StaggeredFadeIn` in `lib/widgets/staggered_fade_in.dart`**

`StatefulWidget` with `SingleTickerProviderStateMixin`. `AnimationController` duration 300ms; opacity via `CurvedAnimation(curve: Curves.easeOut)`; slide via `Tween<Offset>(begin: Offset(0, 0.08), end: Offset.zero)` animated by the same curved animation. In `initState`, compute `delay = Duration(milliseconds: 60 * index.clamp(0, 6))` and call `_controller.forward()` after `Future.delayed(delay)`, guarded by `if (mounted)`. `dispose()` disposes the controller. `build` returns `FadeTransition(opacity: ..., child: SlideTransition(position: ..., child: widget.child))` — neither transition widget blocks hit-testing by default, so no extra step is needed for the tap-through test.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/widgets/staggered_fade_in_test.dart`
Expected: 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/widgets/staggered_fade_in.dart test/widgets/staggered_fade_in_test.dart
git commit -m "Add StaggeredFadeIn widget"
```

---

### Task 3: Home screen redesign

**Files:**
- Modify: `lib/screens/home_screen.dart`
- Test: `test/screens/home_screen_test.dart` (modify)

**Interfaces:**
- Consumes: `categoryGradients`, `CategoryBadge` (Task 1), `StaggeredFadeIn` (Task 2), existing `allCategories`/`categoryDisplayNames`/`categoryIcons`.
- Produces: same public `HomeScreen({required PlantRepository repository})` signature — internal layout only.

- [ ] **Step 1: Update the failing/changed tests**

Replace the contents of `test/screens/home_screen_test.dart` with:

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:first_seed/data/plant_repository.dart';
import 'package:first_seed/screens/home_screen.dart';
import 'package:first_seed/widgets/category_badge.dart';
import '../fixtures/sample_plants.dart';

void main() {
  testWidgets('shows a header banner with the app name', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('First Seed'), findsOneWidget);
  });

  testWidgets('shows all 3 category options with a badge each', (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(repository: repo)));
    await tester.pumpAndSettle();
    expect(find.text('Vegetables'), findsOneWidget);
    expect(find.text('Fruits'), findsOneWidget);
    expect(find.text('Trees'), findsOneWidget);
    expect(find.byType(CategoryBadge), findsNWidgets(3));
  });

  testWidgets("tapping Vegetables navigates to that category's plant list", (tester) async {
    final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
    await tester.pumpWidget(MaterialApp(home: HomeScreen(repository: repo)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vegetables'));
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
  });

  testWidgets('tapping a category tile navigates even mid entrance-animation', (tester) async {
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
Expected: FAIL — no `CategoryBadge` shown yet (current `HomeScreen` uses plain `Icon`), no banner text beyond the `AppBar` title (depends on current layout, but the `CategoryBadge` assertion fails regardless).

- [ ] **Step 3: Implement**

Rewrite `lib/screens/home_screen.dart`'s `build`: drop the `AppBar`; `Scaffold(body: SafeArea(child: Column(children: [_HeaderBanner(), Expanded(child: ListView(...))])))`. `_HeaderBanner` is a private widget: a `Container` with a green gradient background (reuse `categoryGradients['vegetable']` or a dedicated pair), padding, containing `Text('First Seed', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white))` and a short tagline `Text('Grow something new today', style: ...)`. The `ListView` keeps one `Card`/`ListTile` per category from `allCategories`, now with `leading: CategoryBadge(icon: categoryIcons[category]!, colors: categoryGradients[category]!)` (no `heroTag` — Home's category tiles don't participate in a Hero flight), each tile wrapped in `StaggeredFadeIn(index: allCategories.indexOf(category), child: ...)`. Navigation `onTap` is unchanged.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/home_screen_test.dart`
Expected: 4 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/home_screen.dart test/screens/home_screen_test.dart
git commit -m "Redesign Home screen with header banner and gradient badges"
```

---

### Task 4: Plant list screen redesign

**Files:**
- Modify: `lib/screens/plant_list_screen.dart`
- Test: `test/screens/plant_list_screen_test.dart` (modify)

**Interfaces:**
- Consumes: `categoryGradients`, `CategoryBadge` (Task 1), `StaggeredFadeIn` (Task 2).
- Produces: same public `PlantListScreen({required PlantRepository repository, required String category})` signature.

- [ ] **Step 1: Update the failing/changed tests**

Add to `test/screens/plant_list_screen_test.dart` (keep the existing 5 tests; add this one), with `import 'package:first_seed/widgets/category_badge.dart';` added:

```dart
testWidgets('shows a gradient badge with a Hero tag matching the plant id', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantListScreen(repository: repo, category: 'vegetable'),
  ));
  await tester.pumpAndSettle();
  expect(find.byType(CategoryBadge), findsOneWidget);
  expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/screens/plant_list_screen_test.dart`
Expected: FAIL — no `CategoryBadge`/`Hero` rendered yet.

- [ ] **Step 3: Implement**

In `lib/screens/plant_list_screen.dart`, replace each `ListTile`'s `leading: Icon(plantIconFor(plant.icon))` with `leading: CategoryBadge(icon: plantIconFor(plant.icon), colors: categoryGradients[plant.category] ?? categoryGradients['vegetable']!, size: 48, heroTag: 'plant-icon-${plant.id}')`. Wrap each `ListTile` in `StaggeredFadeIn(index: plants.indexOf(plant), child: ...)`. Everything else (onTap navigation, empty/loading/error states) is unchanged.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/plant_list_screen_test.dart`
Expected: 6 tests passed.

- [ ] **Step 5: Commit**

```bash
git add lib/screens/plant_list_screen.dart test/screens/plant_list_screen_test.dart
git commit -m "Add gradient badges and Hero tags to PlantListScreen"
```

---

### Task 5: Plant detail screen header + final regression pass

**Files:**
- Modify: `lib/screens/plant_detail_screen.dart`
- Test: `test/screens/plant_detail_screen_test.dart` (modify)

**Interfaces:**
- Consumes: `categoryGradients`, `CategoryBadge` (Task 1).
- Produces: same public `PlantDetailScreen({required PlantRepository repository, required String plantId})` signature.

- [ ] **Step 1: Update the failing/changed tests**

Add to `test/screens/plant_detail_screen_test.dart` (keep the existing 5 tests; add these two), with `import 'package:first_seed/widgets/category_badge.dart';` added:

```dart
testWidgets('shows a large badge with a Hero tag matching the list screen', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantDetailScreen(repository: repo, plantId: 'tomato'),
  ));
  await tester.pumpAndSettle();
  expect(find.byType(CategoryBadge), findsOneWidget);
  expect(tester.widget<Hero>(find.byType(Hero)).tag, 'plant-icon-tomato');
});

testWidgets('renders no badge or Hero in the not-found state', (tester) async {
  final repo = PlantRepository(jsonLoader: () async => samplePlantsJson);
  await tester.pumpWidget(MaterialApp(
    home: PlantDetailScreen(repository: repo, plantId: 'does_not_exist'),
  ));
  await tester.pumpAndSettle();
  expect(find.byType(CategoryBadge), findsNothing);
  expect(find.byType(Hero), findsNothing);
});
```

- [ ] **Step 2: Run tests to verify they fail**

Run: `flutter test test/screens/plant_detail_screen_test.dart`
Expected: FAIL on the first new test (no `CategoryBadge`/`Hero` yet); the not-found test passes already (nothing to regress there) but run both together to confirm.

- [ ] **Step 3: Implement**

In the loaded-state branch of `lib/screens/plant_detail_screen.dart`'s `build`, add a header area above the existing description/steps `ListView` content (inside the same `SafeArea`/scroll view, e.g. as the `ListView`'s first child, wrapped in `Center`): `CategoryBadge(icon: plantIconFor(plant.icon), colors: categoryGradients[plant.category] ?? categoryGradients['vegetable']!, size: 96, heroTag: 'plant-icon-${plant.id}')`, then a `SizedBox(height: 16)` before the existing description text. The loading and not-found/error branches are untouched (no badge, no Hero there) — keeping Review Focus item 3 true by construction. `plantIconFor` and `categoryGradients` need new imports in this file.

- [ ] **Step 4: Run tests to verify they pass**

Run: `flutter test test/screens/plant_detail_screen_test.dart`
Expected: 7 tests passed.

- [ ] **Step 5: Run the full project suite**

Run: `flutter test`
Expected: all tests pass (27 from the MVP plan + this plan's new tests — read the final summary line for the true count, since task-by-task counts above are per-file).

- [ ] **Step 6: Run analysis**

Run: `flutter analyze`
Expected: "No issues found!"

- [ ] **Step 7: Commit**

```bash
git add lib/screens/plant_detail_screen.dart test/screens/plant_detail_screen_test.dart
git commit -m "Add Hero-animated badge header to PlantDetailScreen"
```

---

## Self-Review Notes

- **Spec coverage:** Home header banner + category badges (Task 3), plant list badges + Hero tags (Task 4), detail header badge + Hero (Task 5), gradients (Task 1), stagger animation (Task 2) — every Goal in the spec maps to a task. No real/downloaded images anywhere, no new packages anywhere (Global Constraints honored throughout).
- **Review Focus coverage:** item 1 → Task 2 Step 1 third test; item 2 → Task 1 Step 1 third test (against the real bundled asset); item 3 → Task 5 Step 1 second test; item 4 → Task 1 Step 1 second test; item 5 → Task 2 Step 1 fourth test and Task 3 Step 1 fourth test.
- **Type consistency:** `CategoryBadge(icon, colors, size, heroTag)` and `StaggeredFadeIn(index, child)` are named and typed identically everywhere they're consumed (Tasks 3, 4, 5). `categoryGradients` keys match `allCategories` throughout.
