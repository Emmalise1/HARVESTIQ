function whiteMetric(label, value) {
  return col(
    [
      txt(label, { size: 11.5, color: C.white, width: 100, lineHeight: 130 }),
      spacer(2),
      txt(value, { size: 16, weight: 700, kind: "heading", color: C.lime, width: 100 }),
    ],
    { width: 100, gap: 0 }
  );
}

function resultsSummary() {
  const darkChip = (label) =>
    frame({
      fill: C.white,
      fillOpacity: 0.12,
      radius: RADIUS.sm,
      paddingTop: 4,
      paddingBottom: 4,
      paddingLeft: 8,
      paddingRight: 8,
      children: [txt(label, { size: 11.5, weight: 600, color: C.white })],
    });
  return screen("Results summary", {
    children: [
      appBar("Your fertiliser plan", { action: "share" }),
      body(
        [
          frame({
            name: "Plan summary",
            width: CONTENT_W,
            gradient: gradient(C.midnight, C.forest),
            radius: RADIUS.xl,
            padding: SPACE.xl,
            gap: 0,
            shadow: true,
            children: [
              row(
                [
                  frame({
                    fill: C.white,
                    fillOpacity: 0.14,
                    radius: RADIUS.sm,
                    paddingTop: 4,
                    paddingBottom: 4,
                    paddingLeft: 8,
                    paddingRight: 8,
                    children: [txt("Demonstration data", { size: 11.5, weight: 700, color: C.lime })],
                  }),
                  spacer(1, 1),
                  frame({
                    fill: C.white,
                    fillOpacity: 0.12,
                    radius: RADIUS.sm,
                    paddingTop: 4,
                    paddingBottom: 4,
                    paddingLeft: 8,
                    paddingRight: 8,
                    children: [txt("Demonstration data", { size: 11.5, weight: 700, color: C.terracottaSoft })],
                  }),
                ],
                { width: 310, justify: "SPACE_BETWEEN" }
              ),
              spacer(SPACE.lg),
              heading("Maize", 26, { weight: 700, color: C.white }),
              txt("Kibuye hill plot · 0.50 ha", {
                size: 14,
                color: C.white,
                width: 310,
              }),
              spacer(SPACE.xl),
              row(
                [
                  whiteMetric("Estimated purchase cost", "RWF 246,000"),
                  whiteMetric("Bags to buy", "6"),
                  whiteMetric("Fertiliser required", "203.47 kg"),
                ],
                { width: 310, justify: "SPACE_BETWEEN" }
              ),
              spacer(SPACE.lg),
              frame({ width: 310, height: 1, fill: C.white, fillOpacity: 0.24 }),
              spacer(SPACE.md),
              wrapRow(
                [
                  darkChip("N 60 kg → 60 kg"),
                  darkChip("P2O5 30 kg → 30 kg"),
                  darkChip("K2O 20 kg → 20 kg"),
                ],
                { gap: SPACE.sm, width: 310 }
              ),
            ],
          }),
          spacer(SPACE.xl),
          sectionHeader("Nutrient coverage"),
          card(
            [
              coverageRow("Nitrogen (N)", 60, 60, "Target covered", "success"),
              spacer(SPACE.lg),
              coverageRow("Phosphate (P2O5)", 30, 30, "Target covered", "success"),
              spacer(SPACE.lg),
              coverageRow("Potash (K2O)", 20, 20, "Target covered", "success"),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.xl),
          sectionHeader("Products and quantities"),
          productBreakdown("Urea", "46-0-0", "Straight nitrogen", 3, "RWF 105,000", "104.91 kg", "150.00 kg", "45.09 kg", "RWF 700", ["N 48.26 kg"]),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function coverageRow(label, supplied, target, tagText, tone) {
  const ratio = target <= 0 ? 0 : Math.min(1, supplied / target);
  const track = rect(294, 14, { fill: C.cream, radius: RADIUS.pill });
  const fill = rect(Math.max(3, Math.round(294 * ratio)), 14, { fill: C.leaf, radius: RADIUS.pill });
  const marker = rect(2, 20, { fill: C.forest, radius: 2 });
  const stack = figma.createFrame();
  stack.name = "Coverage bar";
  stack.resize(294, 20);
  stack.fills = [];
  stack.layoutMode = "NONE";
  stack.appendChild(track);
  stack.appendChild(fill);
  stack.appendChild(marker);
  track.x = 0;
  track.y = 3;
  fill.x = 0;
  fill.y = 3;
  marker.x = Math.min(292, Math.max(0, Math.round(294 * ratio) - 1));
  marker.y = 0;
  return col(
    [
      row(
        [
          txt(label, { size: 13, weight: 600, color: C.charcoal, width: 105 }),
          spacer(1, SPACE.sm),
          badgeNode(tagText, tone),
          spacer(1, 1),
          txt(supplied + " / " + target + " kg", { size: 12, color: C.secondary }),
        ],
        { width: 294, gap: 0, align: "CENTER" }
      ),
      spacer(SPACE.sm),
      stack,
      spacer(SPACE.xs),
      txt("Target marker shown as a vertical line", { size: 11.5, color: C.secondary }),
    ],
    { width: 294, gap: 0 }
  );
}

function productBreakdown(name, label, type, bags, cost, required, purchased, unused, perKg, nutrients) {
  const badges = nutrients.map((entry) => badgeNode(entry, "forest"));
  return card(
    [
      row(
        [
          iconSurface("grain", { background: C.sage, color: C.forest, size: 42 }),
          spacer(1, SPACE.md),
          col(
            [
              txt(name, { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
              txt(label + " · " + type, { size: 12.5, color: C.secondary }),
            ],
            { width: 146, gap: 2 }
          ),
          col(
            [
              txt(bags + " × 50 kg", { size: 14, weight: 600, color: C.charcoal, align: "RIGHT", width: 90 }),
              txt(cost, { size: 13, weight: 600, color: C.leaf, align: "RIGHT", width: 90 }),
            ],
            { width: 90, gap: 2, align: "MAX" }
          ),
        ],
        { width: 294, gap: 0, align: "CENTER" }
      ),
      spacer(SPACE.lg),
      rule(C.divider, 294),
      spacer(SPACE.sm),
      keyValue("Fertiliser required", required, { width: 294, emphasis: true }),
      keyValue("Quantity to collect", purchased, { width: 294 }),
      keyValue("Left after applying", unused, { width: 294 }),
      keyValue("Price per kilogram", perKg, { width: 294 }),
      spacer(SPACE.sm),
      wrapRow(badges, { width: 294, gap: SPACE.sm }),
    ],
    { padding: SPACE.lg }
  );
}

function variantCard(title, cost, bags, isCurrent, perHectare) {
  return card(
    [
      row(
        [
          txt(title, { kind: "heading", weight: 700, size: 14, color: C.charcoal, width: 180 }),
          badgeNode(isCurrent ? "Current plan" : "Target covered", "success"),
        ],
        { width: 294, justify: "SPACE_BETWEEN", align: "CENTER", gap: 4 }
      ),
      spacer(SPACE.md),
      keyValue("Estimated purchase cost", cost, { width: 294, emphasis: true }),
      keyValue("Cost per hectare", perHectare, { width: 294 }),
      keyValue("Bags to buy", bags, { width: 294 }),
      isCurrent
        ? frame({ width: 1, height: 1 })
        : col(
            [
              spacer(SPACE.sm),
              button("Use this combination", { variant: "secondary", width: 294 }),
            ],
            { width: 294, gap: 0 }
          ),
    ],
    { padding: SPACE.lg, border: isCurrent ? C.leaf : C.divider }
  );
}

function resultsDetail() {
  return screen("Results detail", {
    children: [
      appBar("Your fertiliser plan", { action: "share" }),
      body(
        [
          txt("Products and quantities", { size: 15, weight: 600, color: C.secondary }),
          spacer(SPACE.md),
          productBreakdown("DAP", "18-46-0", "Phosphate starter", 2, "RWF 96,000", "65.22 kg", "100.00 kg", "34.78 kg", "RWF 960", ["N 11.74 kg", "P2O5 30.00 kg"]),
          spacer(SPACE.md),
          productBreakdown("MOP", "0-0-60", "Straight potash", 1, "RWF 45,000", "33.33 kg", "50.00 kg", "16.67 kg", "RWF 900", ["K2O 20.00 kg"]),
          spacer(SPACE.xl),
          sectionHeader("How did we calculate this?"),
          card(
            [
              row(
                [
                  icon("info", { size: 20, color: C.leaf }),
                  spacer(1, SPACE.sm),
                  txt("Plain language built from your own numbers.", { size: 14, color: C.charcoal, width: 230 }),
                  icon("down", { size: 20, color: C.secondary }),
                ],
                { width: 294, align: "CENTER" }
              ),
              spacer(SPACE.md),
              rule(C.divider, 294),
              spacer(SPACE.md),
              txt("Your plot, Kibuye hill plot, measures 5000 square metres. For every hectare of Maize you chose a target of 120 kg nitrogen, 60 kg phosphate and 40 kg potash. Multiplying those targets by your plot size gives the total nutrients your plot needs in kilograms.", {
                size: 14,
                color: C.charcoal,
                width: 294,
                lineHeight: 160,
              }),
              spacer(SPACE.md),
              txt("DAP is applied first because it carries phosphate. It also supplies nitrogen, so the urea requirement falls from 130.43 kg to 104.91 kg. MOP covers the remaining potash.", {
                size: 14,
                color: C.charcoal,
                width: 294,
                lineHeight: 160,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.xl),
          sectionHeader("Compare alternatives", { subtitle: "Other product combinations that can cover the same targets, ranked by purchase cost." }),
          variantCard("Urea + TSP + MOP", "RWF 238,000", "6", false, "RWF 476,000"),
          spacer(SPACE.md),
          variantCard("NPK 17-17-17 + Urea + TSP", "RWF 240,000", "6", false, "RWF 480,000"),
          spacer(SPACE.xl),
          sectionHeader("Save calculation"),
          button("Save calculation", { icon: "check" }),
          spacer(SPACE.md),
          row(
            [
              button("Record application", { variant: "secondary", width: 171, size: 13, icon: "edit", labelWidth: 108 }),
              button("Export report", { variant: "secondary", width: 171, size: 13, icon: "pdf", labelWidth: 100 }),
            ],
            { width: CONTENT_W, gap: SPACE.md }
          ),
          spacer(SPACE.md),
          row(
            [
              button("Share results", { variant: "secondary", width: 171, size: 13, icon: "share", labelWidth: 100 }),
              button("Edit inputs", { variant: "secondary", width: 171, size: 13, icon: "sliders", labelWidth: 100 }),
            ],
            { width: CONTENT_W, gap: SPACE.md }
          ),
          spacer(SPACE.lg),
          txt("Preferred area unit: Hectares", { size: 11.5, color: C.secondary, width: CONTENT_W, align: "CENTER" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function remindersCard() {
  return card(
    [
      row(
        [
          icon("bell", { size: 20, color: C.forest }),
          spacer(1, SPACE.sm),
          txt("Reminders", { size: 14, weight: 600, color: C.charcoal, width: 220 }),
          switchControl(true),
        ],
        { width: 294, align: "CENTER" }
      ),
      spacer(SPACE.xs),
      txt("This installation shows reminders inside the app. Device notifications need a notification service that is not configured here, so nothing is promised outside the app.", {
        size: 12.5,
        color: C.secondary,
        width: 294,
        lineHeight: 145,
      }),
    ],
    { padding: SPACE.md, color: C.cream }
  );
}

function outlinedSmall(label, iconName) {
  return row(
    [
      icon(iconName, { size: 15, color: C.forest }),
      txt(label, { size: 12, weight: 600, color: C.forest, width: 70 }),
    ],
    {
      fill: C.white,
      stroke: C.forest,
      radius: RADIUS.md,
      paddingTop: 12,
      paddingBottom: 12,
      paddingLeft: 8,
      paddingRight: 8,
      gap: 3,
      align: "CENTER",
    }
  );
}

function scheduleCard(entry) {
  return card(
    [
      row(
        [
          frame({
            width: 50,
            fill: C.cream,
            radius: RADIUS.md,
            paddingTop: SPACE.sm,
            paddingBottom: SPACE.sm,
            gap: 0,
            align: "CENTER",
            children: [
              txt(entry.day, { size: 16, weight: 700, color: C.forest }),
              txt(entry.month, { size: 11.5, color: C.secondary }),
            ],
          }),
          spacer(1, SPACE.md),
          col(
            [
              row(
                [
                  txt(entry.product, { kind: "heading", weight: 700, size: 14, color: C.charcoal, width: 170 }),
                  badgeNode(entry.badge, entry.tone),
                ],
                { width: 264, justify: "SPACE_BETWEEN", gap: 4, align: "CENTER" }
              ),
              txt(entry.quantity + " · Kibuye hill plot · Maize", {
                size: 12.5,
                color: C.secondary,
                width: 264,
              }),
              txt(entry.stage, { size: 11.5, weight: 600, color: C.leaf, width: 264 }),
            ],
            { width: 264, gap: 3 }
          ),
        ],
        { width: 326, align: "MIN" }
      ),
      spacer(SPACE.md),
      rule(C.divider, 326),
      spacer(SPACE.sm),
      row(
        [
          icon("leaf", { size: 16, color: C.terracotta }),
          spacer(1, SPACE.sm),
          txt(entry.method, { size: 12.5, color: C.charcoal, width: 294, lineHeight: 145 }),
        ],
        { width: 326 }
      ),
      spacer(SPACE.md),
      row(
        [
          outlinedSmall("Mark as done", "check"),
          outlinedSmall("Change date", "calendar"),
          spacer(1, 1),
          frame({
            width: 40,
            height: 44,
            fill: C.white,
            stroke: C.divider,
            radius: RADIUS.md,
            justify: "CENTER",
            align: "CENTER",
            children: [icon("bell", { size: 19, color: C.forest })],
          }),
        ],
        { width: 326, gap: SPACE.sm, align: "CENTER" }
      ),
      spacer(SPACE.xs),
      txt("Reminder set for " + entry.reminder, { size: 11.5, color: C.leaf, width: 326 }),
    ],
    { padding: SPACE.lg }
  );
}

const SCHEDULE_UPCOMING = [
  {
    day: "7",
    month: "Nov",
    product: "Urea 46-0-0",
    quantity: "36.70 kg",
    stage: "Top dressing at eight weeks",
    method: "Apply along the rows and cover with soil",
    badge: "Upcoming",
    tone: "info",
    reminder: "Saturday 7 Nov",
  },
  {
    day: "7",
    month: "Nov",
    product: "DAP 18-46-0",
    quantity: "6.40 kg",
    stage: "Top dressing at eight weeks",
    method: "Apply along the rows and cover with soil",
    badge: "Upcoming",
    tone: "info",
    reminder: "Saturday 7 Nov",
  },
  {
    day: "7",
    month: "Nov",
    product: "MOP 0-0-60",
    quantity: "6.70 kg",
    stage: "Top dressing at eight weeks",
    method: "Apply along the rows and cover with soil",
    badge: "Upcoming",
    tone: "info",
    reminder: "Saturday 7 Nov",
  },
];

function buildScheduleUpcoming() {
  return screen("Schedule upcoming", {
    nav: 3,
    children: [
      appBar("Application schedule"),
      tabBarWide(["Upcoming", "Overdue (3)", "Completed"], 0),
      body(
        [
          remindersCard(),
          spacer(SPACE.lg),
          col(SCHEDULE_UPCOMING.map((entry) => scheduleCard(entry)), {
            gap: SPACE.md,
            width: CONTENT_W,
          }),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildScheduleOverdue() {
  const entries = [
    { product: "Urea 46-0-0", quantity: "52.50 kg", method: "Broadcast between rows and cover with soil" },
    { product: "DAP 18-46-0", quantity: "9.20 kg", method: "Broadcast between rows and cover with soil" },
    { product: "MOP 0-0-60", quantity: "10.00 kg", method: "Broadcast between rows and cover with soil" },
  ];
  return screen("Schedule overdue", {
    nav: 3,
    children: [
      appBar("Application schedule"),
      tabBarWide(["Upcoming", "Overdue (3)", "Completed"], 1),
      body(
        [
          callout("Applications that pass their date appear here. Record what you applied or change the date to keep the plan accurate.", "warning"),
          spacer(SPACE.lg),
          col(
            entries.map((entry) =>
              scheduleCard({
                day: "10",
                month: "Oct",
                product: entry.product,
                quantity: entry.quantity,
                stage: "Top dressing at four weeks",
                method: entry.method,
                badge: "Overdue",
                tone: "danger",
                reminder: "Monday 10 Oct",
              })
            ),
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.xl),
          callout("Record the quantity you actually applied, or move the date, so the nutrient plan and the next season stay accurate.", "info"),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildScheduleCompleted() {
  const entry = {
    day: "12",
    month: "Sep",
    product: "Urea 46-0-0",
    quantity: "15.70 kg",
    stage: "Basal at planting",
    method: "Place in the planting hole, away from direct contact with the seed",
    badge: "Completed",
    tone: "success",
    reminder: "Saturday 12 Sep",
  };
  return screen("Schedule completed", {
    nav: 3,
    children: [
      appBar("Application schedule"),
      tabBarWide(["Upcoming", "Overdue (3)", "Completed"], 2),
      body(
        [
          scheduleCard(entry),
          spacer(SPACE.md),
          callout("Completed applications are kept in your history together with the quantity you actually applied.", "success"),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildRecordApplication() {
  return screen("Record application", {
    children: [
      appBar("Record application"),
      body(
        [
          field("Plot", "Kibuye hill plot", { icon: "grid", trailingIcon: "down" }),
          spacer(SPACE.lg),
          field("Product", "Urea 46-0-0", { icon: "grain", trailingIcon: "down" }),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  col(
                    [
                      txt("Planned quantity", { size: 12.5, color: C.secondary }),
                      txt("52.50 kg", { kind: "heading", weight: 700, size: 22, color: C.forest }),
                    ],
                    { gap: 2 }
                  ),
                  badgeNode("Top dressing at four weeks", "info"),
                ],
                { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
              ),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          field("Actual quantity applied", "50", { required: true, suffix: "kg" }),
          spacer(SPACE.md),
          wrapRow([chipNode("kg", true), chipNode("lb", false)], { gap: 6 }),
          spacer(SPACE.lg),
          row(
            [dateCard("Date applied", "10 Oct 2026"), dateCard("Growth stage", "Four weeks")],
            { width: CONTENT_W, gap: SPACE.md }
          ),
          spacer(SPACE.lg),
          field("Notes", "Applied by hand along the rows before the afternoon rain.", { height: 82 }),
          spacer(SPACE.lg),
          card(
            [
              txt("Compared with the plan", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
              spacer(SPACE.sm),
              keyValue("Recommended", "52.50 kg", { width: 294 }),
              keyValue("Actual", "50.00 kg", { width: 294, emphasis: true }),
              keyValue("Difference", "-2.50 kg", { width: 294 }),
              keyValue("Remaining planned quantity", "2.50 kg", { width: 294 }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.md),
          callout("You applied less than the plan. The remaining quantity can still be applied.", "warning"),
          spacer(SPACE.xl),
          button("Save application", { icon: "check" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildCalculationHistory() {
  return screen("Calculation history", {
    children: [
      appBar("Calculation history"),
      body(
        [
          txt("Every saved calculation keeps the prices, products and targets used on the day it was made.", {
            size: 14,
            color: C.secondary,
            width: CONTENT_W,
            lineHeight: 145,
          }),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  iconSurface("leaf", { background: C.limeSoft, color: C.leaf, size: 44 }),
                  spacer(1, SPACE.md),
                  col(
                    [
                      txt("Maize", { kind: "heading", weight: 700, size: 14, color: C.charcoal, width: 150 }),
                      badgeNode("Demonstration data", "demo"),
                      txt("Kibuye hill plot · 0.50 ha", { size: 12.5, color: C.secondary, width: 150 }),
                      txt("10 Oct 2026", { size: 11.5, color: C.secondary }),
                    ],
                    { width: 150, gap: 2 }
                  ),
                  spacer(1, 1),
                  icon("trash", { size: 20, color: C.tertiary }),
                  spacer(1, SPACE.sm),
                  col(
                    [
                      txt("RWF 246,000", { size: 14, weight: 600, color: C.forest, align: "RIGHT", width: 90 }),
                      txt("6 bags", { size: 11.5, color: C.secondary, align: "RIGHT", width: 90 }),
                    ],
                    { width: 90, gap: 2 }
                  ),
                ],
                { width: 326, align: "CENTER" }
              ),
            ],
            { padding: SPACE.lg }
          ),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function seasonCard(season) {
  return card(
    [
      row(
        [
          iconSurface("leaf", { background: C.terracottaSoft, color: C.terracotta, size: 42 }),
          spacer(1, SPACE.md),
          col(
            [
              row(
                [
                  txt(season.name, { kind: "heading", weight: 700, size: 16, color: C.charcoal, width: 120 }),
                  badgeNode("Demonstration data", "demo"),
                ],
                { width: 240, justify: "SPACE_BETWEEN", align: "CENTER" }
              ),
              txt(season.plot + " · " + season.crop, { size: 12.5, color: C.secondary, width: 240 }),
            ],
            { width: 240, gap: 2 }
          ),
        ],
        { width: 294 }
      ),
      spacer(SPACE.md),
      keyValue("Harvest quantity", season.quantity, { width: 294 }),
      keyValue("Yield per hectare", season.yield, { width: 294, emphasis: true }),
      keyValue("Planned fertiliser spending", season.planned, { width: 294 }),
      keyValue("Actual fertiliser spending", season.actual, { width: 294 }),
      keyValue("Harvest date", season.harvest, { width: 294 }),
      spacer(SPACE.sm),
      txt(season.observations, { size: 12.5, color: C.secondary, width: 294, lineHeight: 145 }),
    ],
    { padding: SPACE.lg }
  );
}

function yieldBars() {
  const values = [4200, 5333];
  const max = 5400;
  const bars = values.map((value, index) =>
    col(
      [
        frame({
          width: 42,
          height: Math.max(8, Math.round((value / max) * 96)),
          fill: C.leaf,
          radius: 6,
        }),
        spacer(SPACE.sm),
        txt(index === 0 ? "2025 wet season" : "2026 dry season", {
          size: 10,
          color: C.secondary,
          width: 92,
          align: "CENTER",
        }),
      ],
      { width: 100, align: "CENTER", gap: 0, justify: "MAX", height: 130 }
    )
  );
  return frame({
    width: 294,
    height: 130,
    axis: "HORIZONTAL",
    justify: "SPACE_BETWEEN",
    align: "MAX",
    children: bars,
  });
}

function buildSeasons() {
  return screen("Seasons", {
    children: [
      appBar("Seasons and yield"),
      body(
        [
          card(
            [
              txt("Fertiliser spending by season", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
              spacer(SPACE.lg),
              miniBarChart([
                { label: "2025 wet season", planned: 120000, actual: 131500 },
                { label: "2026 dry season", planned: 42000, actual: 38500 },
              ]),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          card(
            [
              txt("Yield per hectare by season", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
              spacer(SPACE.lg),
              yieldBars(),
              spacer(SPACE.md),
              txt("Yield per hectare appears once the plot area and harvest quantity are known.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.md),
          callout("These charts describe what you recorded. Fertiliser is only one of many factors that shape a harvest.", "neutral"),
          spacer(SPACE.xl),
          seasonCard({
            name: "2025 wet season",
            plot: "Kibuye hill plot",
            crop: "Maize",
            quantity: "2,100 kg",
            yield: "4,200 kg/ha",
            planned: "RWF 120,000",
            actual: "RWF 131,500",
            harvest: "28 Jan 2026",
            observations: "Good rainfall, but the second top dressing was applied late.",
          }),
          spacer(SPACE.md),
          seasonCard({
            name: "2026 dry season",
            plot: "Home vegetable garden",
            crop: "Leafy vegetables",
            quantity: "640 kg",
            yield: "5,333 kg/ha",
            planned: "RWF 42,000",
            actual: "RWF 38,500",
            harvest: "22 May 2026",
            observations: "Hand irrigation twice a week held up well through the dry weeks.",
          }),
          spacer(SPACE.lg),
          row(
            [
              frame({ width: 1, height: 1 }),
              row(
                [icon("plus", { size: 20, color: C.forest }), txt("Add season", { size: 14, weight: 600, color: C.forest })],
                {
                  fill: C.lime,
                  radius: RADIUS.md,
                  paddingTop: 14,
                  paddingBottom: 14,
                  paddingLeft: 16,
                  paddingRight: 18,
                  gap: 8,
                  align: "CENTER",
                }
              ),
            ],
            { width: CONTENT_W, justify: "MAX" }
          ),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildSeasonForm() {
  return screen("Add season", {
    children: [
      appBar("Add season"),
      body(
        [
          field("Season name", "2026 wet season", { required: true }),
          spacer(SPACE.lg),
          field("Plot", "Kibuye hill plot", { icon: "grid", trailingIcon: "down" }),
          spacer(SPACE.lg),
          field("Crop", "Maize", { icon: "leaf", trailingIcon: "down" }),
          spacer(SPACE.lg),
          row([dateCard("Planting date", "15 Sep 2026"), dateCard("Harvest date", "28 Jan 2027")], {
            width: CONTENT_W,
            gap: SPACE.md,
          }),
          spacer(SPACE.lg),
          row(
            [
              field("Harvest quantity", "2,100", { width: 171, suffix: "kg" }),
              field("Yield unit", "kg", { width: 171, trailingIcon: "down" }),
            ],
            { width: CONTENT_W, gap: SPACE.md }
          ),
          spacer(SPACE.lg),
          field("Planned fertiliser spending", "120,000", { suffix: "RWF" }),
          spacer(SPACE.lg),
          field("Actual fertiliser spending", "131,500", { suffix: "RWF" }),
          spacer(SPACE.lg),
          field("Observations", "Good rainfall, but the second top dressing was applied late.", { height: 92 }),
          spacer(SPACE.xl),
          button("Save", { icon: "check" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildApplicationHistory() {
  return screen("Application history", {
    children: [
      appBar("Application history"),
      body(
        [
          card(
            [
              row(
                [
                  iconSurface("edit", { background: C.limeSoft, color: C.leaf, size: 40 }),
                  spacer(1, SPACE.md),
                  col(
                    [
                      row(
                        [
                          txt("Urea 46-0-0", { kind: "heading", weight: 700, size: 14, color: C.charcoal, width: 110 }),
                          badgeNode("Demonstration data", "demo"),
                        ],
                        { width: 238, justify: "SPACE_BETWEEN", align: "CENTER" }
                      ),
                      txt("Kibuye hill plot · Basal at planting", { size: 12.5, color: C.secondary, width: 238 }),
                    ],
                    { width: 238, gap: 2 }
                  ),
                ],
                { width: 294, align: "CENTER" }
              ),
              spacer(SPACE.md),
              keyValue("Recommended", "15.70 kg", { width: 294 }),
              keyValue("Actual", "15.70 kg", { width: 294, emphasis: true }),
              keyValue("Difference", "+0.00 kg", { width: 294 }),
              spacer(SPACE.sm),
              txt("Applied with a neighbour knapsack sprayer before the light rain.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          callout("Only applications you record appear here. The planned entries remain on the schedule until they are marked as applied.", "info"),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function reportSection(title, rows) {
  return col(
    [
      txt(title.toUpperCase(), {
        size: 11.5,
        weight: 700,
        color: C.leaf,
        letterSpacing: 1.4,
      }),
      spacer(SPACE.sm),
      ...rows.map((entry) => keyValue(entry[0], entry[1], { width: 294 })),
      spacer(SPACE.lg),
    ],
    { width: 294, gap: 0 }
  );
}

function buildReport() {
  return screen("Report", {
    children: [
      appBar("Fertiliser plan report"),
      body(
        [
          card(
            [
              row(
                [brandLockup(34, { showBackground: false }), txt("4 Nov 2026", { size: 11.5, color: C.secondary })],
                { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
              ),
              spacer(SPACE.lg),
              heading("Fertiliser plan report", 22, { weight: 700, width: 294 }),
              spacer(SPACE.md),
              rule(C.divider, 294),
              spacer(SPACE.lg),
              reportSection("Prepared for", [
                ["Name", "Demo farm"],
                ["Plot", "Kibuye hill plot"],
                ["Crop", "Maize"],
                ["Area", "0.50 ha (5,000 m2)"],
                ["Soil type", "Loamy"],
                ["Created", "10 Oct 2026"],
              ]),
              reportSection("Nutrient targets", [
                ["Nitrogen (N)", "60.0 kg target, 60.0 kg planned supply"],
                ["Phosphate (P2O5)", "30.0 kg target, 30.0 kg planned supply"],
                ["Potash (K2O)", "20.0 kg target, 20.0 kg planned supply"],
              ]),
              reportSection("Quantities and bags", [
                ["Urea 46-0-0", "104.91 kg · 3 × 50 kg · RWF 105,000"],
                ["DAP 18-46-0", "65.22 kg · 2 × 50 kg · RWF 96,000"],
                ["MOP 0-0-60", "33.33 kg · 1 × 50 kg · RWF 45,000"],
                ["Bags to buy", "6"],
                ["Estimated purchase cost", "RWF 246,000"],
              ]),
              reportSection("Growth stage schedule", [
                ["12 Sep 2026 · Basal at planting", "Urea 15.7 kg · DAP 49.6 kg · MOP 16.7 kg"],
                ["10 Oct 2026 · Top dressing at four weeks", "Urea 52.5 kg · DAP 9.2 kg · MOP 10.0 kg"],
                ["7 Nov 2026 · Top dressing at eight weeks", "Urea 36.7 kg · DAP 6.4 kg · MOP 6.7 kg"],
              ]),
              reportSection("Recommendation source", [
                ["Crop source", "Demonstration recommendation modelled on common East African extension guidance"],
                ["Price status", "Demonstration data"],
              ]),
              txt("WARNINGS AND LIMITATIONS", {
                size: 11.5,
                weight: 700,
                color: C.leaf,
                letterSpacing: 1.4,
              }),
              spacer(SPACE.sm),
              row(
                [
                  icon("warning", { size: 14, color: C.warning }),
                  spacer(1, 6),
                  txt("The price used for DAP is demonstration data, not a verified market price. The price used for MOP is demonstration data, not a verified market price. The price used for Urea is demonstration data, not a verified market price.", {
                    size: 12.5,
                    color: C.charcoal,
                    width: 272,
                    lineHeight: 145,
                  }),
                ],
                { width: 294 }
              ),
              spacer(SPACE.sm),
              row(
                [
                  icon("warning", { size: 14, color: C.warning }),
                  spacer(1, 6),
                  txt("Recommendations depend on soil tests, variety, weather and local conditions. Confirm rates with a qualified agronomist or your local agricultural extension service.", {
                    size: 12.5,
                    color: C.charcoal,
                    width: 272,
                    lineHeight: 145,
                  }),
                ],
                { width: 294 }
              ),
            ],
            { padding: SPACE.xl }
          ),
          spacer(SPACE.lg),
          button("Export PDF", { icon: "pdf" }),
          spacer(SPACE.md),
          button("Share as text", { variant: "secondary", icon: "share" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function settingsSection(title, node) {
  return col(
    [
      txt(title, { size: 14, weight: 600, color: C.charcoal }),
      spacer(SPACE.sm),
      node,
      spacer(SPACE.lg),
    ],
    { width: CONTENT_W, gap: 0 }
  );
}

function buildSettings() {
  return screen("Settings", {
    children: [
      appBar("Settings"),
      body(
        [
          settingsSection(
            "Preferred area unit",
            wrapRow([chipNode("Square metres", false), chipNode("Ares", false), chipNode("Hectares", true), chipNode("Acres", false)], { gap: 6 })
          ),
          settingsSection("Preferred weight unit", wrapRow([chipNode("kg", true), chipNode("lb", false)], { gap: 6 })),
          settingsSection(
            "Currency",
            wrapRow([chipNode("RWF", true), chipNode("USD", false), chipNode("KSh", false), chipNode("USh", false), chipNode("TSh", false), chipNode("GH¢", false)], { gap: 6 })
          ),
          settingsSection(
            "Language",
            col(
              [
                wrapRow([chipNode("English", true), chipNode("Kinyarwanda", false)], { gap: 6 }),
                spacer(SPACE.xs),
                txt("Kinyarwanda is partially translated. Untranslated items stay in English.", {
                  size: 11.5,
                  color: C.secondary,
                  width: CONTENT_W,
                }),
              ],
              { gap: 0 }
            )
          ),
          settingsSection(
            "Text size",
            wrapRow([chipNode("Standard", true), chipNode("Large", false), chipNode("Very large", false)], { gap: 6 })
          ),
          txt("Storage and sync", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          card(
            [
              row(
                [
                  icon("phone", { size: 20, color: C.forest }),
                  spacer(1, SPACE.sm),
                  txt("Local storage is active. Your records live on this device.", {
                    size: 14,
                    color: C.charcoal,
                    width: 250,
                    lineHeight: 145,
                  }),
                ],
                { width: 294 }
              ),
              spacer(SPACE.sm),
              txt("No changes waiting.", { size: 12.5, color: C.secondary }),
              spacer(SPACE.md),
              button("Sync now", { variant: "secondary", icon: "sync", width: 294 }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          txt("Account information", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          card(
            [
              keyValue("Name", "Demo farm", { width: 294 }),
              keyValue("Email", "demo@harvestiq.local", { width: 294 }),
              keyValue("Account", "Demonstration data", { width: 294 }),
              spacer(SPACE.md),
              button("Edit", { variant: "secondary", icon: "edit", width: 294 }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          txt("Export data", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          card(
            [
              txt("Every calculation, plot, application and season is exported as readable JSON.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
              spacer(SPACE.md),
              button("Export data", { variant: "secondary", icon: "share", width: 294 }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          callout("Your records, your account details and your password hash stay on this device. Nothing is uploaded anywhere by this installation."),
          spacer(SPACE.lg),
          card(
            [
              brandLockup(30, { showBackground: false }),
              spacer(SPACE.sm),
              txt("Grow smarter. Feed your soil. Harvest more.", { size: 12.5, color: C.charcoal }),
              spacer(SPACE.sm),
              txt("HARVESTIQ plans fertiliser for smallholder plots. Every recommendation is guidance built from the crop data and prices in your library, and should be confirmed with a soil test and a local agricultural extension officer.", {
                size: 14,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          button("Sign out", { icon: "logout" }),
          spacer(SPACE.md),
          centered(txt("Delete account and records", { size: 15, weight: 600, color: C.danger, align: "CENTER" })),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function helpCard(title, bodyText, iconName) {
  return card(
    [
      row(
        [icon(iconName, { size: 20, color: C.forest }), spacer(1, SPACE.sm), txt(title, { size: 14, weight: 600, color: C.charcoal, width: 260 })],
        { width: 294, align: "CENTER" }
      ),
      spacer(SPACE.sm),
      txt(bodyText, { size: 14, color: C.charcoal, width: 294, lineHeight: 160 }),
    ],
    { padding: SPACE.lg }
  );
}

function buildHelp() {
  return screen("Help", {
    children: [
      appBar("Help and information"),
      body(
        [
          helpCard(
            "How HARVESTIQ works",
            "You give the plot size and the crop. HARVESTIQ multiplies the nutrient targets by your area, chooses the products from your library that cover each nutrient, rounds bags up to whole bags and estimates the cost.",
            "calculate"
          ),
          spacer(SPACE.md),
          helpCard(
            "Units used",
            "Areas are converted internally to hectares. One hectare is 10,000 square metres, one are is 100 square metres and one acre is about 4,046.86 square metres.",
            "ruler"
          ),
          spacer(SPACE.md),
          helpCard(
            "Reading an NPK label",
            "A bag labelled 46-0-0 is 46 percent nitrogen, no phosphate and no potash. Values shown as P2O5 and K2O are the oxide forms used on fertiliser labels, not elemental phosphorus and potassium.",
            "grain"
          ),
          spacer(SPACE.md),
          helpCard(
            "Whole bags and leftovers",
            "Shops sell whole bags. HARVESTIQ rounds the number of bags up, shows the exact quantity your plot needs and how much you keep as a reserve.",
            "bag"
          ),
          spacer(SPACE.md),
          helpCard(
            "Limits of this guidance",
            "Recommendations depend on soil tests, variety, weather and local conditions. Use HARVESTIQ to plan and budget, then confirm rates with a qualified agronomist or your local agricultural extension service.",
            "shield"
          ),
          spacer(SPACE.md),
          helpCard(
            "Demonstration data",
            "Crops, prices and sample records labelled as demonstration data exist so you can explore the app. Edit them to match your own farm before relying on them.",
            "flask"
          ),
          spacer(SPACE.md),
          callout("HARVESTIQ plans fertiliser for smallholder plots. Every recommendation is guidance built from the crop data and prices in your library, and should be confirmed with a soil test and a local agricultural extension officer.", "earth"),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildReminders() {
  return screen("Reminders", {
    children: [
      appBar("Reminders"),
      body(
        [
          card(
            [
              row(
                [
                  icon("bell", { size: 20, color: C.forest }),
                  spacer(1, SPACE.sm),
                  txt("Reminders", { size: 14, weight: 600, color: C.charcoal, width: 220 }),
                  switchControl(true),
                ],
                { width: 294, align: "CENTER" }
              ),
              spacer(SPACE.xs),
              txt("This installation lists reminders inside the app only. Scheduling notifications on the device needs a notification service that has not been configured here.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.md, color: C.cream }
          ),
          spacer(SPACE.lg),
          callout("Reminders are shown inside the app. Device notifications need a notification service that is not configured here, so nothing is promised outside the app.", "info"),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  icon("bell", { size: 20, color: C.leaf }),
                  spacer(1, SPACE.md),
                  col(
                    [
                      txt("Kibuye hill plot · Urea 46-0-0", { size: 14, weight: 600, color: C.charcoal, width: 240 }),
                      txt("Saturday 7 Nov · Top dressing at eight weeks", { size: 12.5, color: C.secondary, width: 240 }),
                    ],
                    { width: 240, gap: 2 }
                  ),
                  icon("check", { size: 20, color: C.leaf }),
                ],
                { width: 294, align: "CENTER" }
              ),
            ],
            { padding: SPACE.md }
          ),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function moreTile(iconName, label, trailing) {
  return frame({
    name: "More/" + label,
    width: CONTENT_W,
    height: 56,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    axis: "HORIZONTAL",
    align: "CENTER",
    paddingLeft: SPACE.lg,
    paddingRight: SPACE.md,
    gap: SPACE.md,
    children: [
      icon(iconName, { size: 21, color: C.forest }),
      txt(label, { size: 14, weight: 600, color: C.charcoal, width: 220 }),
      txt(trailing || "", { size: 13, weight: 600, color: C.secondary }),
      icon("chevron", { size: 20, color: C.tertiary }),
    ],
  });
}

function buildMore() {
  return screen("More", {
    nav: 4,
    children: [
      body(
        [
          heading("More", 26, { weight: 700 }),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  frame({
                    width: 52,
                    height: 52,
                    fill: C.forest,
                    radius: RADIUS.pill,
                    justify: "CENTER",
                    align: "CENTER",
                    children: [txt("DF", { size: 16, weight: 700, color: C.white })],
                  }),
                  spacer(1, SPACE.md),
                  col(
                    [
                      txt("Demo farm", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
                      txt("demo@harvestiq.local", { size: 12.5, color: C.secondary, width: 130 }),
                    ],
                    { width: 130, gap: 2 }
                  ),
                  spacer(1, 1),
                  badgeNode("Demonstration data", "neutral"),
                ],
                { width: 326, align: "CENTER" }
              ),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.xl),
          txt("Libraries", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          moreTile("bag", "Fertiliser library", "6"),
          spacer(SPACE.sm),
          moreTile("leaf", "Crop library", "6"),
          spacer(SPACE.lg),
          txt("Records", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          moreTile("history", "Application history", "2"),
          spacer(SPACE.sm),
          moreTile("calculate", "Calculation history", "1"),
          spacer(SPACE.sm),
          moreTile("chart", "Seasons and yield", "2"),
          spacer(SPACE.sm),
          moreTile("bell", "Reminders", ""),
          spacer(SPACE.lg),
          txt("Application", { size: 14, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          moreTile("sliders", "Settings", ""),
          spacer(SPACE.sm),
          moreTile("info", "Help and information", ""),
          spacer(SPACE.xl),
          card(
            [
              brandLockup(30, { showBackground: false }),
              spacer(SPACE.sm),
              txt("Grow smarter. Feed your soil. Harvest more.", { size: 12.5, color: C.charcoal }),
              spacer(SPACE.xs),
              txt("HARVESTIQ plans fertiliser for smallholder plots. Every recommendation is guidance built from the crop data and prices in your library, and should be confirmed with a soil test and a local agricultural extension officer.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg, color: C.cream }
          ),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildEmptyStates() {
  return frame({
    name: "Interface states",
    width: SCREEN_W,
    fill: C.ivory,
    padding: PAGE_PAD,
    gap: 0,
    children: [
      heading("Empty and warning states", 22, { weight: 700, width: CONTENT_W }),
      spacer(SPACE.sm),
      txt("The same components used inside the application when a list has no records yet.", {
        size: 12.5,
        color: C.secondary,
        width: CONTENT_W,
        lineHeight: 145,
      }),
      spacer(SPACE.lg),
      emptyState("No calculations yet", "Your saved plans will appear here with their products and estimated cost.", {
        icon: "calculate",
        compact: true,
      }),
      spacer(SPACE.md),
      emptyState("Nothing scheduled yet", "Save a fertiliser calculation and HARVESTIQ builds the application schedule for you.", {
        icon: "event",
        action: "New calculation",
        compact: true,
      }),
      spacer(SPACE.md),
      emptyState("No products in your library", "Add at least one fertiliser product to continue.", {
        icon: "bag",
        compact: true,
      }),
      spacer(SPACE.md),
      callout("Some products have no price, so the total is incomplete.", "warning"),
      spacer(SPACE.md),
      callout("Products use different currencies, so totals are shown per currency.", "info"),
      spacer(SPACE.lg),
      card(
        [
          row(
            [
              icon("warning", { size: 18, color: C.warning }),
              spacer(1, SPACE.sm),
              txt("Points to review", { size: 14, weight: 600, color: C.warning }),
            ],
            { width: 294 }
          ),
          spacer(SPACE.sm),
          txt("The selected products could not cover the nutrient targets. Review the products in your library.", {
            size: 12.5,
            color: C.charcoal,
            width: 294,
            lineHeight: 145,
          }),
        ],
        { padding: SPACE.md, color: C.warningSoft, border: C.warningSoft }
      ),
    ],
  });
}
