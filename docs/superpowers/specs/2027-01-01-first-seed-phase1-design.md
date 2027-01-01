# First Seed — Phase 1: Persistence foundation + Favorites + Dark mode

## Intent
Add the app's first local-storage layer, then build the two simplest
features on top of it to prove it out: Favorites (star a plant, see
them in one place) and a Dark mode toggle. Everything after this phase
(My Garden, reminders, growth progress) builds on the same persistence
layer rather than each inventing its own.

## Goals
- A small local database (Hive) the app can read/write to, replacing
  the MVP's "no database" call now that real app state needs to persist.
- Star/unstar any plant from its list row or its detail screen; a new
  "Favorites" tile on Home showing every starred plant across categories.
- A light/dark mode toggle, remembered between launches, via an icon
  button on the Home header.
- Both the favorite set and the theme choice survive an app restart.

## Non-goals
- My Garden tracker, reminders, growth-stage progress, search, seasonal
  suggestions, more plants, companion-planting notes — later phases.
- Real photos — out of scope; icons/gradient badges stay as they are.
- Any sync/backend — Hive is purely local, same offline-first rule as
  the rest of the app.

## Architecture
- **Dependencies added:** `hive` (pure-Dart local DB, no platform
  channels, so it's as easy to unit-test as the existing JSON loading)
  and `path_provider` (to find a writable app-documents directory on a
  real device; tests point Hive at a temp directory instead).
- **`lib/data/favorites_repository.dart`** — `FavoritesRepository`,
  constructed with an already-open `Box<bool>` (mirrors `PlantRepository`'s
  injectable-loader pattern for testability). `isFavorite(id)`,
  `setFavorite(id, bool)`, `favoriteIds` (a `List<String>`,
  `ValueListenable`-backed so the UI can react to changes without a
  state-management package).
- **`lib/data/settings_repository.dart`** — `SettingsRepository`, same
  shape, over a `Box` named `settings`: `isDarkMode`, `setDarkMode(bool)`.
- **`lib/main.dart`** — opens both Hive boxes before `runApp`;
  `FirstSeedApp` becomes a `StatefulWidget` holding the current
  `ThemeMode`, loaded from `SettingsRepository` at startup. `MaterialApp`
  gains a `darkTheme` (`Brightness.dark`, same seed color) alongside the
  existing light `theme`.
- **Prop-drilling, not a state package:** `FavoritesRepository` and the
  dark-mode toggle callback are threaded through `HomeScreen` →
  `PlantListScreen` → `PlantDetailScreen` constructors, the same explicit
  style already used for `PlantRepository`.
- **New screen:** `lib/screens/favorites_screen.dart` — loads all plants
  via the existing `PlantRepository`, filters to `FavoritesRepository`'s
  starred ids, renders with the same `CategoryBadge`/`StaggeredFadeIn`
  look as `PlantListScreen`.
- **Home screen:** gains a 4th tile ("Favorites", heart icon) alongside
  the 3 categories, and a sun/moon `IconButton` in the header banner for
  the dark-mode toggle.
- **List/detail screens:** gain a favorite-toggle `IconButton`
  (`Icons.favorite`/`Icons.favorite_border`) — trailing on each list row,
  and near the badge on the detail screen.

## What's left to the builder
- Exact icon choice/placement pixels for the two new toggle buttons.
- Dark theme's exact seed/contrast tuning beyond `Brightness.dark`.
