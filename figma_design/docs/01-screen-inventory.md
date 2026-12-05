# Screen inventory

The Figma file contains 35 frames on page **03 Application screens**. They cover 24 implemented screens and their tabs, carousel pages, continuation and shared interface states. Every frame is a 390 dp wide Android frame at least 844 dp tall, built with auto layout and editable content. Long screens grow beyond 844 dp to show the whole scroll; short screens stay at phone height.

Names below match the layer names in Figma. Source paths are relative to the Flutter project root.

## Entry and access (6 frames)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| Splash | `lib/screens/splash_screen.dart` | Screen | Midnight gradient, seedling lockup, tagline, loading indicator, version. Routes to onboarding or sign in after the session check. |
| Onboarding 1 | `lib/screens/onboarding_screen.dart` | Carousel page 1 | Field photograph placeholder, "Know what your plot needs" proposition, progress dots, Skip and Next. |
| Onboarding 2 | `lib/screens/onboarding_screen.dart` | Carousel page 2 | Soil photograph placeholder, "Compare products and prices" explanation, progress dots. |
| Onboarding 3 | `lib/screens/onboarding_screen.dart` | Carousel page 3 | Farmer photograph placeholder, "Schedule and track every application" explanation, Get started action. |
| Sign in | `lib/screens/auth_screen.dart` | Screen, sign-in mode | Brand header, email and password fields, show password, demo account fill, guest access, create account link, local data note. |
| Create account | `lib/screens/auth_screen.dart` | Screen, registration mode | Name, farm name, email, password, confirmation, validation error, create account action. |

Sign in and Create account are two modes of one `AuthScreen` widget. They are drawn as separate frames because the fields and primary action differ.

## Home and farm setup (8 frames)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| Dashboard | `lib/screens/dashboard_screen.dart` | Tab screen | Time-aware greeting, forest hero with Calculate action, cultivated area, active plans and spend metrics, next application, quick actions, recent calculations. |
| My plots | `lib/screens/plots_screen.dart` | Tab screen | Total cultivated area, three seeded plot cards with crop, area, soil and plan status, search and add plot. |
| Plot detail | `lib/screens/plot_detail_screen.dart` | Pushed screen | Photograph hero, plot facts, four tabs (Details, Fertiliser plans, Applications, Seasons), nutrient plan card, application rows, edit and delete. |
| New plot | `lib/screens/plot_form_screen.dart` | Pushed form | Plot name, area with unit choice, crop selection, soil test values, notes, validation and save. |
| Crop library | `lib/screens/library/crop_library_screen.dart` | Pushed screen | Search, crop cards with nutrient targets per hectare and season length, add and edit. |
| Crop form | `lib/screens/library/crop_library_screen.dart` (`CropFormScreen`) | Pushed form | Crop name, N, P2O5, K2O targets, season length, notes, save. |
| Fertiliser library | `lib/screens/library/fertiliser_library_screen.dart` | Pushed screen | Search and filter, product cards with analysis, bag weight, price, stock state, add and edit. |
| Fertiliser form | `lib/screens/library/fertiliser_library_screen.dart` (`FertiliserFormScreen`) | Pushed form | Product name, N, P2O5, K2O, bag weight, price and currency, stock, notes, save. |

## New calculation (5 frames)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| Step 1 plot | `lib/screens/calculator/calculator_screen.dart` | Wizard step 1 of 5 | Progress indicator, plot selection cards, selected state, add plot shortcut, Continue. |
| Step 2 soil | `lib/screens/calculator/calculator_screen.dart` | Wizard step 2 of 5 | Soil test values for nitrogen, phosphorus and potassium, explanation that results reduce the requirement, skip option. |
| Step 3 nutrients | `lib/screens/calculator/calculator_screen.dart` | Wizard step 3 of 5 | Editable N, P2O5 and K2O targets per hectare, crop defaults, area conversion reminder, validation. |
| Step 4 products | `lib/screens/calculator/calculator_screen.dart` | Wizard step 4 of 5 | Product selection and ordering, stock warnings, currency note, explanation that only selected products are blended. |
| Step 5 review | `lib/screens/calculator/calculator_screen.dart` | Wizard step 5 of 5 | Read-only summary of plot, area, targets and selected products, edit links, Calculate action. |

