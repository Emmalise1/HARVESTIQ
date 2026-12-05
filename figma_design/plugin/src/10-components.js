const MASTER = { badges: {}, chips: {}, buttons: {} };

function masterComponent(name, options) {
  const node = figma.createComponent();
  node.name = name;
  node.fills = options.fill ? [paint(options.fill)] : [];
  if (options.stroke) {
    node.strokes = [paint(options.stroke)];
    node.strokeWeight = 1;
    node.strokeAlign = "INSIDE";
  }
  node.cornerRadius = options.radius == null ? 0 : options.radius;
  node.layoutMode = options.axis || "HORIZONTAL";
  node.primaryAxisSizingMode = "AUTO";
  node.counterAxisSizingMode = "AUTO";
  node.paddingTop = options.padY == null ? 0 : options.padY;
  node.paddingBottom = options.padY == null ? 0 : options.padY;
  node.paddingLeft = options.padX == null ? 0 : options.padX;
  node.paddingRight = options.padX == null ? 0 : options.padX;
  node.itemSpacing = options.gap || 0;
  node.counterAxisAlignItems = options.align || "CENTER";
  node.primaryAxisAlignItems = options.justify || "MIN";
  for (const child of options.children || []) node.appendChild(child);
  return node;
}

function createChipMaster(selected) {
  return masterComponent(selected ? "Chip / Selected" : "Chip / Default", {
    fill: selected ? C.forest : C.white,
    stroke: selected ? C.forest : C.border,
    radius: RADIUS.pill,
    padY: 8,
    padX: 14,
    children: [
      txt("Chip", {
        size: 13,
        weight: 600,
        color: selected ? C.white : C.charcoal,
        name: "Label",
      }),
    ],
  });
}

function createBadgeMaster(name, fg, bg) {
  return masterComponent(name, {
    fill: bg,
    radius: RADIUS.sm,
    padY: 4,
    padX: 8,
    children: [txt("Badge", { size: 11.5, weight: 700, color: fg, name: "Label" })],
  });
}

function createButtonMaster(name, options) {
  return masterComponent(name, {
    fill: options.bg,
    stroke: options.stroke,
    radius: RADIUS.md,
    padY: 17,
    padX: 24,
    gap: 8,
    justify: "CENTER",
    children: [
      options.icon ? icon(options.icon, { size: 20, color: options.fg }) : frame({ width: 1, height: 1 }),
      txt("Button", {
        size: 15,
        weight: 600,
        color: options.fg,
        name: "Label",
        align: "CENTER",
      }),
    ],
  });
}

function createInputMaster() {
  return masterComponent("Field / Default", {
    fill: C.white,
    stroke: C.border,
    radius: RADIUS.md,
    padY: 15,
    padX: 16,
    children: [
      txt("you@example.com", {
        size: 16,
        color: C.tertiary,
        name: "Input value",
      }),
    ],
  });
}

