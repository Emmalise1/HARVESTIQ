# Manual refinement list

The generated file is structurally complete and editable, but a designer should still do the work below before calling it a final design source. Items are ordered by impact.

## 1. Replace the photo placeholders

Every photograph is an editable gradient frame with a label such as `assets/images/field.jpg`. The plugin cannot embed the bundled JPEGs.

For each placeholder:

1. Select the frame named `Photo/<asset name>`.
2. Use **Fill → Image** and choose the matching file from `assets/images`.
3. Set the fill mode to **Fill** and adjust the focal point for the crop.
4. Delete the label layer named `Photo label` and the small gradient overlay if the photo is bright enough for white text.
5. Keep the rounded clipping and the original frame size.

Asset mapping used in the screens:

| Placeholder | File | Typical use |
| --- | --- | --- |
| Field | `assets/images/field.jpg` | Onboarding 1, dashboard hero |
| Soil | `assets/images/soil.jpg` | Onboarding 2, soil step |
| Farmer | `assets/images/farmer.jpg` | Onboarding 3 |
| Maize | `assets/images/maize.jpg` | Kibuye hill plot, maize crop |
| Beans | `assets/images/beans.jpg` | Muyanza bean plot, bean crop |
| Potatoes | `assets/images/potatoes.jpg` | Crop library |
| Tomatoes | `assets/images/tomatoes.jpg` | Home vegetable garden, tomato crop |
| Rice | `assets/images/rice.jpg` | Crop library |
| Vegetables | `assets/images/vegetables.jpg` | Crop library, season report |

Preserve the credits in `assets/images/CREDITS.txt` wherever the photos are published. The licences require attribution and share-alike for the CC BY-SA files.

## 2. Install and verify the fonts

- Install Manrope (ExtraBold, Bold, SemiBold, Regular) and Inter (Regular, Medium, SemiBold, Bold) on the machine running Figma.
- Re-run the plugin after installing. If fonts were missing on the first run, those text nodes fell back to Inter and the local text styles were built with the fallback.
- Resize any headline that now wraps differently. The most sensitive frames are the cover title, dashboard hero, results summary metrics and season cards.
- Check that the Manrope ExtraBold weight is genuinely available; a family installed with only Regular and Bold will silently fall back for 800 weight text.

## 3. Promote composite patterns to components

The following repeated patterns are drawn as live frames. Convert them to component sets once the layout is approved:

| Pattern | Where it repeats | Suggested variants |
| --- | --- | --- |
| Bottom navigation | Every shell screen | Home, Plots, Schedule, More selected; calculate idle and pressed |
| App bar | Most pushed screens | Title only; title with one action; close instead of back |
| Section header | Dashboard, plot detail, results, seasons | No action; text action; icon action |
| Metric card | Dashboard, seasons, report | Light; dark strip; accent colours |
| Schedule card | All three schedule tabs | Upcoming; overdue; completed; with reminder |
| Plot card | My plots, dashboard | Maize; beans; vegetable; empty |
| Product row | Results, fertiliser library, calculator | Normal; low stock; missing price; selected |
| Callout | Throughout | Info; warning; success; error |
| Empty state | Several screens | With action; without action; compact |
| Photo placeholder | Throughout | Square; wide; hero |

After promoting, replace the frames in the screens with instances. Do not create variants that the app does not implement; the states above exist in the Flutter code.

## 4. Add the transient states that are not separate screens

The following Material states exist in the app but are not drawn as screens. Add them as overlays or a separate states page if the file will be used for developer handoff:

- Delete plot confirmation dialog
- Delete product, crop, season and account confirmations
- Sign-out confirmation
- Share sheet (platform-owned, usually not drawn)
- Snackbars for save, update, delete, export and validation
- Loading buttons while saving
- Inline form errors beyond the single email example
- Keyboard-open layout for sign in, plot form, product form and record application
- Date picker dialogs for application date and season dates
- Filter and sort sheets, if the implementation uses them
- Permission-denied or storage-failure errors

