# HARVESTIQ

*Grow smarter. Feed your soil. Harvest more.*

HARVESTIQ is a smart farming application that plans fertiliser for smallholder plots. It converts a plot size and a crop into nutrient targets, chooses the fertiliser products that cover those targets, rounds purchases up to whole bags, estimates the cost, builds a growth-stage application schedule and records what was really applied.

## What the application does

- Splash, onboarding and account flows (local account, guest session, or a clearly labelled demo farm).
- Dashboard with a personalised greeting, farm overview metrics, upcoming applications, recent calculations and a seasonal spending chart.
- Plot management: create, edit, archive and delete plots with area units, soil type, planting dates, location and notes.
- Five-step fertiliser calculator: plot, area and soil, nutrient targets, product selection, review.
- Results with nutrient coverage, product breakdown, cost comparison of alternative blends, and a plain-language explanation generated from the actual numbers.
- Growth-stage schedule with reminders, rescheduling and mark-as-completed actions.
- Application recording with a neutral plan-versus-actual comparison and an edit history.
- Seasonal yield and spending records with charts.
- Fertiliser and crop libraries that the user can extend.
- Settings with unit, currency, language and text-size preferences, data export and privacy information.
- Printable PDF report export and plain text sharing.

## Architecture

```
lib/
  core/         design tokens, theme, localisation tables, formatters, shared widgets
  data/         AppState container, local persistence, demonstration seed data
  engine/       unit conversion, calculation engine, schedule planner, explanation engine
  models/       plot, crop, product, calculation, schedule, application and season models
  screens/      one file per screen family
  services/     PDF report generation
```

The calculation engine is pure Dart with no Flutter dependencies, so it can be tested in isolation. All inputs are stored in base units (hectares, kilograms, nutrient fractions) and converted for display.

## Calculation approach

1. Convert the plot area to hectares and multiply each kg/ha nutrient target by the area.
2. Cover the most constrained nutrient first, choosing the cheapest available source per kilogram of nutrient, or the highest nutrient share when prices are missing.
3. Record every nutrient each selected product contributes, so nitrogen supplied by blends such as DAP is never counted twice. A product is rejected when it would oversupply another nutrient beyond 125 per cent of its target.
4. Cover the remaining nitrogen and re-check all three nutrient balances.
5. Round bag counts up to whole bags, keeping the exact required quantity, the purchased quantity and the unused reserve separate.

Deficits, oversupply, missing prices and mixed currencies are always reported rather than hidden.

## Data, accounts and offline use

Records are stored on the device as JSON through `shared_preferences`, one dataset per account, so the application works fully offline. Passwords are stored only as a salted SHA-256 hash. A `SyncService` abstraction with a local-only implementation defines the future cloud path; the settings screen states honestly that cloud backup is not configured in this build.

Crop recommendations and example prices in the demonstration data are labelled as demonstration data and must be confirmed with a soil test and a local agricultural extension officer.

## Running

```
flutter pub get
flutter run
flutter test
flutter analyze
```

## Photograph credits

See `assets/images/CREDITS.txt` for the author and licence of every bundled photograph.