The five frames are the five pages of one `CalculatorScreen`; they are not separate routes.

## Results (2 frames, one scrolling screen)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| Results summary | `lib/screens/results_screen.dart` | Screen, upper section | Saved confirmation, cost, bags, fertiliser required, nutrient coverage, first product breakdown with bag rounding. |
| Results continued | `lib/screens/results_screen.dart` | Continuation frame, lower section | DAP and MOP breakdown, explanation of the calculation, comparison cards, save and schedule, record, export, share and edit actions. The app bar is repeated for context. |

These two frames represent one long `ResultsScreen`. The split keeps each frame readable on the canvas; they are labelled as a continuation, not as a second route.

## Scheduling and records (9 frames)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| Schedule upcoming | `lib/screens/schedule_screen.dart` | Tab 1 | Reminder toggle and note, upcoming application cards with date block, product, quantity, stage, method, mark applied. |
| Schedule overdue | `lib/screens/schedule_screen.dart` | Tab 2 | Warning explanation, three overdue cards for the 10 October Urea, DAP and MOP entries, record or reschedule actions. |
| Schedule completed | `lib/screens/schedule_screen.dart` | Tab 3 | Completed application card, retention note, history link. |
| Record application | `lib/screens/record_application_screen.dart` | Pushed form | Plot, planned entry, product, quantity applied, date, method, notes, save. Also used in edit mode by `RecordApplicationEditorScreen` and `HistoryScreen`. |
| Calculation history | `lib/screens/calculation_history_screen.dart` | Pushed screen | Saved calculations with plot, crop, date, cost, products, open and repeat actions. |
| Application history | `lib/screens/more_screen.dart` (`HistoryScreen`) | Pushed screen | Applied records with product, plot, stage, quantity, date and edit. |
| Seasons and yield | `lib/screens/seasons_screen.dart` | Pushed screen | Spend and yield summary, yield chart by season, season cards with area, yield, price and notes, add season. |
| Add season | `lib/screens/seasons_screen.dart` (`SeasonFormScreen`) | Pushed form | Crop, season label, year, area, yield, unit price, cost, notes, save. |
| Report | `lib/screens/report_screen.dart` | Pushed screen | Report preview, farm and season selection, sections for plan, applications, spend and yield, share as PDF and share as text. |

The three schedule frames are tabs of one screen. Record application covers both the create and edit states; the seeded edit state uses the same layout with filled values.

## Settings and support (5 frames)

| Frame | Source | Type | What it shows |
| --- | --- | --- | --- |
| More | `lib/screens/more_screen.dart` | Tab screen | Account header, library links, record links, seasons, reminders, settings, help, sign out, delete account. |
| Settings | `lib/screens/settings_screen.dart` | Pushed screen | Preferred area and weight units, currency, reminders, local account, export data, privacy note, sign out, delete account. |
| Help | `lib/screens/settings_screen.dart` (`HelpScreen`) | Pushed screen | How the calculation works, units, rounding, data limitations, agronomy disclaimer, contact and licence notes. |
| Reminders | `lib/screens/notifications_screen.dart` | Pushed screen | In-app reminder explanation, device notification limitation, reminder toggle, per-entry reminder rows. The route is titled "Reminders" in the app. |
| Empty states | `lib/core/widgets` and screen-level empty states | State board | No calculations, nothing scheduled, no products, missing price warning, mixed currency information, nutrient shortfall card. |

## Coverage notes

- All routes reachable from `HomeShell` and `MoreScreen` are represented: dashboard, plots, plot detail, plot form, calculator, results, schedule, record application, both histories, seasons, season form, report, settings, help, reminders, both libraries and their forms.
- `RecordApplicationEditorScreen` is not a separate layout; it wraps `RecordApplicationScreen` with an existing record. The design documents the edit state through the filled form and the history row that opens it.
- Dialogs, bottom sheets, snackbars, keyboards and loading skeletons are transient Material states, not separate screens. They are listed for manual addition in `04-manual-refinement.md`.
- The Flutter build has no tablet-specific screen: the layout adapts in place. Only the 390 dp phone layout is drawn, and the wide navigation rail is documented on the design system and navigation pages.
- Every data value shown comes from the seeded demonstration farm and the app's calculation engine. No additional farm, crop, product or price was introduced.
