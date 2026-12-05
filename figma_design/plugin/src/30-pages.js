const PAGES = [
  "01 Cover and project overview",
  "02 Design system",
  "03 Application screens",
  "04 Reusable components",
  "05 Navigation and relationships",
];

let PAINT_STYLES = {};
let TEXT_STYLES = [];

async function activatePage(page) {
  if (typeof figma.setCurrentPageAsync === "function") {
    await figma.setCurrentPageAsync(page);
  } else {
    figma.currentPage = page;
  }
  if (typeof page.loadAsync === "function") {
    try {
      await page.loadAsync();
    } catch (error) {}
  }
  page.backgrounds = [paint("#EDEBE3")];
}

async function preparePages() {
  const previous = [...figma.root.children].filter((page) => PAGES.includes(page.name));
  const map = {};
  for (const name of PAGES) {
    const page = figma.createPage();
    page.name = name;
    map[name.slice(0, 2)] = page;
  }
  const pages = {
    cover: map["01"],
    designSystem: map["02"],
    screens: map["03"],
    components: map["04"],
    navigation: map["05"],
  };
  // Switch away from any page that is about to be removed.
  await activatePage(pages.cover);
  for (const page of previous) {
    if (figma.root.children.length > 1) page.remove();
  }
  return pages;
}

function removeExistingStyles() {
  try {
    for (const style of figma.getLocalPaintStyles()) {
      if (style.name.indexOf("HARVESTIQ/") === 0) style.remove();
    }
    for (const style of figma.getLocalTextStyles()) {
      if (style.name.indexOf("HARVESTIQ/") === 0) style.remove();
    }
    for (const style of figma.getLocalEffectStyles()) {
      if (style.name.indexOf("HARVESTIQ/") === 0) style.remove();
    }
  } catch (error) {}
}

function createStyles() {
  const colors = [
    ["Forest", C.forest],
    ["Midnight", C.midnight],
    ["Leaf", C.leaf],
    ["Leaf dark", C.leafDark],
    ["Lime", C.lime],
    ["Lime soft", C.limeSoft],
    ["Ivory", C.ivory],
    ["Cream", C.cream],
    ["Sage", C.sage],
    ["Charcoal", C.charcoal],
    ["Secondary text", C.secondary],
    ["Tertiary text", C.tertiary],
    ["Divider", C.divider],
    ["Border", C.border],
    ["Terracotta", C.terracotta],
    ["Terracotta soft", C.terracottaSoft],
    ["Warning", C.warning],
    ["Warning soft", C.warningSoft],
    ["Danger", C.danger],
    ["Danger soft", C.dangerSoft],
    ["Info", C.info],
    ["Info soft", C.infoSoft],
    ["White", C.white],
  ];
  for (const [name, hex] of colors) {
    const style = figma.createPaintStyle();
    style.name = "HARVESTIQ/Colour/" + name;
    style.paints = [paint(hex)];
    PAINT_STYLES[name] = style;
  }

  const types = [
    ["Display / 44", "heading", 44, 800, 105, -1.2, "Every plot has potential."],
    ["Display / 36", "heading", 36, 800, 108, -0.8, "HARVESTIQ design system"],
    ["Headline / 30", "heading", 30, 700, 115, -0.5, "Fertiliser planning"],
    ["Headline / 26", "heading", 26, 700, 120, -0.4, "Know what your plot needs"],
    ["Headline / 22", "heading", 22, 700, 125, -0.2, "Kibuye hill plot"],
    ["Title / 19", "heading", 19, 700, 130, 0, "Upcoming applications"],
    ["Title / 16", "heading", 16, 700, 135, 0, "Registered plots"],
    ["Title / 14", "heading", 14, 700, 135, 0, "Urea 46-0-0"],
    ["Body / 16", "body", 16, 400, 155, 0, "Plan your nutrients, manage your costs, and give every season a smarter start."],
    ["Body / 14", "body", 14, 400, 150, 0, "Only the products you select are used in the plan."],
    ["Body / 12.5", "body", 12.5, 400, 145, 0, "Prices and targets are kept with the calculation."],
    ["Label / 15", "body", 15, 600, 130, 0, "Calculate fertiliser"],
    ["Label / 13", "body", 13, 600, 130, 0, "Hectares"],
    ["Label / 11.5", "body", 11.5, 600, 130, 0, "DEMONSTRATION DATA"],
  ];
  for (const [name, kind, size, weight, lineHeight, tracking, sample] of types) {
    const style = figma.createTextStyle();
    style.name = "HARVESTIQ/Type/" + name;
    style.fontName = fontName(kind, weight);
    style.fontSize = size;
    style.lineHeight = { unit: "PERCENT", value: lineHeight };
    style.letterSpacing = { unit: "PIXELS", value: tracking };
    TEXT_STYLES.push({ name, sample, style, kind, weight, size, lineHeight, tracking });
  }

  const effect = figma.createEffectStyle();
  effect.name = "HARVESTIQ/Elevation/Card";
  effect.effects = [shadow(C.forest, 0.08, 18, 6)];
}