function createCardMaster() {
  return masterComponent("Card / Standard", {
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    axis: "VERTICAL",
    padY: 16,
    padX: 16,
    gap: 8,
    children: [
      txt("Card title", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
      txt("Supporting content sits inside a white card with a one pixel divider border and twenty pixel radius.", {
        size: 13,
        color: C.secondary,
        width: 296,
        lineHeight: 145,
      }),
    ],
  });
}

function componentTile(master, caption, width) {
  return col(
    [
      txt(caption, { size: 11.5, weight: 600, color: C.secondary }),
      spacer(SPACE.sm),
      master,
    ],
    { width: width || 260, gap: 0, name: "Tile/" + caption }
  );
}

function buildComponents(page) {
  MASTER.chips.default = createChipMaster(false);
  MASTER.chips.selected = createChipMaster(true);

  MASTER.badges.success = createBadgeMaster("Badge / Success", C.leaf, C.limeSoft);
  MASTER.badges.demo = createBadgeMaster("Badge / Demonstration", C.terracotta, C.terracottaSoft);
  MASTER.badges.neutral = createBadgeMaster("Badge / Neutral", C.secondary, C.cream);
  MASTER.badges.warning = createBadgeMaster("Badge / Warning", C.warning, C.warningSoft);
  MASTER.badges.danger = createBadgeMaster("Badge / Danger", C.danger, C.dangerSoft);
  MASTER.badges.info = createBadgeMaster("Badge / Info", C.info, C.infoSoft);
  MASTER.badges.forest = createBadgeMaster("Badge / Forest", C.forest, C.sage);

  MASTER.buttons.primary = createButtonMaster("Button / Primary", {
    bg: C.forest,
    fg: C.white,
  });
  MASTER.buttons.secondary = createButtonMaster("Button / Secondary", {
    bg: C.white,
    fg: C.forest,
    stroke: C.forest,
  });
  MASTER.buttons.lime = createButtonMaster("Button / Lime", {
    bg: C.lime,
    fg: C.forest,
    icon: "calculate",
  });
  MASTER.buttons.danger = createButtonMaster("Button / Destructive", {
    bg: C.danger,
    fg: C.white,
  });

  const inputMaster = createInputMaster();
  const cardMaster = createCardMaster();

  const board = frame({
    name: "HARVESTIQ component library",
    width: 1240,
    fill: C.ivory,
    padding: 48,
    gap: 40,
    children: [
      col(
        [
          txt("Reusable components", { kind: "heading", weight: 800, size: 36, color: C.charcoal }),
          spacer(SPACE.sm),
          txt(
            "Main components used across the design. Screens use instances of the chip and badge components; buttons, fields and cards are built from the same auto-layout rules so their content stays editable.",
            { size: 14, color: C.secondary, width: 900, lineHeight: 155 }
          ),
        ],
        { gap: 0 }
      ),
    ],
  });
  page.appendChild(board);

  const sections = [];

  const buttonSection = frame({
    name: "Components / Buttons",
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 24,
    gap: 16,
    children: [
      txt("Buttons", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
      txt("Height 54 dp, 14 dp radius, 24 dp horizontal padding, Manrope label.", {
        size: 12.5,
        color: C.secondary,
      }),
      frame({
        name: "Button variants",
        width: 1096,
        axis: "HORIZONTAL",
        gap: 16,
        children: [
          componentTile(MASTER.buttons.primary, "Primary", 250),
          componentTile(MASTER.buttons.secondary, "Secondary", 250),
          componentTile(MASTER.buttons.lime, "Lime action", 250),
          componentTile(MASTER.buttons.danger, "Destructive", 250),
        ],
      }),
    ],
  });
  board.appendChild(buttonSection);
  sections.push(buttonSection);

  const chipSection = frame({
    name: "Components / Chips and badges",
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 24,
    gap: 16,
    children: [
      txt("Chips and badges", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
      txt("Choice chips switch between white and forest. Status badges are 8 dp radius with 700 weight labels.", {
        size: 12.5,
        color: C.secondary,
      }),
      frame({
        name: "Chip variants",
        width: 1096,
        axis: "HORIZONTAL",
        gap: 12,
        children: [
          componentTile(MASTER.chips.default, "Chip / Default", 160),
          componentTile(MASTER.chips.selected, "Chip / Selected", 160),
        ],
      }),
      frame({
        name: "Badge variants",
        width: 1096,
        axis: "HORIZONTAL",
        gap: 12,
        wrap: true,
        children: [
          componentTile(MASTER.badges.success, "Success", 150),
          componentTile(MASTER.badges.demo, "Demonstration", 170),
          componentTile(MASTER.badges.neutral, "Neutral", 150),
          componentTile(MASTER.badges.warning, "Warning", 150),
          componentTile(MASTER.badges.danger, "Danger", 150),
          componentTile(MASTER.badges.info, "Info", 150),
          componentTile(MASTER.badges.forest, "Forest", 150),
        ],
      }),
    ],
  });
  board.appendChild(chipSection);
  sections.push(chipSection);

  const fieldSection = frame({
    name: "Components / Inputs",
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 24,
    gap: 16,
    children: [
      txt("Input fields", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
      txt("Filled white fields, 1 dp border, 14 dp radius, 16 dp inner padding. Focus uses a 1.6 dp forest border.", {
        size: 12.5,
        color: C.secondary,
      }),
      frame({
        name: "Input states",
        width: 1096,
        axis: "HORIZONTAL",
        gap: 24,
        children: [
          componentTile(inputMaster, "Default", 250),
          componentTile(
            inputBox("0.5", {
              suffix: "ha",
              textWidth: 150,
              width: 250,
            }),
            "Number with suffix",
            250
          ),
          componentTile(
            inputBox("Search the library", {
              placeholder: true,
              icon: "search",
              textWidth: 140,
              width: 250,
            }),
            "Search",
            250
          ),
          componentTile(
            inputBox("Not a valid email", {
              error: true,
              textWidth: 180,
              width: 250,
            }),
            "Error",
            250
          ),
        ],
      }),
    ],
  });
  board.appendChild(fieldSection);
  sections.push(fieldSection);

  const cardSection = frame({
    name: "Components / Cards",
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 24,
    gap: 16,
    children: [
      txt("Cards and containers", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
      txt("20 dp radius, 1 dp divider border, 16-24 dp padding. Metric cards share a 12 dp gutter.", {
        size: 12.5,
        color: C.secondary,
      }),
      frame({
        name: "Card examples",
        width: 1096,
        axis: "HORIZONTAL",
        gap: 24,
        children: [
          componentTile(cardMaster, "Standard card", 320),
          componentTile(
            metricCard("Cultivated area", "0.87 ha", {
              icon: "ruler",
              caption: "Hectares",
              accent: C.terracotta,
              width: 250,
            }),
            "Metric card",
            260
          ),
          componentTile(
            emptyState("No plots yet", "Create your first plot with its size and crop, then calculate fertiliser for it.", {
              icon: "grid",
              width: 320,
              action: "Add plot",
            }),
            "Empty state",
            340
          ),
        ],
      }),
    ],
  });
  board.appendChild(cardSection);
  sections.push(cardSection);

  const iconSection = frame({
    name: "Components / Icons",
    width: 1144,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    padding: 24,
    gap: 16,
    children: [
      txt("Icon set", { kind: "heading", weight: 700, size: 19, color: C.charcoal }),
      txt("Twenty-four pixel stroke icons at 1.8 dp, drawn as editable vectors. Interface icons use forest, leaf or secondary.", {
        size: 12.5,
        color: C.secondary,
      }),
    ],
  });
  const iconNames = [
    "home", "grid", "calculate", "event", "menu", "bell", "sliders", "search",
    "calendar", "check", "plus", "close", "leaf", "grain", "bag", "chart",
    "history", "edit", "share", "pdf", "warning", "info", "trash", "archive",
    "sort", "location", "ruler", "task", "clock", "cloud", "phone", "sync",
    "logout", "sparkle", "eye", "test", "flask", "drop", "shield", "arrow_up",
  ];
  const iconCells = [];
  for (const name of iconNames) {
    iconCells.push(
      col(
        [
          frame({
            width: 56,
            height: 56,
            fill: C.cream,
            radius: RADIUS.md,
            axis: "HORIZONTAL",
            justify: "CENTER",
            align: "CENTER",
            children: [icon(name, { size: 22, color: C.forest })],
          }),
          spacer(6),
          txt(name, { size: 10, color: C.secondary, align: "CENTER" }),
        ],
        { width: 80, gap: 0, align: "CENTER" }
      )
    );
  }
  iconSection.appendChild(
    frame({
      name: "Icon grid",
      width: 1096,
      axis: "HORIZONTAL",
      gap: 12,
      wrap: true,
      children: iconCells,
    })
  );
  board.appendChild(iconSection);
  sections.push(iconSection);

  return board;
}