## 5. Wire the prototype

The navigation page is a map, not a prototype. If interactivity is required:

- Splash → Onboarding → Sign in → Dashboard
- Sign in ↔ Create account
- Dashboard → Calculator → Results → Schedule
- Plot card → Plot detail → tabs
- Schedule card → Record application
- More → each destination
- Back arrows on every pushed frame

Use **Prototype → Interactions**, and set the frame starting point to Splash. Avoid dead ends: every pushed frame needs a back interaction, and every empty state needs its action wired.

## 6. Correct the charts and numeric presentation

- The yield and spending charts are approximations built from frames and rectangles. Replace the bar heights with the real series used by the app, or insert a chart plugin and keep the same colours and labels.
- Verify the rounding shown on results: bag counts, purchased weight and leftover quantities must match the engine output exactly. The current values come from the seeded run: Urea 104.91 kg required, 3 bags, DAP 65.22 kg required, 2 bags, MOP 33.33 kg required, 1 bag, 203.47 kg total required, 300 kg purchased, RWF 246,000.
- Check the per-hectare figures and alternative totals after any change to prices or bag weights.
- Confirm that currency formatting in the design matches `Formatters.money` for RWF: no decimals, grouped thousands, prefix `RWF`.

## 7. Review the layout at text scale

The app supports a text scale setting. Test the design at 1.2× and 1.3×:

- Dashboard hero and greeting row
- Metric cards with two-line captions
- Results summary metric strip
- Calculator progress labels
- Bottom navigation labels
- Schedule card date block

At larger scales, cards should grow vertically rather than truncate. The frames use auto layout, so most will grow; check fixed-width rows such as the coverage rows and the bottom navigation.

## 8. Add the missing responsive frames

Only the 390 dp phone layout is drawn. Add a 900 dp and a 1280 dp frame for the shell, showing:

- Navigation rail with labels and the trailing calculate button
- Two or three column content where the app already uses wrap layouts
- Wider plot detail and results layouts

Do not redesign the app for tablet; the Flutter code only switches the shell and lets content expand.

## 9. Accessibility and contrast

- Check secondary text `#6B7A70` on ivory `#F8F6EF` against WCAG AA for small text.
- Check white text on terracotta `#C87955` for badges and warnings.
- Confirm that chart colours are distinguishable without colour vision.
- Add focus and pressed states only if the file is used for keyboard or web review; the production target is touch.
- Do not rely on colour alone for schedule state: the cards include text badges.
- Keep the 44 dp minimum tap target when adjusting icons.

## 10. Localisation and content

- The app includes English and Kinyarwanda strings. The design shows English only.
- If a Kinyarwanda handoff is needed, duplicate the screens page and replace text using `lib/core/l10n/strings.dart`. Do not retype translations.
- Check long plot, crop and product names for truncation. The seeded names are short; real names may not be.
- Keep the demonstration-data badges and the agronomy disclaimer. They are part of the product's honesty requirement, not decoration.
- Do not replace the HARVESTIQ name or seedling mark with a generic brand.

## 11. File hygiene

- Rename or delete the original empty page left by Figma.
- Check that all five generated pages have the intended order and thumbnails.
- Confirm that the local styles are published under the `HARVESTIQ/` prefix and that no duplicate styles remain from repeated runs.
- Move the component masters to a clean library frame if the team prefers top-level assets; nested masters currently live inside the component page sections.
- Add a file cover thumbnail and a short description in Figma's file settings.
- Lock the cover page before sharing to prevent accidental edits.
- If the file will be handed to developers, enable **Dev Mode** and add annotations for spacing, tokens and component names.

## 12. Honest limitations to disclose

Keep these statements in any handoff message:

- The file was reconstructed from source code, not exported from a running build.
- Photographs are placeholders until step 1 is completed.
- The plugin has not been executed in Figma by the person who wrote it; the first run is the real integration test.
- Charts are visual approximations, not data exports.
- Prototype wiring and transient states are not included.
- The design shows demonstration data from the seeded farm, not a real customer.
