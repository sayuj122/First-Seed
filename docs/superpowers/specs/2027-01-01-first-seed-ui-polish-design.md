# First Seed — UI Polish (Home screen + Plant guide visuals) Design

## Intent

The core MVP flow works end-to-end on-device. This phase makes it look
like a real app: a nicer Home screen, richer visuals on the plant list
and guide screens, and light animation — without adding real downloaded
photos (copyright risk, explicitly an anti-goal already) or any new
package dependency.

## Goals

- Home screen: a decorated header (app name + tagline, green gradient)
  above 3 large, colorful category tiles (gradient circular icon badge +
  label), replacing the current plain `ListTile` rows.
- Plant list screen: each row gets a colorful circular icon badge
  (category-colored gradient) instead of a plain `Icon`.
- Plant detail screen: a larger version of the same badge in a header
  area above the name/description, `Hero`-animated from the list row the
  user tapped. Steps keep numbered circular badges, restyled to match.
- Motion: a `Hero` transition for the tapped plant's badge (list → detail),
  plus a short staggered fade/slide-in for list items and category tiles
  when a screen first appears.
- All new visuals are Flutter-drawn (`Icon` + `Container`/gradient/shape),
  not photographs or downloaded assets.

## Non-goals

- No real plant photos (user confirmed: option 1, illustrated/drawn
  graphics only).
- No new pub packages (animations are built with Flutter's own
  `AnimationController`/implicit animation widgets).
- No change to navigation structure, data model, or repository — this is
  a visual layer on top of the existing Home → List → Detail flow.
- No change to the habit-tracker/reminders/goals scope — still deferred.

## Anti-goals

- Don't introduce a design-system package or theming library for 3
  screens.
- Don't hand-roll pixel-perfect custom painting (e.g. a drawn tomato
  shape) — gradient icon badges are the "simple" bar the user asked for.

## Constraints

- Must not break the existing 27 tests; where visual structure changes
  (e.g. `Icon` wrapped in a badge), update the tests that assert on it,
  not delete coverage.
- Every animation must have a bounded duration so `pumpAndSettle()` in
  existing/new widget tests still resolves.

## Approach

One sensible approach, no real alternatives worth presenting: build two
small reusable widgets —

- `CategoryBadge` (or `PlantBadge`): a `Container` with a
  `RadialGradient`/`LinearGradient` background (color keyed by category),
  clipped to a circle, with the category/plant `Icon` centered inside,
  optionally wrapped in a `Hero` with a tag derived from the plant id.
- `StaggeredFadeIn`: a small `StatefulWidget` (`SingleTickerProviderStateMixin`)
  that fades+slides its child in, given an `index` (for stagger delay) and
  a `child`.

Both are plain Flutter, no new dependencies.

## Decided

- Category colors: `vegetable` → green, `fruit` → orange, `tree` → brown/teal
  (exact `Color` values are the builder's call, keeping Material defaults
  reasonable).
- Badge size: ~56px in lists/Home, ~96px in the detail header.
- Hero tag: `'plant-icon-${plant.id}'`, shared between the list row's
  badge and the detail screen's header badge.
- Stagger timing: ~300ms fade+slide per item, ~60ms delay per index,
  capped so a long list doesn't feel sluggish (e.g. cap the delay at
  index 6).

## What's left to the builder

- Exact gradient color pairs per category.
- Exact badge/typography spacing and the header banner's exact wording
  ("First Seed" + a short tagline).
