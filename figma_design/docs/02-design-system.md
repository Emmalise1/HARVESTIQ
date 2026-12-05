# Design system

Everything on page **02 Design system** is drawn with the same primitives used by the screens. Values are taken from `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart` and the shared widgets in `lib/core/widgets`.

## Layout metrics

| Item | Value |
| --- | --- |
| Phone frame | 390 × 844 dp (Android reference) |
| Status bar | 30 dp |
| App bar | 56 dp, 16 dp horizontal padding |
| Page padding | 16 dp |
| Content width | 358 dp (326 dp inside a standard card) |
| Bottom navigation | 72 dp plus a 1 dp top divider |
| Bottom navigation items | 4 destinations plus a central calculate action |
| Minimum tap target | 44 × 44 dp |
| Wide layout | Navigation rail at 900 dp and above; content uses the remaining width |

Long screens are drawn at full content height instead of 844 dp so the whole state is inspectable. The frame width, status bar, app bar and navigation heights match the app.

## Colour

All values are published as local paint styles named `HARVESTIQ/Colour/<name>`.

### Primary and supporting

| Token | Hex | Style name | Use |
| --- | --- | --- | --- |
| Forest | `#153D2E` | Forest | Primary actions, headings, dark surfaces |
| Midnight | `#102B23` | Midnight | Splash gradient, deepest surface |
| Leaf | `#2F7D4A` | Leaf | Success, active accents, links |
| Leaf dark | `#256639` | Leaf dark | Pressed leaf, emphasis |
| Lime | `#B9D96B` | Lime | Single most valuable action, highlight |
| Lime soft | `#E6F0CB` | Lime soft | Success badge background, icon surfaces |
| Sage | `#DCE7D7` | Sage | Quiet tags, decorative fills |
| Terracotta | `#C87955` | Terracotta | Demonstration data, soil accents |
| Terracotta soft | `#F3E2D8` | Terracotta soft | Demonstration badge background |

### Neutrals

| Token | Hex | Style name | Use |
| --- | --- | --- | --- |
| Ivory | `#F8F6EF` | Ivory | Screen background |
| Cream | `#F1EEE4` | Cream | Secondary cards, quiet surfaces |
| White | `#FFFFFF` | White | Cards, fields, sheets |
| Charcoal | `#252D28` | Charcoal | Primary text |
| Secondary | `#6B7A70` | Secondary text | Supporting text, captions |
| Tertiary | `#8C9A91` | Tertiary text | Placeholders, disabled labels |
| Divider | `#E5E1D5` | Divider | Card borders, separators |
| Border | `#DCD7C8` | Border | Input borders, outlined controls |

### Semantic

| Token | Hex | Style name | Use |
| --- | --- | --- | --- |
| Warning | `#B77A10` | Warning | Overdue, incomplete price, caution |
| Warning soft | `#F7EBD2` | Warning soft | Warning card and callout background |
| Danger | `#B4432F` | Danger | Destructive actions, validation errors |
| Danger soft | `#F6E1DB` | Danger soft | Error backgrounds |
| Info | `#3A6186` | Info | Informational callouts, notes |
| Info soft | `#DFE9F3` | Info soft | Info background |
| Shadow | `#14153D2E` (8 percent forest) | not published | Card and hero elevation |

Each swatch on the design system page has the style applied, so editing the style updates every use.

## Typography

Manrope is used for headings and numeric emphasis. Inter is used for body copy, labels and controls. Sizes, line heights and tracking come from the Flutter text theme.

| Style | Family | Weight | Size | Line height | Tracking |
| --- | --- | --- | --- | --- | --- |
| Display / 44 | Manrope | 800 | 44 | 105% | -1.2 |
| Display / 36 | Manrope | 800 | 36 | 108% | -0.8 |
| Headline / 30 | Manrope | 700 | 30 | 115% | -0.5 |
| Headline / 26 | Manrope | 700 | 26 | 120% | -0.4 |
| Headline / 22 | Manrope | 700 | 22 | 125% | -0.2 |
| Title / 19 | Manrope | 700 | 19 | 130% | 0 |
| Title / 16 | Manrope | 700 | 16 | 135% | 0 |
| Title / 14 | Manrope | 700 | 14 | 135% | 0 |
| Body / 16 | Inter | 400 | 16 | 155% | 0 |
| Body / 14 | Inter | 400 | 14 | 150% | 0 |
| Body / 12.5 | Inter | 400 | 12.5 | 145% | 0 |
| Label / 15 | Inter | 600 | 15 | 130% | 0 |
| Label / 13 | Inter | 600 | 13 | 130% | 0 |
| Label / 11.5 | Inter | 600 | 11.5 | 130% | 0 |

Published as local text styles named `HARVESTIQ/Type/<style>`. The plugin loads Manrope weights ExtraBold, Bold, SemiBold and Regular and Inter Regular, Medium, SemiBold and Bold. If a family or weight is unavailable, that node falls back to the matching Inter weight.