function dsSection(title, caption, children) {
  return frame({
    name: "Section/" + title,
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 32,
    gap: 20,
    children: [
      col(
        [
          txt(title, { kind: "heading", weight: 700, size: 22, color: C.charcoal }),
          caption
            ? txt(caption, { size: 13, color: C.secondary, width: 1040, lineHeight: 145 })
            : frame({ width: 1, height: 1 }),
        ],
        { gap: 4 }
      ),
      ...children,
    ],
  });
}

function colorChip(name, note) {
  const swatch = frame({
    width: 152,
    height: 84,
    fill: note,
    radius: RADIUS.md,
    stroke: C.border,
    name: "Swatch/" + name,
  });
  if (PAINT_STYLES[name]) {
    try {
      swatch.fillStyleId = PAINT_STYLES[name].id;
    } catch (error) {}
  }
  return col(
    [
      swatch,
      spacer(SPACE.sm),
      txt(name, { size: 13, weight: 600, color: C.charcoal }),
      txt(note.toUpperCase(), { size: 11.5, color: C.secondary }),
    ],
    { width: 152, gap: 0 }
  );
}

function buildCover(page) {
  const board = frame({
    name: "Cover and overview",
    width: 1240,
    fill: C.ivory,
    padding: 64,
    gap: 0,
    children: [
      row(
        [
          brandLockup(40),
          spacer(1, 1),
          txt("DESIGN HANDOFF  ·  2026", {
            size: 11.5,
            weight: 600,
            color: C.secondary,
            letterSpacing: 1.6,
          }),
        ],
        { width: 1112, justify: "SPACE_BETWEEN", align: "CENTER" }
      ),
      spacer(64),
      txt("HARVESTIQ", {
        kind: "heading",
        weight: 800,
        size: 72,
        color: C.forest,
        letterSpacing: -2,
        name: "Cover title",
      }),
      spacer(SPACE.sm),
      heading("Fertiliser planning for smallholder plots", 30, {
        weight: 700,
        color: C.charcoal,
        width: 900,
        lineHeight: 120,
      }),
      spacer(SPACE.lg),
      txt("A complete, editable Figma reconstruction of the existing Flutter application: 35 screen frames covering 24 implemented screens, a documented design system, reusable components and the navigation model.", {
        size: 16,
        color: C.secondary,
        width: 840,
        lineHeight: 160,
      }),
      spacer(40),
      row(
        [
          coverMeta("PLATFORM", "Android · Flutter"),
          coverMeta("FRAME", "390 × 844 dp"),
          coverMeta("SOURCE", "Live Dart codebase"),
          coverMeta("FRAMES", "35 states"),
        ],
        { width: 1112, gap: 16 }
      ),
      spacer(56),
      frame({ width: 1112, height: 1, fill: C.divider }),
      spacer(40),
      row(
        [
          col(
            [
              txt("PROJECT DESCRIPTION", {
                size: 11.5,
                weight: 700,
                color: C.leaf,
                letterSpacing: 1.4,
              }),
              spacer(SPACE.md),
              txt("HARVESTIQ helps smallholder farmers plan fertiliser for every plot. It converts plot area to hectares, multiplies crop nutrient targets by that area, blends the products in the farmer's library, rounds purchases to whole bags and estimates cost. Saved plans become growth-stage schedules, applications are recorded against the plan, and seasons are reviewed with spending and yield charts.", {
                size: 14,
                color: C.charcoal,
                width: 520,
                lineHeight: 160,
              }),
            ],
            { width: 520, gap: 0 }
          ),
          spacer(1, 72),
          col(
            [
              txt("DESIGN OVERVIEW", {
                size: 11.5,
                weight: 700,
                color: C.leaf,
                letterSpacing: 1.4,
              }),
              spacer(SPACE.md),
              txt("The interface uses a calm agricultural identity: deep forest and midnight surfaces, lime actions, ivory and cream backgrounds, Manrope headings and Inter body text. Cards carry the data, while the calculation sequence uses one decision per step so the reasoning stays visible.", {
                size: 14,
                color: C.charcoal,
                width: 520,
                lineHeight: 160,
              }),
            ],
            { width: 520, gap: 0 }
          ),
        ],
        { width: 1112, gap: 0 }
      ),
      spacer(56),
      frame({
        name: "Brand identity",
        width: 1112,
        fill: C.forest,
        radius: RADIUS.xl,
        padding: 40,
        gap: 0,
        children: [
          row(
            [
              brandLockup(64, { wordColor: C.white, iqColor: C.lime }),
              spacer(1, 1),
              txt("IDENTITY", {
                size: 11.5,
                weight: 700,
                color: C.lime,
                letterSpacing: 2,
              }),
            ],
            { width: 1032, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.xl),
          txt("Grow smarter. Feed your soil. Harvest more.", {
            kind: "heading",
            weight: 700,
            size: 26,
            color: C.white,
          }),
          spacer(SPACE.sm),
          txt("The seedling mark combines a lime stem and two leaves on a forest tile. HARVEST is charcoal on light surfaces and white on dark surfaces, with IQ always carrying the leaf green or lime accent.", {
            size: 14,
            color: C.white,
            width: 640,
            lineHeight: 160,
          }),
          spacer(SPACE.xl),
          row(
            [
              paletteChip("Forest", C.forest),
              paletteChip("Leaf", C.leaf),
              paletteChip("Lime", C.lime),
              paletteChip("Ivory", C.ivory),
              paletteChip("Sage", C.sage),
              paletteChip("Terracotta", C.terracotta),
            ],
            { width: 1032, gap: 12 }
          ),
        ],
      }),
      spacer(56),
      heading("Inside this file", 22, { weight: 700 }),
      spacer(SPACE.lg),
      coverIndex("01", "Cover and project overview", "Brand, scope, frame conventions and the contents of the handoff."),
      coverIndex("02", "Design system", "Colour styles, type styles, spacing, radius, buttons, fields, cards, navigation and icons."),
      coverIndex("03", "Application screens", "All implemented screens and interface states, grouped by task."),
      coverIndex("04", "Reusable components", "Main components with names, variants and usage notes."),
      coverIndex("05", "Navigation and relationships", "How the screens connect, including tabs, detail pushes and library access."),
      spacer(48),
      callout("Scope note: this file was reconstructed from the Flutter source, not from exported screenshots. All text, shapes and frames are editable. Product photographs are represented by gradient placeholders because the plugin cannot embed the bundled JPEG assets; replace them with the files in assets/images during manual refinement. No screen, feature or data value was invented beyond the seeded demonstration farm.", "info", { width: 1112 }),
      spacer(24),
      row(
        [
          txt("HARVESTIQ · design handoff reconstructed from the existing application", {
            size: 11.5,
            color: C.secondary,
          }),
          spacer(1, 1),
          txt("Frame 390 × 844 dp", { size: 11.5, color: C.secondary }),
        ],
        { width: 1112, justify: "SPACE_BETWEEN" }
      ),
    ],
  });  page.appendChild(board);
  board.x = 0;
  board.y = 0;
  return board;
}




function coverMeta(label, value) {
  return col(
    [
      txt(label, { size: 10.5, weight: 700, color: C.secondary, letterSpacing: 1.4 }),
      spacer(SPACE.xs),
      txt(value, { size: 14, weight: 600, color: C.charcoal }),
    ],
    {
      width: 266,
      gap: 0,
      fill: C.white,
      stroke: C.divider,
      radius: RADIUS.md,
      paddingTop: SPACE.md,
      paddingBottom: SPACE.md,
      paddingLeft: SPACE.lg,
      paddingRight: SPACE.lg,
    }
  );
}

function paletteChip(name, hex) {
  return row(
    [
      frame({ width: 20, height: 20, fill: hex, radius: 6, stroke: C.white, strokeOpacity: 0.2 }),
      txt(name, { size: 12.5, weight: 600, color: C.white }),
    ],
    { gap: SPACE.sm, align: "CENTER" }
  );
}

function coverIndex(number, title, bodyText) {
  return row(
    [
      txt(number, { size: 13, weight: 700, color: C.leaf, width: 44 }),
      col(
        [
          txt(title, { size: 15, weight: 600, color: C.charcoal }),
          txt(bodyText, { size: 13, color: C.secondary, width: 900, lineHeight: 145 }),
        ],
        { width: 940, gap: 2 }
      ),
      icon("forward", { size: 18, color: C.tertiary }),
    ],
    {
      width: 1112,
      gap: SPACE.md,
      align: "CENTER",
      paddingTop: SPACE.md,
      paddingBottom: SPACE.md,
      name: "Index/" + title,
    }
  );
}

function buildDesignSystem(page) {
  const board = frame({
    name: "Design system board",
    width: 1240,
    fill: C.ivory,
    padding: 48,
    gap: 24,
    children: [
      col(
        [
          txt("Design system", { kind: "heading", weight: 800, size: 36, color: C.charcoal }),
          spacer(SPACE.sm),
          txt("Tokens extracted from lib/core/theme/app_colors.dart and app_theme.dart. Colour and type styles are published to the local styles panel under HARVESTIQ.", {
            size: 14,
            color: C.secondary,
            width: 1000,
            lineHeight: 155,
          }),
        ],
        { gap: 0 }
      ),
    ],
  });
  page.appendChild(board);
  board.x = 0;
  board.y = 0;

  board.appendChild(
    dsSection("Colour", "Primary greens carry structure and action. Warm neutrals hold the content. Semantic colours are reserved for warnings, errors, information and demonstration data.", [
      txt("PRIMARY", { size: 10.5, weight: 700, color: C.secondary, letterSpacing: 1.4 }),
      frame({
        width: 1080,
        axis: "HORIZONTAL",
        gap: 12,
        wrap: true,
        children: [
          colorChip("Forest", C.forest),
          colorChip("Midnight", C.midnight),
          colorChip("Leaf", C.leaf),
          colorChip("Leaf dark", C.leafDark),
          colorChip("Lime", C.lime),
          colorChip("Lime soft", C.limeSoft),
          colorChip("Sage", C.sage),
        ],
      }),
      spacer(SPACE.sm),
      txt("NEUTRALS", { size: 10.5, weight: 700, color: C.secondary, letterSpacing: 1.4 }),
      frame({
        width: 1080,
        axis: "HORIZONTAL",
        gap: 12,
        wrap: true,
        children: [
          colorChip("Ivory", C.ivory),
          colorChip("Cream", C.cream),
          colorChip("White", C.white),
          colorChip("Charcoal", C.charcoal),
          colorChip("Secondary text", C.secondary),
          colorChip("Tertiary text", C.tertiary),
          colorChip("Divider", C.divider),
          colorChip("Border", C.border),
        ],
      }),
      spacer(SPACE.sm),
      txt("SEMANTIC", { size: 10.5, weight: 700, color: C.secondary, letterSpacing: 1.4 }),
      frame({
        width: 1080,
        axis: "HORIZONTAL",
        gap: 12,
        wrap: true,
        children: [
          colorChip("Terracotta", C.terracotta),
          colorChip("Terracotta soft", C.terracottaSoft),
          colorChip("Warning", C.warning),
          colorChip("Warning soft", C.warningSoft),
          colorChip("Danger", C.danger),
          colorChip("Danger soft", C.dangerSoft),
          colorChip("Info", C.info),
          colorChip("Info soft", C.infoSoft),
        ],
      }),
    ])
  );

  const typeRows = TEXT_STYLES.map((entry) => {
    const sample = txt(entry.sample, {
      kind: entry.kind,
      weight: entry.weight,
      size: entry.size,
      lineHeight: entry.lineHeight,
      letterSpacing: entry.tracking,
      color: C.charcoal,
      width: 760,
      name: entry.name,
    });
    try {
      sample.textStyleId = entry.style.id;
    } catch (error) {}
    return row(
      [
        col(
          [
            txt(entry.name, { size: 12.5, weight: 600, color: C.charcoal }),
            txt(entry.size + " px · " + (entry.kind === "heading" ? "Manrope" : "Inter"), {
              size: 11.5,
              color: C.secondary,
            }),
          ],
          { width: 200, gap: 2 }
        ),
        sample,
      ],
      { width: 1080, gap: 24, align: "CENTER", paddingTop: 10, paddingBottom: 10 }
    );
  });

  board.appendChild(
    dsSection("Typography", "Manrope for headings and numeric emphasis, Inter for body copy and controls. Sizes follow the Flutter text theme; line heights are shown as percentages.", typeRows)
  );

  const spaceBars = [4, 8, 12, 16, 24, 32, 48].map((value) =>
    col(
      [
        frame({ width: value * 3, height: 12, fill: C.forest, radius: 3 }),
        spacer(6),
        txt(value + " dp", { size: 11.5, color: C.secondary }),
      ],
      { width: 100, gap: 0 }
    )
  );

  const radiusBoxes = [8, 14, 20, 28, 999].map((value, index) =>
    col(
      [
        frame({
          width: 72,
          height: 72,
          fill: C.sage,
          radius: value,
          stroke: C.leaf,
        }),
        spacer(6),
        txt(index === 4 ? "Pill" : value + " dp", { size: 11.5, color: C.secondary }),
      ],
      { width: 90, gap: 0 }
    )
  );

  board.appendChild(
    dsSection("Spacing and radius", "An eight point spacing rhythm with four point increments for tight relationships. Cards use twenty, hero surfaces twenty-eight, inputs fourteen and pills a full radius.", [
      row(spaceBars, { width: 1080, gap: 16 }),
      spacer(SPACE.sm),
      row(radiusBoxes, { width: 1080, gap: 16 }),
      spacer(SPACE.sm),
      txt("Card elevation: 0 6 18 rgba(21, 61, 46, 0.08). Hero elevation: 0 10 26 rgba(21, 61, 46, 0.12).", {
        size: 12.5,
        color: C.secondary,
      }),
    ])
  );

  const buttonRow = [];
  for (const key of ["primary", "secondary", "lime", "danger"]) {
    const instance = MASTER.buttons[key].createInstance();
    const label = instance.findOne((node) => node.type === "TEXT");
    if (label) {
      label.characters = key === "primary" ? "Calculate fertiliser" : key === "secondary" ? "View details" : key === "lime" ? "Start a plan" : "Delete record";
    }
    buttonRow.push(instance);
  }

  board.appendChild(
    dsSection("Buttons", "Primary actions are forest. Lime is reserved for the single most valuable action on a surface. Secondary actions use an outline, and destructive actions use terracotta red.", [
      row(buttonRow, { width: 1080, gap: 16, wrap: true }),
      spacer(SPACE.sm),
      row(
        [
          button("Save calculation", { icon: "check" }),
          button("Export report", { variant: "secondary", icon: "pdf" }),
          quietButton("View all", { icon: "forward" }),
        ],
        { width: 1080, gap: 16, align: "CENTER" }
      ),
      spacer(SPACE.xs),
      txt("Disabled state uses forest at 45 percent with a white label at 75 percent.", {
        size: 12.5,
        color: C.secondary,
      }),
    ])
  );

  board.appendChild(
    dsSection("Inputs and selection", "Fields are white with a one pixel border and fourteen pixel radius. Focus increases the border to 1.6 dp forest. Choice chips are the only selection control used across forms.", [
      row(
        [
          field("Email", "you@example.com", { width: 320, icon: "mail" }),
          field("Plot area", "0.5", { width: 320, suffix: "ha" }),
          field("Email", "not-an-email", {
            width: 320,
            icon: "mail",
            error: true,
            errorText: "Please enter a valid email address.",
          }),
        ],
        { width: 1080, gap: 24, align: "MIN" }
      ),
      spacer(SPACE.sm),
      row(
        [
          chipNode("All", true),
          chipNode("Active", false),
          chipNode("Archived", false),
          chipNode("Hectares", true),
          chipNode("Acres", false),
        ],
        { width: 1080, gap: 8, wrap: true }
      ),
      spacer(SPACE.md),
      row(
        [
          switchControl(true),
          txt("Reminders on", { size: 13, color: C.secondary }),
          spacer(1, SPACE.lg),
          switchControl(false),
          txt("Reminders off", { size: 13, color: C.secondary }),
        ],
        { width: 1080, gap: 8, align: "CENTER" }
      ),
    ])
  );

  board.appendChild(
    dsSection("Cards, status and empty states", "Cards are white with a divider border and twenty pixel radius. Badges carry state; callouts carry guidance. Empty states always explain the next action.", [
      row(
        [
          card(
            [
              txt("Card title", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
              txt("Supporting content sits inside a white card with a one pixel divider border and twenty pixel radius.", {
                size: 13,
                color: C.secondary,
                width: 260,
                lineHeight: 145,
              }),
            ],
            { width: 320, padding: SPACE.lg }
          ),
          metricCard("Cultivated area", "0.87 ha", {
            icon: "ruler",
            caption: "Hectares",
            accent: C.terracotta,
            width: 200,
          }),
          emptyState("No plots yet", "Create your first plot with its size and crop, then calculate fertiliser for it.", {
            icon: "grid",
            width: 320,
            action: "Add plot",
            compact: true,
          }),
        ],
        { width: 1080, gap: 20, align: "MIN" }
      ),
      spacer(SPACE.sm),
      row(
        [
          badgeNode("Target covered", "success"),
          badgeNode("Demonstration data", "demo"),
          badgeNode("Overdue", "danger"),
          badgeNode("Limited stock", "warning"),
          badgeNode("Used in plans", "info"),
          badgeNode("Archived", "neutral"),
        ],
        { width: 1080, gap: 8, wrap: true }
      ),
      spacer(SPACE.md),
      callout("These values are demonstration data, not a verified regional recommendation. Confirm them with an agronomist or your extension officer.", "warning"),
      spacer(SPACE.sm),
      callout("Your soil test result of 18 kg/ha nitrogen is deducted from the nitrogen target.", "info"),
    ])
  );

  board.appendChild(
    dsSection("Navigation elements", "The mobile shell uses a four destination bottom bar with a central lime calculate action. Wide layouts switch to a navigation rail. App bars carry the screen title and one trailing action at most.", [
      appBar("Your fertiliser plan", { action: "share" }),
      tabBarWide(["Upcoming", "Overdue (3)", "Completed"], 0),
      bottomNavigation(0),
      spacer(SPACE.sm),
      txt("Tabs are scrollable on plot detail; the schedule tabs are fixed. The bottom bar is 72 dp plus a one pixel divider.", {
        size: 12.5,
        color: C.secondary,
      }),
    ])
  );

  board.appendChild(
    dsSection("Icons", "Twenty-four pixel stroke icons with 1.8 dp weight, drawn from editable vectors. Material Icons in the Flutter build map to this set.", [
      row(
        ["home", "grid", "calculate", "event", "menu", "bell", "sliders", "search", "calendar", "leaf", "grain", "share"].map((name) =>
          col(
            [
              frame({
                width: 64,
                height: 64,
                fill: C.cream,
                radius: RADIUS.md,
                justify: "CENTER",
                align: "CENTER",
                children: [icon(name, { size: 24, color: C.forest })],
              }),
              spacer(6),
              txt(name, { size: 10.5, color: C.secondary }),
            ],
            { width: 80, gap: 0, align: "CENTER" }
          )
        ),
        { width: 1080, gap: 12, wrap: true }
      ),
      txt("The complete set of 50 icons is on the Reusable components page.", {
        size: 12.5,
        color: C.secondary,
      }),
    ])
  );
}

const SCREEN_GROUPS = [
  {
    title: "Entry and access",
    caption: "Launch, first-run explanation, sign in, account creation.",
    screens: [
      ["Splash", buildSplash],
      ["Onboarding 1", () => buildOnboarding(0)],
      ["Onboarding 2", () => buildOnboarding(1)],
      ["Onboarding 3", () => buildOnboarding(2)],
      ["Sign in", buildSignIn],
      ["Create account", buildSignUp],
    ],
  },
  {
    title: "Home and farm setup",
    caption: "Dashboard, plot management and the two libraries.",
    screens: [
      ["Dashboard", buildDashboard],
      ["My plots", buildPlots],
      ["Plot detail", buildPlotDetail],
      ["New plot", buildPlotForm],
      ["Crop library", buildCropLibrary],
      ["Crop form", buildCropForm],
      ["Fertiliser library", buildFertiliserLibrary],
      ["Fertiliser form", buildFertiliserForm],
    ],
  },
  {
    title: "New calculation",
    caption: "One decision per step: plot, soil, nutrients, products, review.",
    screens: [
      ["Step 1 plot", buildCalculatorPlot],
      ["Step 2 soil", buildCalculatorSoil],
      ["Step 3 nutrients", buildCalculatorNutrients],
      ["Step 4 products", buildCalculatorProducts],
      ["Step 5 review", buildCalculatorReview],
    ],
  },
  {
    title: "Calculation results",
    caption: "Summary, nutrient coverage, products, explanation and alternatives.",
    screens: [
      ["Results summary", resultsSummary],
      ["Results continued", resultsDetail],
    ],
  },
  {
    title: "Scheduling and records",
    caption: "Application schedule tabs, recording, histories, seasons and the report.",
    screens: [
      ["Schedule upcoming", buildScheduleUpcoming],
      ["Schedule overdue", buildScheduleOverdue],
      ["Schedule completed", buildScheduleCompleted],
      ["Record application", buildRecordApplication],
      ["Calculation history", buildCalculationHistory],
      ["Application history", buildApplicationHistory],
      ["Seasons and yield", buildSeasons],
      ["Add season", buildSeasonForm],
      ["Report", buildReport],
    ],
  },
  {
    title: "Settings and support",
    caption: "Account, preferences, reminders, help and interface states.",
    screens: [
      ["More", buildMore],
      ["Settings", buildSettings],
      ["Help", buildHelp],
      ["Reminders", buildReminders],
      ["Empty states", buildEmptyStates],
    ],
  },
];

function buildScreens(page) {
  const COLS = 3;
  const GAP_X = 86;
  const TOP = 190;
  const groupHeaderHeight = 66;

  const headingNode = col(
    [
      txt("Application screens", { kind: "heading", weight: 800, size: 38, color: C.charcoal }),
      spacer(SPACE.sm),
      txt("All implemented screens at 390 dp width, shown at full content height. Each frame uses auto layout, editable text and the components documented on the other pages. Scrollable screens are shown with their entire content so no state is hidden.", {
        size: 14,
        color: C.secondary,
        width: 1080,
        lineHeight: 160,
      }),
    ],
    { gap: 0 }
  );
  page.appendChild(headingNode);
  headingNode.x = 80;
  headingNode.y = 56;

  let cursorY = TOP;

  for (const group of SCREEN_GROUPS) {
    const groupLabel = col(
      [
        txt(group.title, { kind: "heading", weight: 700, size: 26, color: C.forest }),
        spacer(SPACE.xs),
        txt(group.caption, { size: 13, color: C.secondary, width: 1000 }),
      ],
      { gap: 0 }
    );
    page.appendChild(groupLabel);
    groupLabel.x = 80;
    groupLabel.y = cursorY;
    cursorY += groupHeaderHeight;

    let index = 0;
    let rowHeight = 0;
    for (const [label, builder] of group.screens) {
      const column = index % COLS;
      const x = 80 + column * (SCREEN_W + GAP_X);
      const node = builder();
      page.appendChild(node);
      node.x = x;
      node.y = cursorY + 26;
      const text = txt(label, {
        size: 12,
        weight: 600,
        color: C.secondary,
        width: SCREEN_W,
      });
      page.appendChild(text);
      text.x = x;
      text.y = cursorY;
      rowHeight = Math.max(rowHeight, node.height + 26);
      index += 1;
      if (index % COLS === 0) {
        cursorY += rowHeight + 56;
        rowHeight = 0;
      }
    }
    if (index % COLS !== 0) cursorY += rowHeight + 56;
    cursorY += 30;
  }
}

function flowNode(title, subtitle, tone) {
  const fills = {
    entry: [C.midnight, C.white, C.lime],
    core: [C.forest, C.white, C.lime],
    detail: [C.white, C.charcoal, C.leaf],
    record: [C.cream, C.charcoal, C.forest],
  };
  const palette = fills[tone] || fills.detail;
  return frame({
    name: "Flow/" + title,
    width: 200,
    height: 72,
    fill: palette[0],
    stroke: tone === "detail" || tone === "record" ? C.border : null,
    radius: RADIUS.md,
    paddingTop: SPACE.md,
    paddingBottom: SPACE.md,
    paddingLeft: SPACE.md,
    paddingRight: SPACE.md,
    gap: 2,
    justify: "CENTER",
    children: [
      txt(title, {
        kind: "heading",
        weight: 700,
        size: 12,
        color: palette[1],
        width: 176,
        lineHeight: 125,
      }),
      txt(subtitle, { size: 10, color: palette[2], width: 176, lineHeight: 130 }),
    ],
  });
}

function buildNavigation(page) {
  const board = frame({
    name: "Navigation and relationships",
    width: 1400,
    fill: C.ivory,
    padding: 56,
    gap: 24,
    children: [
      col(
        [
          txt("Navigation and screen relationships", { kind: "heading", weight: 800, size: 36, color: C.charcoal }),
          spacer(SPACE.sm),
          txt("The application is a four destination shell with a central calculate action. Everything else is pushed from the relevant tab, result or More list. Splash decides the first route from saved session and onboarding state.", {
            size: 14,
            color: C.secondary,
            width: 1180,
            lineHeight: 160,
          }),
        ],
        { gap: 0 }
      ),
    ],
  });
  page.appendChild(board);
  board.x = 0;
  board.y = 0;

  const diagram = figma.createFrame();
  diagram.name = "Flow diagram";
  diagram.resize(1180, 860);
  diagram.fills = [paint(C.white)];
  diagram.strokes = [paint(C.divider)];
  diagram.strokeWeight = 1;
  diagram.cornerRadius = RADIUS.lg;
  diagram.layoutMode = "NONE";
  board.appendChild(diagram);

  const nodes = [
    ["Splash", "Launch", "entry"],
    ["Onboarding", "First run, 3 slides", "entry"],
    ["Sign in", "Local account", "entry"],
    ["Create account", "Or demo / guest", "entry"],
    ["Dashboard", "Home tab", "core"],
    ["My Plots", "Tab", "core"],
    ["Plot detail", "Details / plans / records", "detail"],
    ["New plot", "Form", "detail"],
    ["New calculation", "5 steps", "core"],
    ["Results", "Plan summary", "detail"],
    ["Schedule", "Tab", "core"],
    ["More", "Tab", "core"],
    ["Crop library", "Library list and form", "detail"],
    ["Fertiliser library", "Library list and form", "detail"],
    ["Record application", "From result or schedule", "record"],
    ["Calculation history", "Saved plans", "record"],
    ["Application history", "Actual applications", "record"],
    ["Seasons and yield", "Charts and records", "record"],
    ["Report", "PDF and text share", "record"],
    ["Settings", "Units, account, sync", "record"],
    ["Reminders", "In-app reminder list", "record"],
    ["Help", "Guidance and limits", "record"],
    ["Comparison", "Alternatives inside results", "detail"],
  ];

  const COLS = 5;
  const W = 200;
  const H = 72;
  const GAP_X = 24;
  const GAP_Y = 96;
  const startX = 32;
  const startY = 32;

  const positions = [];
  const nodeMap = {};

  for (let i = 0; i < nodes.length; i += 1) {
    const [title, subtitle, tone] = nodes[i];
    const col = i % COLS;
    const row = Math.floor(i / COLS);
    const x = startX + col * (W + GAP_X);
    const y = startY + row * (H + GAP_Y);
    const node = flowNode(title, subtitle, tone);
    diagram.appendChild(node);
    node.x = x;
    node.y = y;
    positions.push({ x, y });
    nodeMap[title] = { x, y };
  }

  const edges = [
    ["Splash", "Onboarding"],
    ["Onboarding", "Sign in"],
    ["Sign in", "Create account"],
    ["Sign in", "Dashboard"],
    ["Create account", "Dashboard"],
    ["Dashboard", "My Plots"],
    ["My Plots", "Plot detail"],
    ["Plot detail", "New plot"],
    ["Plot detail", "New calculation"],
    ["New calculation", "Results"],
    ["Results", "Comparison"],
    ["Results", "Record application"],
    ["Schedule", "Record application"],
    ["More", "Crop library"],
    ["More", "Fertiliser library"],
    ["More", "Calculation history"],
    ["More", "Application history"],
    ["More", "Seasons and yield"],
    ["Seasons and yield", "Report"],
    ["More", "Settings"],
    ["More", "Reminders"],
    ["More", "Help"],
  ];

  const lines = [];
  for (const [from, to] of edges) {
    const a = nodeMap[from];
    const b = nodeMap[to];
    if (!a || !b) continue;
    const start = { x: a.x + W / 2, y: a.y + H / 2 };
    const end = { x: b.x + W / 2, y: b.y + H / 2 };
    const direction = { x: end.x - start.x, y: end.y - start.y };
    const length = Math.sqrt(direction.x * direction.x + direction.y * direction.y) || 1;
    const ux = direction.x / length;
    const uy = direction.y / length;
    const edgeDistance =
      Math.abs(ux) > 0.0001 && Math.abs(uy) > 0.0001
        ? Math.min(W / 2 / Math.abs(ux), H / 2 / Math.abs(uy))
        : Math.abs(ux) > 0.0001
        ? W / 2 / Math.abs(ux)
        : H / 2 / Math.abs(uy);
    const startEdge = {
      x: start.x + ux * Math.min(edgeDistance, 120),
      y: start.y + uy * Math.min(edgeDistance, 120),
    };
    const endEdge = {
      x: end.x - ux * edgeDistance,
      y: end.y - uy * edgeDistance,
    };
    lines.push(
      '<line x1="' +
        startEdge.x +
        '" y1="' +
        startEdge.y +
        '" x2="' +
        endEdge.x +
        '" y2="' +
        endEdge.y +
        '" stroke="#8C9A91" stroke-width="1.4"/>'
    );
    const angle = Math.atan2(uy, ux);
    const size = 6;
    const left = {
      x: endEdge.x - Math.cos(angle - 0.5) * size,
      y: endEdge.y - Math.sin(angle - 0.5) * size,
    };
    const right = {
      x: endEdge.x - Math.cos(angle + 0.5) * size,
      y: endEdge.y - Math.sin(angle + 0.5) * size,
    };
    lines.push(
      '<path d="M' +
        endEdge.x +
        " " +
        endEdge.y +
        " L" +
        left.x +
        " " +
        left.y +
        " L" +
        right.x +
        " " +
        right.y +
        ' Z" fill="#8C9A91"/>'
    );
  }

  const svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="1180" height="860" viewBox="0 0 1180 860" fill="none">' +
    lines.join("") +
    "</svg>";
  const connectors = figma.createNodeFromSvg(svg);
  connectors.name = "Connectors";
  diagram.insertChild(0, connectors);
  connectors.x = 0;
  connectors.y = 0;

  board.appendChild(
    frame({
      name: "Navigation rules",
      width: 1180,
      fill: C.white,
      stroke: C.divider,
      radius: RADIUS.lg,
      padding: 28,
      gap: 12,
      children: [
        txt("Navigation rules", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
        navRule("1", "The bottom bar has four destinations: Home, My Plots, Schedule and More. The central Calculate action pushes the five step calculator without changing the tab."),
        navRule("2", "On screens wider than 900 dp the shell becomes a navigation rail with the same destinations and a Calculate button."),
        navRule("3", "Plot detail owns four tabs: Details, Fertiliser plans, Applications and Seasons. Everything for one plot stays in one place."),
        navRule("4", "Results is reached from the calculator or a saved calculation. Saving enables the schedule; recording an application can start from a result, a schedule entry or the More list."),
        navRule("5", "More is the index for both libraries, all records, reminders, settings and help. No implemented screen is unreachable from the shell."),
      ],
    })
  );
}

function navRule(number, bodyText) {
  return row(
    [
      frame({
        width: 24,
        height: 24,
        fill: C.forest,
        radius: RADIUS.pill,
        justify: "CENTER",
        align: "CENTER",
        children: [txt(number, { size: 11.5, weight: 700, color: C.white })],
      }),
      txt(bodyText, { size: 13, color: C.charcoal, width: 1060, lineHeight: 150 }),
    ],
    { width: 1124, gap: SPACE.md, align: "MIN" }
  );
}

async function main() {
  await loadFonts();
  await figma.loadAllPagesAsync();
  removeExistingStyles();
  createStyles();
  const pages = await preparePages();
  await activatePage(pages.components);
  buildComponents(pages.components);
  await activatePage(pages.cover);
  const coverBoard = buildCover(pages.cover);
  await activatePage(pages.designSystem);
  buildDesignSystem(pages.designSystem);
  await activatePage(pages.screens);
  buildScreens(pages.screens);
  await activatePage(pages.navigation);
  buildNavigation(pages.navigation);
  await activatePage(pages.cover);
  if (coverBoard) {
    figma.viewport.scrollAndZoomIntoView([coverBoard]);
  }
  figma.closePlugin("HARVESTIQ design built: 5 pages, 35 screen frames, components and styles.");
}

main().catch((error) => {
  figma.closePlugin("HARVESTIQ build failed: " + (error && error.message ? error.message : String(error)));
});
