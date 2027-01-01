# First Seed — Malayalam UI Translation Design (short)

## Intent
Let someone switch the app's UI chrome to Malayalam from a control at the
top of the Home screen, and remember that choice between launches.

## Scope (decided)
- **Translated now:** screen titles/app name, the Home tagline, category
  names (Vegetables/Fruits/Trees), and the loading/error/empty messages
  ("Couldn't load plants.", "Plant not found.", etc.).
- **Not translated now (skipped, for a later pass):** each plant's name,
  description, and planting steps — these stay English; they live in
  `assets/data/plants.json` and are a separate, larger translation effort.

## Switch + persistence (decided from the Q&A)
- A single dropdown-style button at the top of the Home header banner,
  showing the current language, with English/Malayalam as its two
  choices. Picking one re-renders the whole app in that language
  immediately.
- The choice is remembered across app restarts via `shared_preferences`
  (the one new dependency this adds — every other constraint from the
  earlier UI-polish plan still holds: no other new packages, no backend).

## Architecture
- `AppLanguage` enum (`english`, `malayalam`).
- A small string table (`Map<String, Map<AppLanguage, String>>`) for the
  UI strings listed above, with a `tr(AppLanguage, key)` helper —
  mirrors the existing `categoryDisplayNames`-style constant maps rather
  than adding Flutter's full intl/l10n code-gen machinery, which is more
  scaffolding than two locales and a dozen strings need.
- `FirstSeedApp` becomes `StatefulWidget`, owns the current `AppLanguage`,
  loads it from `shared_preferences` at startup, and passes it (plus a
  change callback) down through `HomeScreen` → `PlantListScreen` →
  `PlantDetailScreen`, the same explicit prop-drilling already used for
  `PlantRepository` — no state-management package added.

## Non-goals / anti-goals
- No live translation API call (the app is offline-first; baking the
  strings in at build time is the same pattern already used for plant
  content).
- No change to navigation, data model, or the plant JSON in this pass.
