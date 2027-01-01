# First Seed — MVP Design

## Intent / Why

First Seed is a mobile app that helps someone who has a seed or sapling
figure out how to actually plant and grow it. The long-term vision
(stated by the user) includes a habit tracker, day-to-day reminders,
goals, and personalized "new plant" suggestions. This design covers
only the first slice: **pick a plant, see how to plant it.** Everything
else is deferred until this core flow exists and works.

## Goals (this phase)

- A Flutter mobile app named "First Seed", running on Android.
- Home screen with three category choices: **Vegetables**, **Trees**,
  **Fruits**.
- Tapping a category shows the plants available in it.
- Tapping a plant shows a step-by-step planting instruction guide for
  that specific seed/sapling.
- Starter content, drafted from general agricultural knowledge, for 7
  plants:
  - Vegetables: Tomato, Chili, Spinach
  - Fruits: Mango, Guava
  - Trees: Neem, Coconut
- Content lives in bundled JSON files, not hardcoded Dart, not a
  database.
- Works fully offline (no network calls needed for this phase).

## Non-goals (deferred, not built now)

- Habit tracker, day-to-day reminders, goals/progress tracking.
- "Suggest a new plant" / personalization.
- User accounts, login, or any per-user saved state.
- A backend or cloud sync of any kind.
- iOS build/release (the Dart code will still be iOS-compatible, but
  building and testing on iOS needs a Mac, which isn't available on
  this Windows machine — revisit later).

## Anti-goals

- Do not introduce a database (Hive/sqflite) or backend for this
  phase — there is no per-user data yet to justify one.
- Do not add a state-management package (Provider/Riverpod/Bloc) or a
  routing package (go_router) — the screen flow is a simple forward
  stack that Flutter's built-in `Navigator` handles directly.
- Do not source or download real plant photos — licensing risk and
  unnecessary setup for an MVP. Use Flutter's built-in Material icons
  per plant/category instead.

## Constraints

- Development machine is Windows: Android builds/testing only for now.
- No internet dependency for the app itself.

## Approaches considered

| # | Approach | Trade-off |
|---|----------|-----------|
| A | Plant data as plain Dart objects in code | Fastest, zero setup, but content changes require touching/recompiling Dart code |
| **B (chosen)** | Plant data as bundled JSON assets, parsed at startup | Small amount of loading/parsing plumbing; content (text, steps) lives in plain JSON files separate from code, easy to read/edit/extend |
| C | Local database seeded with content | Unnecessary until the app has real per-user state to persist (habit tracker phase) |

The user chose **B**. Regardless of A vs B vs C, the data is accessed
through a small repository layer so the UI code never talks to JSON
(or a future database) directly — this makes moving to C later, when
the habit tracker needs real persistence, a swap behind that seam
rather than a rewrite.

## How it's built (decided)

- **Platform:** Flutter (Dart), Material 3 widgets.
- **Project structure:**
  - `assets/data/plants.json` — the 7 starter plants (id, name,
    category, icon name, short description, ordered list of planting
    steps).
  - `lib/models/plant.dart` — `Plant` data class + JSON
    (de)serialization.
  - `lib/data/plant_repository.dart` — loads and parses
    `plants.json` (via Flutter's `rootBundle`), exposes
    `getCategories()`, `getPlantsByCategory()`, `getPlantById()`.
  - `lib/screens/home_screen.dart` — 3 category cards.
  - `lib/screens/plant_list_screen.dart` — plants within a chosen
    category.
  - `lib/screens/plant_detail_screen.dart` — the step-by-step guide
    for one plant.
  - `lib/main.dart` — app entry point, theme, initial route.
- **Navigation:** built-in `Navigator.push` / `MaterialPageRoute`,
  passing the category or plant id forward.
- **State management:** none beyond each screen's own local
  `StatefulWidget` state (e.g. a loading flag while JSON parses). No
  cross-screen shared state exists yet.
- **Icons/visuals:** Material Icons mapped per plant/category (e.g. a
  generic vegetable/fruit/tree icon, or a closest-match icon per
  plant), not photographic images.
- **Package name / app id:** `com.firstseed.app` (placeholder,
  changeable later without affecting this design).

## What's left to the builder

- Exact JSON schema field names (kept consistent across the repository
  layer and the 7 starter entries).
- The actual wording of each plant's step-by-step planting
  instructions (drafted content, not sourced from the user).
- Visual polish of the three screens (card layout, spacing, color
  per category) within Material defaults.
- Picking the closest available Material icon per plant where there
  is no exact match.
