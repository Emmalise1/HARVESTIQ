# Navigation map

The navigation model is a four destination shell with a central calculate action. All other screens are pushed on top of the shell. The Figma diagram on page **05 Navigation and relationships** draws the same relationships.

## Entry flow

```
Launch
  |
  v
Splash (waits for shared preferences, then 1.7 s)
  |
  +-- signed in user --------> HomeShell
  |
  +-- onboarding seen -------> Sign in / Create account
  |
  +-- first run -------------> Onboarding (3 pages)
                                  |
                                  v
                              Sign in / Create account
                                  |
                                  v
                              HomeShell
```

- `SplashScreen` replaces itself with `pushReplacement` and a 520 ms fade, so back never returns to the splash.
- Onboarding completes with `pushReplacement` to `AuthScreen`.
- Sign in / Create account completes with `pushReplacement` to `HomeShell`.
- Guest access on the auth screen enters the shell without a signed-in account, using the seeded demonstration data.

## Shell

### Bottom bar (below 900 dp)

| Position | Destination | Contents |
| --- | --- | --- |
| 1 | Home | Dashboard |
| 2 | My Plots | Plot list |
| Centre | Calculate | Pushes the five step calculator |
| 4 | Schedule | Application schedule with three tabs |
| 5 | More | Libraries, records, seasons, reminders, settings, help |

The bar is white with a 1 dp divider, 72 dp high plus the system safe area. The centre action is a 46 dp lime tile with a calculator icon and label. Selection uses forest for the icon and label; unselected items use secondary.

### Navigation rail (900 dp and above)

The same four destinations become a `NavigationRail` with labels. The calculate action moves to a forest `FilledButton` in the rail's trailing slot. The content area takes the remaining width. No separate tablet screen exists; the same screen widgets lay themselves out in the remaining space.

## Screen relationships

### Dashboard

| Action | Destination |
| --- | --- |
| Hero calculate button | Calculator |
| Add plot / empty plot action | Plot form |
| Plot card | Plot detail |
| Upcoming application | Schedule |
| Quick action: new calculation | Calculator |
| Quick action: add plot | Plot form |
| Quick action: record application | Record application |
| Quick action: view schedule | Schedule |
| Quick action: add product | Fertiliser form |
| Quick action: seasonal reports | Seasons |
| Recent calculation | Results |
| Settings icon | Settings |
| Notification icon | Schedule tab (selects the third tab, not the reminders list) |

### My Plots

| Action | Destination |
| --- | --- |
| Add plot, empty state, edit | Plot form |
| Plot card | Plot detail |

### Plot detail

Four tabs: **Details**, **Fertiliser plans**, **Applications**, **Seasons**.

| Action | Destination |
| --- | --- |
| Edit plot | Plot form with the plot id |
| Calculate for this plot | Calculator with the plot preselected |
| Record application | Record application with the plot preselected |
| Saved calculation | Results |
| Seasons tab action | Seasons |
| Delete plot | Confirmation dialog, then pop |

### Calculator

Five internal pages with a shared progress indicator:

1. Select plot
2. Soil test values
3. Nutrient targets
4. Products
5. Review

Back moves one step. Closing the calculator returns to the shell. Calculate pushes `ResultsScreen` on top of the wizard, so back from results returns to the review step with the inputs still present.

### Results

| Action | Destination |
| --- | --- |
| Save calculation | Stays on results, writes the plan and schedule, shows a confirmation |
| View schedule | Schedule |
| Record an application | Record application |
| Edit inputs | Calculator with the saved inputs |
| Share results / export report | Platform share sheet with text or PDF |
| Use an alternative | Recalculates the comparison and updates the plan in place |

### Schedule

Three tabs: **Upcoming**, **Overdue (count)**, **Completed**.

| Action | Destination |
| --- | --- |
| Entry card / mark applied | Record application with the planned entry |
| Reminder switch | Toggles reminders for the entry |
| Recorded application | Stays in completed state and appears in application history |
| Empty state action | Calculator |

### More

| Group | Destination |
| --- | --- |
| Libraries | Fertiliser library, Crop library |
| Records | Application history, Calculation history |
| Seasons | Seasons and yield |
| Reminders | Reminders |
| Settings | Settings |
| Help | Help |
| Account | Sign out returns to auth; delete account confirms, clears local data and returns to auth |

### Libraries

| Action | Destination |
| --- | --- |
| Add | Crop form or Fertiliser form |
| Card / edit | Same form with an id |
| Save | Pops back to the library |
| Delete | Confirmation dialog, then back to the library |

### Records and seasons

- Application history opens `RecordApplicationEditorScreen`, which renders `RecordApplicationScreen` with an existing record. Saving updates the record and pops.
- Calculation history opens the saved results, or repeats the calculation with its inputs.
- Seasons opens the season form for add or edit.
- Report is opened from seasons or results and can share a PDF or plain text summary.

## Back behaviour

- Pushed screens use the standard back arrow and Android back gesture; they return to the screen that pushed them.
- The five calculator steps are internal state, not routes. Back moves one step and closing the calculator pops the whole flow.
- Results is pushed on top of the calculator. Back from results returns to the review step; closing the calculator then returns to the shell or the screen that opened it.
- Recording an application and choosing Close uses `pushAndRemoveUntil` to HomeShell, clearing the record flow from the stack.
- Signing out and deleting the account return to the auth screen with the session cleared.
- The bottom bar tabs do not stack: switching tabs replaces the visible tab body inside an `IndexedStack`, preserving each tab's scroll position.

## Diagram conventions

On page **05**:

- Dark entry nodes: splash, onboarding, auth.
- Forest nodes: shell destinations and the calculator.
- Outlined nodes: pushed detail, form and record screens.
- Arrows show the primary route from one screen to another. Lines are drawn beneath the nodes so they appear to meet the frame edges.
- The diagram is a relationship map, not a prototype. It has no interactive connections.

## Coverage check

Every screen pushed from the shell is represented in the design:

- From Home: calculator, results, plot form, plot detail, record application, schedule, fertiliser form, seasons, settings, calculation history, reminders.
- From My Plots: plot form, plot detail, calculator, record application, seasons.
- From Schedule: record application, calculator.
- From More: both libraries, both forms, application history, calculation history, seasons, season form, report, reminders, settings, help, auth.
- From Results: schedule, record application, report, calculator (edit inputs), alternatives in place.

No implemented screen is unreachable in the app, and no route shown in Figma is absent from the app.