## Spacing

The app uses an eight point rhythm with four point increments:

`4 · 8 · 12 · 16 · 24 · 32 · 48`

Common relationships:

- Icon to label: 8 dp
- Label to field: 8 dp
- Between fields: 12 dp
- Card inner padding: 16 to 24 dp
- Between cards: 12 to 16 dp
- Section spacing: 24 to 32 dp
- Screen top and bottom breathing room: 16 to 32 dp

## Radius

| Token | Value | Use |
| --- | --- | --- |
| Small | 8 dp | Badges |
| Medium | 14 dp | Inputs, buttons, small surfaces |
| Large | 20 dp | Cards, sheets, panels |
| Extra large | 28 dp | Hero cards, brand panel |
| Pill | 999 dp | Chips, progress dots, circular icon surfaces |

## Elevation

- Card: `0 6 18 rgba(21, 61, 46, 0.08)`, published as `HARVESTIQ/Elevation/Card`.
- Raised or hero: `0 10 26 rgba(21, 61, 46, 0.12)`.
- Most cards use a 1 dp divider border instead of a shadow, matching `AppCard` in the Flutter build. Shadows appear only on the primary hero and floating elements.

## Components

The masters live on page **04 Reusable components**. Chips, badges and buttons are instanced throughout the screens; editing a master updates every instance.

| Component | Variants | Notes |
| --- | --- | --- |
| Button | Primary, Secondary, Lime, Destructive | 54 dp height, 14 dp radius, 24 dp horizontal padding, 8 dp gap, 20 dp icon, 15 dp Manrope label. |
| Chip | Default, Selected | 8/14 dp padding, pill radius, 13 dp Inter Semibold label. Selected is forest with white text. |
| Badge | Success, Demonstration, Neutral, Warning, Danger, Info, Forest | 4/8 dp padding, 8 dp radius, 11.5 dp bold label. |
| Field / Default | One state plus drawn focus, error and read-only examples | 15/16 dp padding, 14 dp radius, 16 dp value text, 13 dp label above. |
| Card / Standard | One master plus metric and hero examples | 20 dp radius, divider border, 16 dp padding, vertical auto layout. |

Composite patterns are built as live frames rather than masters:

- App bar with title and optional trailing action
- Bottom navigation with four destinations and the central calculate action
- Wide navigation rail
- Schedule tabs
- Section header with an action pill
- Metric card and dark metric strip
- Callout (info, warning, success, error)
- Empty state with icon, title, body and optional action
- Product row, plot card, schedule card, season card
- Photo placeholder with asset path
- Status bar

Promoting these to components is listed in the manual refinement guide. The screens use them consistently, so promotion is a mechanical step once the layout is approved.

## Interaction states

The design covers:

- Default, selected and disabled chips
- Default, focus, error and read-only fields
- Primary, secondary, lime and destructive buttons; disabled is documented at 45 percent opacity
- Reminder switch on and off
- Badge tones for success, warning, danger, info, neutral, demonstration and forest
- Empty states and warning callouts
- Loading state on the splash screen

Hover, pressed and focus-visible states are not drawn because the production target is touch. Material ripples are not reproduced. Add them only if the Figma file is used for an interactive prototype.

## Icons

Fifty interface icons are drawn as editable SVG paths on the component page: back, forward, chevron, down, up, check, plus, close, search, calendar, bell, bell off, sliders, grid, calculate, event, menu, leaf, grain, bag, chart, history, edit, share, pdf, warning, info, trash, archive, sort, location, ruler, task, home, clock, cloud, phone, sync, logout, sparkle, eye, eye off, test, arrow up, drop, flask, shield, mail, lock and user.

Default size is 24 dp with 1.8 dp stroke and round caps. Interface icons use forest, leaf, secondary or the relevant semantic colour. The Flutter build uses Material Icons; the Figma set is a matching custom stroke set rather than a copy of the Material font, so the two are visually equivalent but not identical files.

## Charts

The yield and spend charts are editable frame and rectangle compositions, not images. They approximate the app's bar chart layout and labels. Replace the bars with real values or use a chart plugin before presenting the file as a data-accurate visualisation; the values labelled on the charts are the seeded demonstration values.

## Accessibility notes

- Body text is 12.5 dp or larger in the design; the smallest labels are 10 dp and are used only for compact navigation and chart labels.
- Primary text uses charcoal on ivory or white, and white on forest and midnight.
- Secondary text on ivory is the lowest contrast combination in the system; check it against WCAG AA before production changes.
- The design does not prove contrast compliance in the Flutter build. Run a contrast audit on the implementation, not on this reconstruction.
- Tap targets in the app are 44 dp or larger; some decorative icons in the design are smaller but are not interactive.
- Do not encode status by colour alone: badges carry text, and schedule entries carry a date and state label.
