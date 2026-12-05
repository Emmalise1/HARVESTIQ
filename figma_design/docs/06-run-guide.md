# Run guide

This guide takes the plugin from this folder into a Figma file. It is the only step needed to create the editable design.

## Before you start

- Figma desktop app or a browser signed in to Figma. Desktop is recommended for local plugin development.
- Edit access to the file where the plugin will run. View-only and comment-only access will refuse page creation.
- The `figma_design/plugin` folder intact. `manifest.json` and `code.js` must stay together.
- Optional but strongly recommended: Manrope and Inter installed on the machine. Without them the plugin falls back to Inter and the Manrope headings will not match the app exactly.

No network access is requested. The plugin does not send data anywhere.

## Step 1: Prepare a Figma file

1. Open Figma.
2. Create a new design file: **File → New design file**, or open an existing draft you can edit.
3. Rename the file to something like `HARVESTIQ — design handoff`.
4. Do not start in a FigJam or Slides file. The plugin uses design pages and components, and is declared for `editorType: ["figma"]`.

## Step 2: Install the local plugin

1. Open the Figma main menu (the Figma logo, top left).
2. Go to **Plugins → Development → Import plugin from manifest…**
3. In the file picker, navigate to:
   `D:\flutter_projects\fertiliser_calculator\figma_design\plugin`
4. Select `manifest.json` and confirm.
5. The plugin appears under **Plugins → Development** as **HARVESTIQ Design Builder**.

If the **Development** submenu is missing, update the Figma desktop app. In a browser, local plugin import is available from the same menu but some organisations disable it; use the desktop app in that case.

## Step 3: Run the plugin

1. Open **Plugins → Development → HARVESTIQ Design Builder**.
2. Wait. The plugin creates five pages, 35 screen frames, component masters, local styles and the navigation diagram. This usually takes a few seconds; on a slow machine allow up to a minute.
3. A confirmation appears: `HARVESTIQ design built: 5 pages, 35 screen frames, components and styles.`
4. Save the file with **Ctrl/Cmd + S**.

The plugin switches the view to the cover page when it finishes. If the view does not move, select the page named **01 Cover and project overview** manually.

## Step 4: Check the output

Use this checklist before sharing the file:

- Five pages exist with these exact names:
  - `01 Cover and project overview`
  - `02 Design system`
  - `03 Application screens`
  - `04 Reusable components`
  - `05 Navigation and relationships`
- The cover page shows the HARVESTIQ wordmark, the project description and the page index.
- The design system page shows colour swatches, the type specimens, spacing bars, radius boxes, buttons, fields, chips, badges, cards, callouts, navigation, and the icon grid.
- The screens page contains 35 labelled frames, grouped under six section headings.
- The first screen is Splash; the last group contains More, Settings, Help, Reminders and Empty states.
- The components page shows chip, badge, button, field and card masters. Chips and badges inside the screens are instances: selecting one shows the master name in the right panel.
- The navigation page shows the flow diagram and the five navigation rules.
- The local styles panel lists styles under `HARVESTIQ/Colour`, `HARVESTIQ/Type` and `HARVESTIQ/Elevation`.
- Spot-check three frames: Dashboard (hero, metrics, quick actions), Results summary (dark summary card, coverage rows) and Schedule overdue (three cards for 10 October). Text must be editable and nothing should be clipped at the frame edge.

## Step 5: Replace photographs and refine

The generated file is structurally complete. Photos, prototype wiring and the remaining polish are listed in `04-manual-refinement.md`. At minimum, replace the photo placeholders before presenting the file as a visual design.

## Re-running the plugin

Running the plugin again:

- Deletes the five pages with the exact names above and recreates them.
- Deletes local paint, text and effect styles whose names begin with `HARVESTIQ/` and recreates them.
- Leaves the original `Page 1` and any pages you created yourself untouched.

Manual edits on the generated pages are lost. If you have started refining, duplicate the file or copy the page before re-running. A safe workflow is:

1. Run the plugin into a clean file.
2. Duplicate the file and name it `HARVESTIQ — working`.
3. Refine the duplicate.
4. Re-run only in a fresh file when the plugin source changes, then copy approved work across.

## Troubleshooting

| Symptom | Likely cause | Fix |
| --- | --- | --- |
| `Import plugin from manifest` is missing | Old Figma app or restricted organisation | Update Figma; use the desktop app; ask the workspace admin to allow development plugins. |
| `Manifest error: main not found` | `code.js` missing or moved | Keep `manifest.json` and `code.js` in the same folder. Rebuild `code.js` if needed. |
| `Plugin is not allowed to access this document` | View-only file or locked page | Duplicate the file or request edit access. |
| Plugin closes with `HARVESTIQ build failed: …` | A host API rejected a property or font | Read the message after the colon. Check that fonts are installed, then re-run. The message names the failing operation where possible. |
| `Cannot use unloaded font "Inter SemiBold"` | Figma names the face `Semi Bold`, or that face is unavailable | Use the current `code.js`: it loads both style spellings and only assigns fonts that loaded. Re-import or replace `code.js`, then run again. If it persists, install Inter and restart Figma. |
| `in set_currentPage: Cannot call with documentAccess: dynamic-page` | Old code still uses the synchronous `figma.currentPage` setter | Use the current `code.js`, which calls `await figma.setCurrentPageAsync(page)`. Re-import or replace `code.js`, then run again. |
| Text appears in Inter instead of Manrope | Manrope not installed or missing ExtraBold | Install the full Manrope family, then re-run to rebuild the text styles. |
| Text overflows a card or button | Font metrics differ from the design, or a manual edit changed a width | Install the intended fonts first. Adjust the affected auto-layout frame; do not scale the text. |
| Colours look duplicated in the styles panel | A previous partial run left styles | Delete styles beginning with `HARVESTIQ/` manually, then re-run. |
| The plugin seems to hang | Very large existing file or slow machine | Wait up to a minute. If nothing happens, close the plugin, save, reload Figma, and run into a new file. |
| Pages are created but empty | An error occurred after page creation | Check the plugin's error message; re-running removes the empty generated pages first. |
| The original page is gone | The file previously had only the generated page | The plugin refuses to delete the last page, but always keep a backup or fresh file. |
| Icons are missing or boxes appear | SVG import failed for a specific icon | Re-run; if it persists, note the frame name and replace that icon with a Figma vector. |
| Images are grey gradients | Expected: photos are placeholders | Replace them using the mapping in `04-manual-refinement.md`. |

## Rebuilding code.js after source changes

From `figma_design/plugin` on any shell with Node installed:

```bash
cat src/00-core.js src/10-components.js src/20-screens-a.js src/21-screens-b.js src/30-pages.js > code.js
node --check code.js
```

Then run the plugin again. There is no build tool, bundler or dependency to install; `code.js` is plain concatenated JavaScript using the Figma plugin API.

## Removing the plugin

- **Plugins → Development → Manage plugins…**, then remove **HARVESTIQ Design Builder**.
- The generated pages and styles remain in the file until you delete them.

## What this guide does not claim

This guide has not been executed in Figma by the author of the plugin, because Figma was not available in the build environment. The JavaScript has been syntax-checked and executed against a mock of the plugin API, including a horizontal overflow check, but the first real run is the true integration test. If a host-specific error appears, the troubleshooting table covers the common cases; report the exact message rather than assuming the file was generated.
