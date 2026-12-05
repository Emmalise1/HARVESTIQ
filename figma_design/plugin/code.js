const SCREEN_W = 390;
const SCREEN_H = 844;
const PAGE_PAD = 16;
const CONTENT_W = SCREEN_W - PAGE_PAD * 2;

const C = {
  forest: "#153D2E",
  midnight: "#102B23",
  leaf: "#2F7D4A",
  leafDark: "#256639",
  lime: "#B9D96B",
  limeSoft: "#E6F0CB",
  ivory: "#F8F6EF",
  cream: "#F1EEE4",
  sage: "#DCE7D7",
  charcoal: "#252D28",
  terracotta: "#C87955",
  terracottaSoft: "#F3E2D8",
  white: "#FFFFFF",
  secondary: "#6B7A70",
  tertiary: "#8C9A91",
  divider: "#E5E1D5",
  border: "#DCD7C8",
  warning: "#B77A10",
  warningSoft: "#F7EBD2",
  danger: "#B4432F",
  dangerSoft: "#F6E1DB",
  infoSoft: "#DFE9F3",
  info: "#3A6186",
};

const SPACE = { xs: 4, sm: 8, md: 12, lg: 16, xl: 24, xxl: 32, xxxl: 48 };
const RADIUS = { sm: 8, md: 14, lg: 20, xl: 28, pill: 999 };
const FONT_FAMILIES = { heading: "Manrope", body: "Inter" };
const AVAILABLE_FONTS = {};

function rgb(hex) {
  const value = hex.replace("#", "");
  return {
    r: parseInt(value.slice(0, 2), 16) / 255,
    g: parseInt(value.slice(2, 4), 16) / 255,
    b: parseInt(value.slice(4, 6), 16) / 255,
  };
}

function paint(hex, opacity) {
  const color = rgb(hex);
  color.a = opacity == null ? 1 : opacity;
  return { type: "SOLID", color };
}

function gradient(from, to) {
  return {
    type: "GRADIENT_LINEAR",
    gradientTransform: [
      [0, 1, 0],
      [-1, 0, 0],
    ],
    gradientStops: [
      { position: 0, color: { ...rgb(from), a: 1 } },
      { position: 1, color: { ...rgb(to), a: 1 } },
    ],
  };
}

function shadow(hex, alpha, blur, y) {
  return {
    type: "DROP_SHADOW",
    color: { ...rgb(hex), a: alpha },
    offset: { x: 0, y: y },
    radius: blur,
    spread: 0,
    visible: true,
    blendMode: "NORMAL",
  };
}

async function loadFonts() {
  const specs = {
    Manrope: ["ExtraBold", "Bold", "SemiBold", "Semi Bold", "Medium", "Regular"],
    Inter: ["Regular", "Medium", "SemiBold", "Semi Bold", "Bold"],
  };
  for (const family of Object.keys(specs)) {
    for (const style of specs[family]) {
      try {
        await figma.loadFontAsync({ family, style });
        AVAILABLE_FONTS[family + "|" + style] = true;
      } catch (error) {
        AVAILABLE_FONTS[family + "|" + style] = false;
      }
    }
  }
}

function availableFont(family, styles) {
  for (const style of styles) {
    if (AVAILABLE_FONTS[family + "|" + style]) return { family, style };
  }
  return null;
}

function fontName(kind, weight) {
  const family = kind === "heading" ? "Manrope" : "Inter";
  const style =
    weight >= 700
      ? family === "Manrope"
        ? "ExtraBold"
        : "Bold"
      : weight >= 600
        ? "SemiBold"
        : weight >= 500
          ? "Medium"
          : "Regular";
  const sameStyles = [style];
  if (weight >= 700) sameStyles.push("Bold", "SemiBold", "Semi Bold", "Medium", "Regular");
  else if (weight >= 600) sameStyles.push("Semi Bold", "SemiBold", "Bold", "Medium", "Regular");
  else if (weight >= 500) sameStyles.push("Medium", "Regular", "SemiBold", "Semi Bold");
  else sameStyles.push("Regular", "Medium", "SemiBold", "Semi Bold");
  const sameFamily = availableFont(family, sameStyles);
  if (sameFamily) return sameFamily;
  const interStyles =
    weight >= 700
      ? ["Bold", "SemiBold", "Semi Bold", "Medium", "Regular"]
      : ["SemiBold", "Semi Bold", "Medium", "Regular"];
  const fallback = availableFont("Inter", interStyles);
  if (fallback) return fallback;
  throw new Error("No usable text font is available. Install Inter or enable it in Figma, then run the plugin again.");
}

function txt(value, options = {}) {
  const node = figma.createText();
  const weight = options.weight || 400;
  node.fontName = fontName(options.kind || "body", weight);
  node.characters = String(value);
  node.fontSize = options.size || 14;
  node.fills = [paint(options.color || C.charcoal)];
  if (options.lineHeight) {
    node.lineHeight = { unit: "PERCENT", value: options.lineHeight };
  }
  if (options.letterSpacing != null) {
    node.letterSpacing = { unit: "PIXELS", value: options.letterSpacing };
  }
  if (options.align) node.textAlignHorizontal = options.align;
  node.textAutoResize = "WIDTH_AND_HEIGHT";
  if (options.width) {
    node.textAutoResize = "HEIGHT";
    node.resize(options.width, node.height);
  }
  node.name = options.name || (options.width ? "Text" : "Label");
  return node;
}

function heading(value, size, options = {}) {
  return txt(value, {
    kind: "heading",
    weight: options.weight || 800,
    size: size,
    lineHeight: options.lineHeight || 120,
    letterSpacing: options.letterSpacing,
    color: options.color,
    width: options.width,
    align: options.align,
    name: options.name,
  });
}

function frame(options = {}) {
  const node = figma.createFrame();
  node.name = options.name || "Frame";
  node.fills = options.fill ? [paint(options.fill, options.fillOpacity)] : [];
  if (options.gradient) node.fills = [options.gradient];
  if (options.stroke) {
    node.strokes = [paint(options.stroke, options.strokeOpacity)];
    node.strokeWeight = options.strokeWeight || 1;
    node.strokeAlign = "INSIDE";
  }
  if (options.radius != null) node.cornerRadius = options.radius;
  if (options.clip) node.clipsContent = true;
  if (options.shadow) node.effects = [shadow(C.forest, 0.08, 18, 6)];

  const axis = options.axis || "VERTICAL";
  node.layoutMode = axis;
  const width = options.width;
  const height = options.height;

  if (axis === "HORIZONTAL") {
    if (width || height) node.resize(width || node.width, height || node.height);
    node.primaryAxisSizingMode = width ? "FIXED" : "AUTO";
    node.counterAxisSizingMode = height ? "FIXED" : "AUTO";
  } else {
    node.resize(width || node.width, height || 10);
    node.counterAxisSizingMode = width ? "FIXED" : "AUTO";
    node.primaryAxisSizingMode = height ? "FIXED" : "AUTO";
  }

  const pad = options.padding || 0;
  node.paddingTop = options.paddingTop != null ? options.paddingTop : pad;
  node.paddingBottom = options.paddingBottom != null ? options.paddingBottom : pad;
  node.paddingLeft = options.paddingLeft != null ? options.paddingLeft : pad;
  node.paddingRight = options.paddingRight != null ? options.paddingRight : pad;
  node.itemSpacing = options.gap || 0;
  node.primaryAxisAlignItems = options.justify || "MIN";
  node.counterAxisAlignItems = options.align || "MIN";
  if (options.wrap) node.layoutWrap = "WRAP";

  for (const child of options.children || []) {
    node.appendChild(child);
  }
  return node;
}

function row(children, options = {}) {
  return frame({ ...options, axis: "HORIZONTAL", children: children });
}

function col(children, options = {}) {
  return frame({ ...options, axis: "VERTICAL", children: children });
}

function spacer(height, width) {
  return frame({ name: "Spacer", width: width || 1, height: height, gap: 0 });
}

function flexSpacer() {
  const node = frame({ name: "Flex spacer", width: 1, height: 1 });
  flexFill(node);
  return node;
}

function flexVertical(node) {
  try {
    node.layoutSizingVertical = "FILL";
  } catch (error) {}
}

function flexFill(node) {
  try {
    node.layoutSizingHorizontal = "FILL";
  } catch (error) {
    try {
      node.layoutAlign = "STRETCH";
    } catch (inner) {}
  }
}

function fillWidth(node) {
  try {
    node.layoutSizingHorizontal = "FILL";
  } catch (error) {
    try {
      node.layoutAlign = "STRETCH";
    } catch (inner) {}
  }
}

function rule(color, width) {
  return frame({
    name: "Divider",
    width: width || CONTENT_W,
    height: 1,
    fill: color || C.divider,
  });
}

function rect(width, height, options = {}) {
  const node = figma.createRectangle();
  node.name = options.name || "Shape";
  node.resize(width, height);
  node.fills = options.fill ? [paint(options.fill, options.fillOpacity)] : [];
  if (options.radius) node.cornerRadius = options.radius;
  if (options.stroke) {
    node.strokes = [paint(options.stroke)];
    node.strokeWeight = 1;
  }
  return node;
}

const ICONS = {
  back: '<path d="M15 5l-7 7 7 7"/><path d="M8 12h11"/>',
  forward: '<path d="M9 5l7 7-7 7"/><path d="M19 12H8"/>',
  chevron: '<path d="M9 6l6 6-6 6"/>',
  down: '<path d="M6 9l6 6 6-6"/>',
  up: '<path d="M6 15l6-6 6 6"/>',
  check: '<path d="M5 13l4 4L19 7"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  close: '<path d="M6 6l12 12M18 6L6 18"/>',
  search: '<circle cx="11" cy="11" r="6"/><path d="M20 20l-4.5-4.5"/>',
  calendar: '<rect x="4" y="6" width="16" height="14" rx="2"/><path d="M8 3v5M16 3v5M4 11h16"/>',
  bell: '<path d="M6 17h12l-1.5-2.5V10a4.5 4.5 0 00-9 0v4.5L6 17z"/><path d="M10 20h4"/>',
  bell_off: '<path d="M6 17h12l-1.5-2.5V10a4.5 4.5 0 00-6.7-4"/><path d="M3 3l18 18"/>',
  sliders: '<path d="M5 7h14M5 17h14"/><circle cx="9" cy="7" r="2"/><circle cx="15" cy="17" r="2"/>',
  grid: '<rect x="4" y="4" width="7" height="7" rx="1"/><rect x="13" y="4" width="7" height="7" rx="1"/><rect x="4" y="13" width="7" height="7" rx="1"/><rect x="13" y="13" width="7" height="7" rx="1"/>',
  calculate: '<rect x="5" y="3" width="14" height="18" rx="2"/><path d="M8 7h8M8 12h2M12 12h2M8 17h2M12 17h2M16 12h0M16 17h0"/>',
  event: '<rect x="4" y="5" width="16" height="15" rx="2"/><path d="M8 3v4M16 3v4M4 10h16M8 14h3M8 17h6"/>',
  menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
  leaf: '<path d="M20 4C10 4 4 9 4 16c0 2 1 4 3 4 7 0 13-6 13-16z"/><path d="M8 20c1-5 4-8 9-10"/>',
  grain: '<path d="M8 8h8l2 12H6L8 8z"/><path d="M8 8c0-2 2-3 4-3s4 1 4 3"/>',
  bag: '<path d="M5 8h14l-1.5 12h-11L5 8z"/><path d="M9 8V6a3 3 0 016 0v2"/>',
  chart: '<path d="M4 20h16"/><rect x="6" y="12" width="3" height="6" rx="1"/><rect x="11" y="8" width="3" height="10" rx="1"/><rect x="16" y="4" width="3" height="14" rx="1"/>',
  history: '<path d="M4 12a8 8 0 108-8"/><path d="M4 4v5h5"/><path d="M12 8v5l3 2"/>',
  edit: '<path d="M4 20h4L20 8l-4-4L4 16v4z"/><path d="M14 6l4 4"/>',
  share: '<circle cx="18" cy="6" r="2.5"/><circle cx="6" cy="12" r="2.5"/><circle cx="18" cy="18" r="2.5"/><path d="M8.2 10.8l7.6-3.6M8.2 13.2l7.6 3.6"/>',
  pdf: '<path d="M6 3h8l4 4v14H6V3z"/><path d="M14 3v5h5"/><path d="M9 14h6M9 17h4"/>',
  warning: '<path d="M12 4l9 16H3L12 4z"/><path d="M12 10v4M12 17h0"/>',
  info: '<circle cx="12" cy="12" r="8"/><path d="M12 11v5M12 8h0"/>',
  trash: '<path d="M5 7h14M9 7V5h6v2M7 7l1 13h8l1-13"/>',
  archive: '<rect x="4" y="5" width="16" height="4" rx="1"/><path d="M6 9v10h12V9"/><path d="M10 13h4"/>',
  sort: '<path d="M8 4v14M5 15l3 3 3-3"/><path d="M16 20V6M13 9l3-3 3 3"/>',
  location: '<path d="M12 21s7-6.2 7-11a7 7 0 10-14 0c0 4.8 7 11 7 11z"/><circle cx="12" cy="10" r="2.5"/>',
  ruler: '<rect x="3" y="8" width="18" height="8" rx="1"/><path d="M7 8v3M11 8v4M15 8v3M19 8v4"/>',
  task: '<rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8 12l3 3 5-6"/>',
  home: '<path d="M4 11l8-7 8 7"/><path d="M6 10v10h12V10"/>',
  clock: '<circle cx="12" cy="12" r="8"/><path d="M12 8v4l3 2"/>',
  cloud: '<path d="M7 18h10a4 4 0 000-8 6 6 0 00-11.5 2A3.5 3.5 0 007 18z"/>',
  phone: '<rect x="7" y="3" width="10" height="18" rx="2"/><path d="M10 18h4"/>',
  sync: '<path d="M20 12a8 8 0 01-13.7 5.7M4 12a8 8 0 0113.7-5.7"/><path d="M20 4v5h-5M4 20v-5h5"/>',
  logout: '<path d="M14 5H6v14h8"/><path d="M16 8l4 4-4 4M20 12h-9"/>',
  sparkle: '<path d="M12 4l1.8 5.2L19 11l-5.2 1.8L12 18l-1.8-5.2L5 11l5.2-1.8L12 4z"/>',
  eye: '<path d="M3 12s3.5-6 9-6 9 6 9 6-3.5 6-9 6-9-6-9-6z"/><circle cx="12" cy="12" r="2.5"/>',
  eye_off: '<path d="M3 3l18 18"/><path d="M10.5 6.3A9.8 9.8 0 0112 6c5.5 0 9 6 9 6a16 16 0 01-3 3.6M6.5 7.7A16 16 0 003 12s3.5 6 9 6c1.4 0 2.7-.4 3.8-1"/>',
  test: '<path d="M9 3h6M10 3v6l-5 9a2 2 0 001.8 3h10.4A2 2 0 0019 18l-5-9V3"/><path d="M8 15h8"/>',
  arrow_up: '<path d="M12 20V4M6 10l6-6 6 6"/>',
  drop: '<path d="M12 3c4 5 6 8 6 11a6 6 0 11-12 0c0-3 2-6 6-11z"/>',
  flask: '<path d="M9 3h6M10 3v6l-5 9a2 2 0 001.8 3h10.4A2 2 0 0019 18l-5-9V3"/>',
  shield: '<path d="M12 3l8 3v6c0 5-4 8-8 9-4-1-8-4-8-9V6l8-3z"/><path d="M9 12l2 2 4-4"/>',
  mail: '<rect x="3" y="5" width="18" height="14" rx="2"/><path d="M3 7l9 6 9-6"/>',
  lock: '<rect x="5" y="10" width="14" height="10" rx="2"/><path d="M8 10V7a4 4 0 018 0v3"/>',
  user: '<circle cx="12" cy="8" r="3.5"/><path d="M4 21c1-4 4-6 8-6s7 2 8 6"/>',
};

function icon(name, options = {}) {
  const size = options.size || 20;
  const color = options.color || C.forest;
  const body = ICONS[name] || ICONS.info;
  const svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="' +
    color +
    '" stroke-width="' +
    (options.stroke || 1.8) +
    '" stroke-linecap="round" stroke-linejoin="round">' +
    body +
    "</svg>";
  const node = figma.createNodeFromSvg(svg);
  node.name = "Icon/" + name;
  if (size !== 24) node.resize(size, size);
  return node;
}

function brandMark(size, options = {}) {
  const bg = options.background || C.forest;
  const mark = options.mark || C.lime;
  const showBg = options.showBackground !== false;
  const radius = Math.round(size * 0.24);
  const svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="' +
    size +
    '" height="' +
    size +
    '" viewBox="0 0 96 96">' +
    (showBg ? '<rect width="96" height="96" rx="' + radius + '" fill="' + bg + '"/>' : "") +
    '<path d="M22 68c9-15 22-23 38-24" stroke="' +
    mark +
    '" stroke-width="4" stroke-linecap="round" fill="none" opacity="0.45"/>' +
    '<path d="M49 76c0-16 1-30 2-42" stroke="' +
    mark +
    '" stroke-width="7" stroke-linecap="round" fill="none"/>' +
    '<path d="M50 48C36 39 25 31 22 19c15 0 27 9 31 23z" fill="' +
    mark +
    '"/>' +
    '<path d="M51 41c15-10 26-18 28-31-15 0-27 9-31 24z" fill="' +
    mark +
    '"/>' +
    "</svg>";
  const node = figma.createNodeFromSvg(svg);
  node.name = "Brand/Seedling mark";
  node.resize(size, size);
  return node;
}

function brandLockup(size, options = {}) {
  const wordColor = options.wordColor || C.charcoal;
  const showWordmark = options.showWordmark !== false;
  const children = [brandMark(size, options)];
  if (showWordmark) {
    children.push(spacer(1, options.gap == null ? 12 : options.gap));
    children.push(
      txt("HARVEST", {
        kind: "heading",
        weight: 800,
        size: size * 0.55,
        color: wordColor,
        letterSpacing: size * 0.045,
        name: "Wordmark",
      })
    );
    children.push(
      txt("IQ", {
        kind: "heading",
        weight: 800,
        size: size * 0.55,
        color: options.iqColor || C.leaf,
        letterSpacing: size * 0.045,
        name: "Wordmark accent",
      })
    );
  }
  return row(children, { name: "Brand/HARVESTIQ", gap: 0, align: "CENTER" });
}

function statusBar(dark) {
  const color = dark ? C.white : C.charcoal;
  const signal = row(
    [
      rect(3, 5, { fill: color, radius: 1, name: "Signal 1" }),
      rect(3, 7, { fill: color, radius: 1, name: "Signal 2" }),
      rect(3, 9, { fill: color, radius: 1, name: "Signal 3" }),
    ],
    { gap: 2, align: "MAX", name: "Signal" }
  );
  const battery = frame({
    name: "Battery",
    width: 22,
    height: 11,
    stroke: color,
    strokeOpacity: 0.7,
    radius: 3,
    padding: 2,
    axis: "HORIZONTAL",
    children: [rect(15, 5, { fill: color, radius: 1 })],
  });
  const batteryRow = row(
    [battery, rect(2, 4, { fill: color, fillOpacity: 0.7, radius: 1, name: "Battery tip" })],
    { gap: 2, align: "CENTER", name: "Battery group" }
  );
  return frame({
    name: "Status bar",
    width: SCREEN_W,
    height: 30,
    axis: "HORIZONTAL",
    justify: "SPACE_BETWEEN",
    align: "CENTER",
    paddingLeft: 22,
    paddingRight: 22,
    children: [
      txt("9:41", { size: 11, weight: 600, color: color, name: "Time" }),
      row([signal, batteryRow], { gap: 6, align: "CENTER", name: "Indicators" }),
    ],
  });
}

function appBar(title, options = {}) {
  const children = [];
  if (options.back !== false) {
    children.push(icon("back", { size: 22, color: options.dark ? C.white : C.charcoal }));
  } else {
    children.push(spacer(1, 6));
  }
  children.push(
    txt(title, {
      kind: "heading",
      weight: 700,
      size: 19,
      color: options.dark ? C.white : C.charcoal,
      name: "App bar title",
    })
  );
  children.push(spacer(1, 8));
  const right = options.action
    ? row([icon(options.action, { size: 21, color: options.dark ? C.white : C.charcoal })], {
        name: "Action",
      })
    : frame({ name: "Spacer", width: 1, height: 1 });
  children.push(right);
  return frame({
    name: "App bar",
    width: SCREEN_W,
    height: 56,
    axis: "HORIZONTAL",
    align: "CENTER",
    paddingLeft: PAGE_PAD,
    paddingRight: PAGE_PAD,
    gap: 12,
    children: children,
  });
}

function tabBar(labels, activeIndex) {
  const tabs = labels.map((label, index) =>
    col(
      [
        txt(label, {
          size: 13,
          weight: 600,
          color: index === activeIndex ? C.forest : C.secondary,
          name: "Tab label",
        }),
        spacer(1, 4),
        frame({
          name: "Indicator",
          width: 100,
          height: 2,
          radius: 2,
          fill: index === activeIndex ? C.forest : C.ivory,
        }),
      ],
      { gap: 8, align: "CENTER", paddingTop: 12, width: 100 }
    )
  );
  return col(
    [
      row(tabs, {
        gap: 4,
        width: SCREEN_W,
        paddingLeft: PAGE_PAD,
        paddingRight: PAGE_PAD,
        justify: "MIN",
        name: "Tabs",
      }),
      rule(),
    ],
    { name: "Tab bar" }
  );
}

function body(children, options = {}) {
  return frame({
    name: "Body",
    width: SCREEN_W,
    paddingLeft: options.paddingLeft != null ? options.paddingLeft : PAGE_PAD,
    paddingRight: options.paddingRight != null ? options.paddingRight : PAGE_PAD,
    paddingTop: options.paddingTop != null ? options.paddingTop : PAGE_PAD,
    paddingBottom: options.paddingBottom != null ? options.paddingBottom : SPACE.xxl,
    gap: options.gap || 0,
    children: children,
  });
}

function screen(name, options = {}) {
  const children = [];
  if (options.statusBar !== false) children.push(statusBar(options.dark));
  const inner = options.children || [];
  for (const child of inner) children.push(child);
  if (options.nav != null) {
    const fill = frame({ name: "Flex space", width: SCREEN_W, height: 1 });
    flexVertical(fill);
    children.push(fill);
    children.push(bottomNavigation(options.nav));
  }
  const node = frame({
    name: name,
    width: SCREEN_W,
    fill: options.fill || (options.dark ? C.midnight : C.ivory),
    gap: 0,
    children: children,
  });
  if (options.height) {
    node.resize(SCREEN_W, options.height);
    node.primaryAxisSizingMode = "FIXED";
  } else if (node.height < SCREEN_H) {
    node.resize(SCREEN_W, SCREEN_H);
    node.primaryAxisSizingMode = "FIXED";
  }
  return node;
}

function card(children, options = {}) {
  const node = frame({
    name: options.name || "Card",
    width: options.width || CONTENT_W,
    fill: options.color || C.white,
    radius: options.radius == null ? RADIUS.lg : options.radius,
    stroke: options.stroke === false ? null : options.border || C.divider,
    padding: options.padding == null ? SPACE.lg : options.padding,
    gap: options.gap || 0,
    children: children,
    clip: options.clip,
    align: options.align,
  });
  if (options.shadow) node.effects = [shadow(C.forest, 0.08, 18, 6)];
  if (options.align) node.counterAxisAlignItems = options.align;
  return node;
}

function sectionHeader(title, options = {}) {
  const left = [];
  left.push(
    txt(title, {
      kind: "heading",
      weight: 700,
      size: 19,
      color: C.charcoal,
      width: options.action ? 250 : CONTENT_W,
      name: "Section title",
    })
  );
  if (options.subtitle) {
    left.push(spacer(1, 2));
    left.push(
      txt(options.subtitle, {
        size: 12.5,
        color: C.secondary,
        width: options.action ? 250 : CONTENT_W,
        lineHeight: 145,
      })
    );
  }
  const children = [
    col(left, { gap: 0, width: options.action ? 250 : CONTENT_W }),
  ];
  if (options.action) {
    children.push(
      txt(options.action, { size: 15, weight: 600, color: C.forest, name: "Text button" })
    );
  }
  return frame({
    name: "Section header",
    width: CONTENT_W,
    axis: "HORIZONTAL",
    justify: "SPACE_BETWEEN",
    align: "MAX",
    paddingBottom: SPACE.md,
    children: children,
  });
}

function badge(label, tone) {
  const tones = {
    success: [C.leaf, C.limeSoft],
    demo: [C.terracotta, C.terracottaSoft],
    neutral: [C.secondary, C.cream],
    warning: [C.warning, C.warningSoft],
    danger: [C.danger, C.dangerSoft],
    info: [C.info, C.infoSoft],
    forest: [C.forest, C.sage],
  };
  const pair = tones[tone] || tones.neutral;
  return frame({
    name: "Badge/" + label,
    fill: pair[1],
    radius: RADIUS.sm,
    paddingTop: 4,
    paddingBottom: 4,
    paddingLeft: 8,
    paddingRight: 8,
    axis: "HORIZONTAL",
    gap: 4,
    align: "CENTER",
    children: [txt(label, { size: 11.5, weight: 700, color: pair[0], name: "Label" })],
  });
}

function chip(label, selected) {
  return frame({
    name: "Chip/" + label,
    fill: selected ? C.forest : C.white,
    stroke: selected ? C.forest : C.border,
    radius: RADIUS.pill,
    paddingTop: 8,
    paddingBottom: 8,
    paddingLeft: 14,
    paddingRight: 14,
    axis: "HORIZONTAL",
    align: "CENTER",
    children: [
      txt(label, {
        size: 13,
        weight: 600,
        color: selected ? C.white : C.charcoal,
        name: "Label",
      }),
    ],
  });
}

function chipWithIcon(label, selected, iconName) {
  return row(
    [
      icon(iconName, { size: 16, color: selected ? C.white : C.forest }),
      txt(label, {
        size: 13,
        weight: 600,
        color: selected ? C.white : C.charcoal,
      }),
    ],
    {
      name: "Chip/" + label,
      fill: selected ? C.forest : C.white,
      stroke: selected ? C.forest : C.border,
      radius: RADIUS.pill,
      paddingTop: 8,
      paddingBottom: 8,
      paddingLeft: 12,
      paddingRight: 14,
      gap: 6,
      align: "CENTER",
    }
  );
}

function metricCard(label, value, options = {}) {
  const accent = options.accent || C.forest;
  return card(
    [
      row(
        [
          icon(options.icon || "grid", { size: 20, color: accent }),
          spacer(1, SPACE.sm),
          txt(label, {
            size: 13,
            weight: 600,
            color: C.secondary,
            width: options.width ? options.width - 60 : 96,
            lineHeight: 130,
          }),
        ],
        { gap: 0, align: "CENTER", width: options.width ? options.width - 32 : 126 }
      ),
      spacer(SPACE.md),
      txt(value, {
        kind: "heading",
        weight: 700,
        size: 26,
        color: C.charcoal,
        lineHeight: 120,
      }),
      spacer(2),
      txt(options.caption || "", {
        size: 12.5,
        color: C.secondary,
        width: options.width ? options.width - 32 : 126,
        lineHeight: 145,
      }),
    ],
    { width: options.width || 173, padding: SPACE.lg, gap: 0 }
  );
}

function button(label, options = {}) {
  const variant = options.variant || "primary";
  let bg = C.forest;
  let fg = C.white;
  let stroke = null;
  if (variant === "secondary") {
    bg = C.white;
    fg = C.forest;
    stroke = C.forest;
  }
  if (variant === "lime") {
    bg = C.lime;
    fg = C.forest;
  }
  if (variant === "danger") {
    bg = C.danger;
    fg = C.white;
  }
  const children = [];
  if (options.icon) {
    children.push(icon(options.icon, { size: 20, color: fg }));
    children.push(spacer(1, SPACE.sm));
  }
  const labelWidth =
    options.labelWidth ||
    (options.width ? options.width - (options.icon ? 52 : 34) : undefined);
  children.push(
    txt(label, {
      size: options.size || 15,
      weight: 600,
      color: fg,
      align: "CENTER",
      width: labelWidth,
      lineHeight: 130,
      name: "Label",
    })
  );
  return frame({
    name: "Button/" + label,
    width: options.width || CONTENT_W,
    height: options.height || 54,
    fill: bg,
    stroke: stroke,
    radius: RADIUS.md,
    axis: "HORIZONTAL",
    justify: "CENTER",
    align: "CENTER",
    gap: 0,
    children: children,
  });
}

function quietButton(label, options = {}) {
  return row(
    [
      options.icon ? icon(options.icon, { size: 18, color: C.forest }) : frame({ width: 1, height: 1 }),
      txt(label, { size: 15, weight: 600, color: C.forest, name: "Label" }),
    ],
    {
      name: "Button/Quiet", padding: 8, gap: options.icon ? 6 : 0, align: "CENTER",
    }
  );
}

function inputBox(value, options = {}) {
  const isPlaceholder = options.placeholder;
  const children = [];
  if (options.icon) {
    children.push(icon(options.icon, { size: 19, color: C.secondary }));
    children.push(spacer(1, SPACE.sm));
  }
  const fieldWidth = options.width || CONTENT_W;
  const reserved =
    (options.icon ? 27 : 0) +
    (options.suffix ? 44 : 0) +
    (options.trailingIcon ? 27 : 0) +
    (options.switch ? 48 : 0);
  const availableText = Math.max(48, fieldWidth - 32 - reserved);
  children.push(
    txt(value, {
      size: 16,
      color: isPlaceholder ? C.tertiary : C.charcoal,
      width: options.textWidth || availableText,
      name: "Input value",
    })
  );
  if (options.suffix || options.trailingIcon || options.switch) {
    children.push(flexSpacer());
  }
  if (options.suffix) {
    children.push(txt(options.suffix, { size: 14, color: C.secondary }));
  }
  if (options.trailingIcon) {
    children.push(icon(options.trailingIcon, { size: 19, color: C.secondary }));
  }
  if (options.switch) children.push(options.switch);
  return frame({
    name: options.name || "Input",
    width: options.width || CONTENT_W,
    height: options.height || 54,
    fill: C.white,
    radius: RADIUS.md,
    stroke: options.error ? C.danger : options.focused ? C.forest : C.border,
    strokeWeight: options.focused ? 1.6 : 1,
    axis: "HORIZONTAL",
    align: "CENTER",
    paddingLeft: SPACE.lg,
    paddingRight: SPACE.lg,
    gap: 0,
    children: children,
  });
}

function field(label, value, options = {}) {
  const children = [];
  children.push(
    row(
      [
        txt(label, { size: 15, weight: 600, color: C.charcoal }),
        options.required
          ? txt(" *", { size: 15, weight: 600, color: C.danger })
          : frame({ width: 1, height: 1 }),
      ],
      { gap: 0, align: "CENTER" }
    )
  );
  children.push(spacer(SPACE.sm));
  children.push(
    inputBox(value, {
      placeholder: options.placeholder,
      suffix: options.suffix,
      icon: options.icon,
      trailingIcon: options.trailingIcon,
      error: options.error,
      focused: options.focused,
      width: options.width || CONTENT_W,
      height: options.height,
      textWidth: options.textWidth,
      switch: options.switch,
    })
  );
  if (options.hint) {
    children.push(spacer(SPACE.xs));
    children.push(txt(options.hint, { size: 12.5, color: C.secondary, width: options.width || CONTENT_W }));
  }
  if (options.errorText) {
    children.push(spacer(SPACE.xs));
    children.push(
      row(
        [
          icon("info", { size: 14, color: C.danger }),
          txt(options.errorText, {
            size: 12.5,
            color: C.danger,
            width: (options.width || CONTENT_W) - 20,
          }),
        ],
        { gap: 4, align: "MIN" }
      )
    );
  }
  return col(children, { name: "Field/" + label, width: options.width || CONTENT_W, gap: 0 });
}

function keyValue(label, value, options = {}) {
  const width = options.width || CONTENT_W - 32;
  return frame({
    name: "Key value",
    width: width,
    axis: "HORIZONTAL",
    justify: "SPACE_BETWEEN",
    align: "MIN",
    paddingTop: SPACE.xs,
    paddingBottom: SPACE.xs,
    gap: SPACE.md,
    children: [
      txt(label, { size: 14, color: C.secondary, width: Math.round(width * 0.52), lineHeight: 140 }),
      txt(value, {
        size: 14,
        weight: 600,
        color: C.charcoal,
        align: "RIGHT",
        width: Math.round(width * 0.42),
        lineHeight: 140,
      }),
    ],
  });
}

function iconSurface(iconName, options = {}) {
  const size = options.size || 44;
  return frame({
    name: "Icon surface",
    width: size,
    height: size,
    fill: options.background || C.sage,
    radius: options.radius || RADIUS.md,
    axis: "HORIZONTAL",
    justify: "CENTER",
    align: "CENTER",
    children: [icon(iconName, { size: Math.round(size * 0.5), color: options.color || C.forest })],
  });
}

function callout(message, tone, options = {}) {
  const tones = {
    neutral: [C.sage, C.forest, "info"],
    info: [C.infoSoft, C.info, "info"],
    warning: [C.warningSoft, C.warning, "warning"],
    danger: [C.dangerSoft, C.danger, "warning"],
    success: [C.limeSoft, C.leaf, "check"],
    earth: [C.terracottaSoft, C.terracotta, "leaf"],
  };
  const pair = tones[tone] || tones.neutral;
  const width = options.width || CONTENT_W;
  return frame({
    name: "Callout/" + (tone || "neutral"),
    width: width,
    fill: pair[0],
    radius: RADIUS.md,
    padding: SPACE.md,
    axis: "HORIZONTAL",
    gap: SPACE.sm,
    children: [
      icon(options.icon || pair[2], { size: 19, color: pair[1] }),
      txt(message, {
        size: 14,
        color: C.charcoal,
        width: width - 24 - 19 - 12,
        lineHeight: 145,
      }),
    ],
  });
}

function emptyState(title, message, options = {}) {
  const children = [
    frame({
      name: "Icon circle",
      width: options.compact ? 44 : 56,
      height: options.compact ? 44 : 56,
      fill: C.white,
      radius: RADIUS.pill,
      axis: "HORIZONTAL",
      justify: "CENTER",
      align: "CENTER",
      children: [icon(options.icon || "leaf", { size: options.compact ? 22 : 28, color: C.leaf })],
    }),
    spacer(SPACE.md),
    txt(title, {
      kind: "heading",
      weight: 700,
      size: 16,
      color: C.charcoal,
      align: "CENTER",
      width: options.width ? options.width - 48 : CONTENT_W - 48,
      name: "Empty state title",
    }),
    spacer(SPACE.xs),
    txt(message, {
      size: 14,
      color: C.secondary,
      align: "CENTER",
      width: options.width ? options.width - 64 : CONTENT_W - 64,
      lineHeight: 150,
      name: "Empty state body",
    }),
  ];
  if (options.action) {
    children.push(spacer(SPACE.lg));
    children.push(button(options.action, { width: 190, size: 14 }));
  }
  return card(children, {
    color: C.cream,
    width: options.width || CONTENT_W,
    padding: options.compact ? SPACE.lg : SPACE.xl,
    align: "CENTER",
    stroke: false,
    name: "Empty state",
  });
}

function bottomNavigation(activeIndex) {
  const labels = ["Home", "My Plots", "Calculate", "Schedule", "More"];
  const iconNames = ["home", "grid", "calculate", "event", "menu"];
  const items = [];
  for (let index = 0; index < labels.length; index += 1) {
    if (index === 2) {
      items.push(
        col(
          [
            frame({
              name: "Calculate action",
              width: 46,
              height: 46,
              fill: C.lime,
              radius: 16,
              axis: "HORIZONTAL",
              justify: "CENTER",
              align: "CENTER",
              children: [icon("calculate", { size: 25, color: C.forest })],
            }),
            spacer(1, 2),
            txt(labels[index], {
              size: 10,
              weight: 700,
              color: C.forest,
              name: "Nav label",
            }),
          ],
          { name: "Nav/Calculate", width: 70, gap: 0, align: "CENTER", paddingTop: 4 }
        )
      );
      continue;
    }
    const active = index === activeIndex || (index === 3 && activeIndex === 3) || (index === 4 && activeIndex === 4);
    items.push(
      col(
        [
          icon(iconNames[index], { size: 22, color: active ? C.forest : C.secondary }),
          spacer(1, 3),
          txt(labels[index], {
            size: 10.5,
            weight: 600,
            color: active ? C.forest : C.secondary,
            name: "Nav label",
          }),
        ],
        {
          name: "Nav/" + labels[index],
          width: 70,
          gap: 0,
          align: "CENTER",
          paddingTop: 8,
          paddingBottom: 8,
        }
      )
    );
  }
  const bar = row(items, {
    name: "Bottom navigation",
    width: SCREEN_W,
    height: 72,
    fill: C.white,
    paddingLeft: 8,
    paddingRight: 8,
    justify: "SPACE_BETWEEN",
    align: "CENTER",
  });
  return col([rule(), bar], { name: "Navigation", width: SCREEN_W, gap: 0 });
}

function brandPanel() {
  return frame({
    name: "Brand panel",
    width: CONTENT_W,
    fill: C.forest,
    radius: RADIUS.xl,
    padding: SPACE.xl,
    gap: SPACE.lg,
    children: [
      brandLockup(56, { wordColor: C.white, iqColor: C.lime }),
      txt("Grow smarter. Feed your soil. Harvest more.", {
        size: 15,
        color: C.white,
        width: CONTENT_W - 48,
        lineHeight: 155,
      }),
      row(
        [
          badge("Demonstration data", "demo"),
          badge("Offline first", "success"),
        ],
        { gap: 6 }
      ),
    ],
  });
}

function photoPlaceholder(height, options = {}) {
  return frame({
    name: options.name || "Photo placeholder",
    width: options.width || CONTENT_W,
    height: height,
    gradient: gradient(C.forest, C.leaf),
    radius: options.radius == null ? RADIUS.lg : options.radius,
    clip: true,
    axis: "VERTICAL",
    justify: "MAX",
    align: "CENTER",
    padding: SPACE.md,
    children: [
      icon(options.icon || "leaf", { size: options.iconSize || 54, color: C.white }),
      spacer(SPACE.sm),
      txt(options.caption || "Photograph", {
        size: 10,
        weight: 600,
        color: C.white,
        name: "Asset note",
      }),
    ],
  });
}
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
function badgeNode(label, tone) {
  if (MASTER.badges[tone]) {
    const instance = MASTER.badges[tone].createInstance();
    const labelNode = instance.findOne((node) => node.type === "TEXT");
    if (labelNode) labelNode.characters = label;
    instance.name = "Badge/" + label;
    return instance;
  }
  return badge(label, tone);
}

function chipNode(label, selected) {
  const master = selected ? MASTER.chips.selected : MASTER.chips.default;
  if (master) {
    const instance = master.createInstance();
    const labelNode = instance.findOne((node) => node.type === "TEXT");
    if (labelNode) labelNode.characters = label;
    instance.name = "Chip/" + label;
    return instance;
  }
  return chip(label, selected);
}

function centered(node) {
  return row([node], { width: CONTENT_W, justify: "CENTER", name: "Centered" });
}

function wrapRow(children, options = {}) {
  return frame({
    name: options.name || "Wrap",
    width: options.width || CONTENT_W,
    axis: "HORIZONTAL",
    gap: options.gap == null ? SPACE.sm : options.gap,
    wrap: true,
    children: children,
  });
}

function switchControl(on) {
  return frame({
    name: "Switch",
    width: 44,
    height: 24,
    fill: on ? C.leaf : C.sage,
    radius: RADIUS.pill,
    padding: 2,
    axis: "HORIZONTAL",
    justify: on ? "MAX" : "MIN",
    align: "CENTER",
    children: [
      frame({ name: "Thumb", width: 20, height: 20, fill: C.white, radius: RADIUS.pill }),
    ],
  });
}

function actionPill(label, iconName) {
  return row(
    [
      icon(iconName, { size: 18, color: C.white }),
      txt(label, { size: 13, weight: 600, color: C.white, name: "Button label" }),
    ],
    {
      name: "Button/" + label,
      fill: C.forest,
      radius: RADIUS.md,
      paddingTop: 10,
      paddingBottom: 10,
      paddingLeft: 12,
      paddingRight: 14,
      gap: 6,
      align: "CENTER",
    }
  );
}

function bigHeader(title, actionLabel, actionIcon) {
  return row(
    [
      heading(title, 26, { weight: 700, width: actionLabel ? 220 : CONTENT_W, lineHeight: 120 }),
      actionLabel ? actionPill(actionLabel, actionIcon || "plus") : frame({ width: 1, height: 1 }),
    ],
    { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER", name: "Page header" }
  );
}

function tabBarWide(labels, activeIndex) {
  const tabs = labels.map((label, index) =>      col(
        [
          txt(label, {
            size: 11.5,
            weight: 600,
            color: index === activeIndex ? C.forest : C.secondary,
            name: "Tab label",
          }),
          spacer(1, 9),
          frame({
            width: 46,
            height: 2,
            radius: 2,
            fill: index === activeIndex ? C.forest : C.ivory,
          }),
        ],
        { gap: 0, align: "CENTER", paddingTop: 12, paddingBottom: 10 }
      )
  );
  return col(
    [
      row(tabs, {
        gap: 12,
        width: SCREEN_W,
        paddingLeft: PAGE_PAD,
        paddingRight: PAGE_PAD,
        justify: "SPACE_BETWEEN",
        name: "Tabs",
      }),
      rule(),
    ],
    { name: "Tab bar" }
  );
}

function progress(index) {
  const labels = ["Plot", "Soil", "Nutrients", "Products", "Review"];
  const segments = [];
  for (let i = 0; i < labels.length; i += 1) {
    segments.push(
      frame({
        name: "Progress " + (i + 1),
        width: 67,
        height: 5,
        radius: RADIUS.pill,
        fill: i <= index ? C.forest : C.sage,
      })
    );
  }
  return col(
    [
      row(segments, { width: CONTENT_W, gap: 5, name: "Progress bar" }),
      spacer(SPACE.sm),
      txt(labels[index], { size: 13, weight: 600, color: C.leaf }),
    ],
    { width: SCREEN_W, paddingLeft: PAGE_PAD, paddingRight: PAGE_PAD }
  );
}

function calculatorFooter(backLabel, nextLabel, nextIcon) {
  return col(
    [
      rule(),
      row(
        [
          button(backLabel, { variant: "secondary", width: 171 }),
          button(nextLabel, { width: 171, icon: nextIcon }),
        ],
        { width: SCREEN_W, padding: SPACE.lg, gap: SPACE.md, justify: "SPACE_BETWEEN" }
      ),
    ],
    { width: SCREEN_W, gap: 0, name: "Footer" }
  );
}

function calculatorFrame(name, index, content, options = {}) {
  return screen(name, {
    children: [
      appBar("New calculation"),
      col([progress(index), spacer(SPACE.lg)], { width: SCREEN_W, gap: 0 }),
      body(content, { paddingTop: 0 }),
      calculatorFooter(options.back || "Cancel", options.next || "Next", options.nextIcon || "forward"),
    ],
  });
}

function productTile(product, selected, price) {
  const children = [
    icon(selected ? "check" : "close", { size: 24, color: selected ? C.leaf : C.tertiary }),
    spacer(1, SPACE.md),
    col(
      [
        row(
          [
            txt(product.name + " " + product.label, {
              kind: "heading",
              weight: 700,
              size: 14,
              color: C.charcoal,
              width: 165,
            }),
            badgeNode("Demo price", "demo"),
          ],
          { width: 258, justify: "SPACE_BETWEEN", gap: 4, align: "CENTER" }
        ),
        txt(product.type + " · " + product.bag + " kg bag", {
          size: 12.5,
          color: C.secondary,
          width: 258,
        }),
        spacer(SPACE.xs),
        row(
          [
            txt(price, { size: 13, weight: 600, color: C.forest, width: 120 }),
            badgeNode(product.availability, "success"),
          ],
          { width: 258, justify: "SPACE_BETWEEN", gap: 4, align: "CENTER" }
        ),
      ],
      { width: 258, gap: 2 }
    ),
  ];
  return frame({
    name: "Product select/" + product.name,
    width: CONTENT_W,
    fill: selected ? C.white : C.cream,
    radius: RADIUS.lg,
    stroke: selected ? C.leaf : C.divider,
    padding: SPACE.lg,
    axis: "HORIZONTAL",
    gap: 0,
    align: "MIN",
    children: children,
  });
}

function plotCard(plot) {
  return card(
    [
      photoPlaceholder(130, {
        radius: 0,
        width: CONTENT_W,
        icon: plot.icon,
        iconSize: 48,
        caption: plot.asset,
      }),
      col(
        [
          row(
            [
              txt(plot.name, {
                kind: "heading",
                weight: 700,
                size: 16,
                color: C.charcoal,
                width: 220,
              }),
              badgeNode("Demonstration data", "demo"),
            ],
            { width: 326, justify: "SPACE_BETWEEN", align: "CENTER", gap: 6 }
          ),
          txt(plot.crop, { size: 14, color: C.leaf }),
          spacer(SPACE.sm),
          wrapRow(
            [
              metaPill("ruler", plot.area),
              metaPill("drop", plot.soil),
              metaPill("location", plot.location),
            ],
            { width: 326 }
          ),
          spacer(SPACE.sm),
          txt("Planting date: " + plot.planting, { size: 11.5, color: C.secondary }),
        ],
        { width: 326, gap: 4, padding: SPACE.lg }
      ),
    ],
    { padding: 0, clip: true, width: CONTENT_W, name: "Plot/" + plot.name }
  );
}

function metaPill(iconName, label) {
  return row(
    [
      icon(iconName, { size: 13, color: C.secondary }),
      txt(label, { size: 11.5, weight: 600, color: C.charcoal }),
    ],
    {
      fill: C.cream,
      radius: RADIUS.sm,
      paddingTop: 4,
      paddingBottom: 4,
      paddingLeft: 8,
      paddingRight: 8,
      gap: 4,
      align: "CENTER",
    }
  );
}

function fieldRow(label, value, suffix) {
  return row(
    [
      col(
        [
          txt(label, { size: 11.5, color: C.secondary }),
          txt(value, { size: 14, weight: 600, color: C.charcoal }),
        ],
        { gap: 2 }
      ),
    ],
    { width: CONTENT_W, justify: "MIN" }
  );
}

function plotPill(kind, value) {
  return row(
    [
      icon(kind === "area" ? "ruler" : kind === "soil" ? "drop" : "location", {
        size: 13,
        color: C.secondary,
      }),
      txt(value, { size: 11.5, weight: 600, color: C.charcoal }),
    ],
    {
      fill: C.cream,
      radius: RADIUS.sm,
      paddingTop: 4,
      paddingBottom: 4,
      paddingLeft: 8,
      paddingRight: 8,
      gap: 4,
      align: "CENTER",
    }
  );
}

function dateCard(label, value) {
  return frame({
    name: "Date/" + label,
    width: 171,
    fill: C.white,
    stroke: C.divider,
    radius: RADIUS.lg,
    paddingTop: SPACE.sm,
    paddingBottom: SPACE.sm,
    paddingLeft: 10,
    paddingRight: 10,
    axis: "HORIZONTAL",
    gap: 6,
    align: "CENTER",
    children: [
      icon("calendar", { size: 15, color: C.forest }),
      col(
        [
          txt(label, { size: 11.5, color: C.secondary, width: 96 }),
          txt(value, { size: 13, color: C.charcoal, width: 96 }),
        ],
        { width: 96, gap: 2 }
      ),
      icon("edit", { size: 14, color: C.leaf }),
    ],
  });
}

function buildSplash() {
  const spinner = figma.createNodeFromSvg(
    '<svg xmlns="http://www.w3.org/2000/svg" width="26" height="26" viewBox="0 0 26 26" fill="none"><circle cx="13" cy="13" r="10" stroke="#B9D96B" stroke-width="2.2" stroke-linecap="round" stroke-dasharray="44 19"/></svg>'
  );
  spinner.name = "Loading indicator";
  return frame({
    name: "Splash",
    width: SCREEN_W,
    height: 844,
    gradient: gradient(C.midnight, C.forest),
    padding: SPACE.xl,
    gap: 0,
    justify: "CENTER",
    align: "CENTER",
    children: [
      brandMark(96, { showBackground: false }),
      spacer(SPACE.xl),
      txt("HARVESTIQ", {
        kind: "heading",
        weight: 800,
        size: 34,
        color: C.white,
        letterSpacing: 5,
        name: "Wordmark",
      }),
      spacer(SPACE.md),
      txt("Grow smarter. Feed your soil. Harvest more.", {
        size: 14.5,
        color: C.white,
        width: 260,
        align: "CENTER",
        lineHeight: 150,
      }),
      spacer(130),
      spinner,
      spacer(SPACE.md),
      txt("Preparing your farm", { size: 11.5, color: C.white, name: "Loading label" }),
    ],
  });
}

const ONBOARDING = [
  {
    icon: "ruler",
    asset: "assets/images/field.jpg",
    title: "Know what your plot needs",
    body: "Enter your plot size and crop once, and HARVESTIQ works out the nutrients, the fertiliser bags and the cost.",
  },
  {
    icon: "sync",
    asset: "assets/images/soil.jpg",
    title: "Compare products and prices",
    body: "See how urea, DAP, MOP and compound fertilisers combine, what each one costs and where nutrients fall short.",
  },
  {
    icon: "event",
    asset: "assets/images/farmer.jpg",
    title: "Schedule and track every application",
    body: "Follow a growth stage plan, record what you really applied and compare each season.",
  },
];

function buildOnboarding(index) {
  const slide = ONBOARDING[index];
  const dots = [];
  for (let i = 0; i < ONBOARDING.length; i += 1) {
    dots.push(
      frame({
        width: i === index ? 26 : 8,
        height: 8,
        radius: RADIUS.pill,
        fill: i === index ? C.forest : C.sage,
      })
    );
  }
  const node = screen("Onboarding " + (index + 1), {
    height: 844,
    children: [
      row(
        [brandLockup(34, { showBackground: false }), txt("Skip", { size: 15, weight: 600, color: C.forest })],
        {
          width: SCREEN_W,
          paddingTop: SPACE.sm,
          paddingBottom: SPACE.sm,
          paddingLeft: PAGE_PAD,
          paddingRight: PAGE_PAD,
          justify: "SPACE_BETWEEN",
          align: "CENTER",
        }
      ),
      frame({
        width: SCREEN_W,
        paddingLeft: SPACE.xl,
        paddingRight: SPACE.xl,
        gap: 0,
        children: [
          photoPlaceholder(236, {
            width: SCREEN_W - SPACE.xl * 2,
            icon: slide.icon,
            iconSize: 62,
            caption: slide.asset,
            radius: RADIUS.xl,
          }),
          spacer(SPACE.xxl),
          heading(slide.title, 26, { weight: 700, width: SCREEN_W - SPACE.xl * 2, lineHeight: 120 }),
          spacer(SPACE.md),
          txt(slide.body, {
            size: 16,
            color: C.secondary,
            width: SCREEN_W - SPACE.xl * 2,
            lineHeight: 160,
          }),
        ],
      }),
      col(
        [
          row(
            [
              row(dots, { gap: SPACE.sm, width: 60 }),
              spacer(1, 1),
              txt(index + 1 + " / 3", { size: 13, weight: 600, color: C.secondary }),
            ],
            { width: SCREEN_W - SPACE.xl * 2, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.lg),
          button(index === 2 ? "Sign in" : "Next", {
            width: SCREEN_W - SPACE.xl * 2,
            icon: index === 2 ? "forward" : undefined,
          }),
        ],
        {
          width: SCREEN_W,
          padding: SPACE.xl,
          gap: 0,
          justify: "MIN",
        }
      ),
    ],
  });
  node.primaryAxisAlignItems = "SPACE_BETWEEN";
  return node;
}

function buildSignIn() {
  return screen("Sign in", {
    children: [
      body(
        [
          centered(brandLockup(52, { showBackground: false })),
          spacer(SPACE.xxl),
          centered(heading("Welcome back", 26, { weight: 700, align: "CENTER" })),
          spacer(SPACE.sm),
          centered(
            txt("Sign in to reach your plots, plans and records.", {
              size: 14,
              color: C.secondary,
              align: "CENTER",
              width: CONTENT_W,
            })
          ),
          spacer(SPACE.xl),
          field("Email", "demo@harvestiq.local", {
            required: true,
            icon: "mail",
          }),
          spacer(SPACE.lg),
          field("Password", "••••••••", {
            required: true,
            icon: "lock",
            trailingIcon: "eye_off",
          }),
          spacer(SPACE.xl),
          button("Sign in"),
          spacer(SPACE.sm),
          centered(quietButton("Forgot your password?")),
          spacer(SPACE.md),
          centered(
            txt("New to HARVESTIQ? Create an account.", {
              size: 15,
              weight: 600,
              color: C.forest,
              align: "CENTER",
              width: CONTENT_W,
            })
          ),
          spacer(SPACE.xl),
          row(
            [
              rule(C.border, 120),
              txt("HARVESTIQ", { size: 11.5, weight: 600, color: C.secondary, letterSpacing: 2 }),
              rule(C.border, 120),
            ],
            { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.xl),
          button("Explore a demo farm", { variant: "secondary", icon: "leaf" }),
          spacer(SPACE.md),
          centered(
            txt("Look around with sample plots, products and a maize plan.", {
              size: 12.5,
              color: C.secondary,
              align: "CENTER",
              width: CONTENT_W,
            })
          ),
          spacer(SPACE.lg),
          centered(
            txt("Continue without an account", {
              size: 15,
              weight: 600,
              color: C.forest,
              align: "CENTER",
            })
          ),
          spacer(SPACE.xs),
          centered(
            txt("Keep records on this device only, with no sign in.", {
              size: 12.5,
              color: C.secondary,
              align: "CENTER",
              width: CONTENT_W,
            })
          ),
          spacer(SPACE.lg),
          callout("Accounts are protected with a salted hash and stored on this device. No password is sent anywhere."),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildSignUp() {
  return screen("Create account", {
    children: [
      body(
        [
          centered(brandLockup(52, { showBackground: false })),
          spacer(SPACE.xxl),
          centered(heading("Create your account", 26, { weight: 700, align: "CENTER" })),
          spacer(SPACE.sm),
          centered(
            txt("Your records stay on this device until you connect cloud backup.", {
              size: 14,
              color: C.secondary,
              align: "CENTER",
              width: CONTENT_W,
            })
          ),
          spacer(SPACE.xl),
          field("Name", "Demo farm", { required: true, icon: "user" }),
          spacer(SPACE.lg),
          field("Email", "demo@harvestiq.local", { required: true, icon: "mail" }),
          spacer(SPACE.lg),
          field("Password", "••••••••", {
            required: true,
            icon: "lock",
            trailingIcon: "eye_off",
            hint: "At least eight characters",
          }),
          spacer(SPACE.lg),
          field("Confirm password", "••••••••", { required: true, icon: "lock" }),
          spacer(SPACE.xl),
          button("Create account"),
          spacer(SPACE.md),
          centered(
            txt("Already have an account? Sign in.", {
              size: 15,
              weight: 600,
              color: C.forest,
              align: "CENTER",
            })
          ),
          spacer(SPACE.xl),
          callout("Accounts are protected with a salted hash and stored on this device. No password is sent anywhere."),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function heroCard() {
  return frame({
    name: "Dashboard hero",
    width: CONTENT_W,
    height: 332,
    gradient: gradient(C.forest, C.leafDark),
    radius: RADIUS.xl,
    padding: SPACE.xl,
    justify: "SPACE_BETWEEN",
    gap: 0,
    shadow: true,
    children: [
      brandMark(44, { showBackground: false }),
      col(
        [
          spacer(SPACE.xxl),
          heading("Every plot has potential.", 26, { weight: 700, color: C.white, width: 310, lineHeight: 120 }),
          spacer(SPACE.sm),
          txt("Plan your nutrients, manage your costs, and give every season a smarter start.", {
            size: 14,
            color: C.white,
            width: 310,
            lineHeight: 150,
          }),
          spacer(SPACE.lg),
          row(
            [
              button("Calculate fertiliser", {
                variant: "lime",
                icon: "calculate",
                width: 149,
                size: 13,
                labelWidth: 105,
              }),
              button("Explore my plots", {
                variant: "secondary",
                width: 149,
                size: 13,
                labelWidth: 110,
              }),
            ],
            { width: 310, gap: SPACE.md }
          ),
        ],
        { width: 310, gap: 0 }
      ),
    ],
  });
}

function miniBarChart(groups) {
  const max = 140000;
  const chart = frame({
    name: "Bar chart",
    width: 294,
    height: 150,
    axis: "HORIZONTAL",
    justify: "SPACE_BETWEEN",
    align: "MAX",
    gap: 12,
    children: groups.map((group) =>
      col(
        [
          row(
            [
              frame({
                width: 18,
                height: Math.max(6, Math.round((group.planned / max) * 100)),
                fill: C.leaf,
                radius: 4,
              }),
              frame({
                width: 18,
                height: Math.max(6, Math.round((group.actual / max) * 100)),
                fill: C.terracotta,
                radius: 4,
              }),
            ],
            { gap: 6, align: "MAX" }
          ),
          spacer(SPACE.sm),
          txt(group.label, { size: 11.5, color: C.secondary, width: 90, align: "CENTER" }),
        ],
        { width: 100, gap: 0, align: "CENTER" }
      )
    ),
  });
  return col(
    [
      chart,
      spacer(SPACE.md),
      row(
        [
          row([frame({ width: 10, height: 10, fill: C.leaf, radius: 3 }), txt("Planned", { size: 11.5, color: C.secondary })], { gap: 4, align: "CENTER" }),
          row([frame({ width: 10, height: 10, fill: C.terracotta, radius: 3 }), txt("Actual", { size: 11.5, color: C.secondary })], { gap: 4, align: "CENTER" }),
        ],
        { gap: 16 }
      ),
    ],
    { gap: 0, width: 294 }
  );
}

function quickTile(label, iconName, prominent) {
  return frame({
    name: "Quick action/" + label,
    width: 173,
    fill: prominent ? C.forest : C.white,
    stroke: prominent ? null : C.divider,
    radius: RADIUS.lg,
    paddingTop: SPACE.lg,
    paddingBottom: SPACE.lg,
    paddingLeft: SPACE.md,
    paddingRight: SPACE.md,
    axis: "HORIZONTAL",
    gap: SPACE.sm,
    align: "CENTER",
    children: [
      icon(iconName, { size: 20, color: prominent ? C.lime : C.forest }),
      txt(label, {
        size: 15,
        weight: 600,
        color: prominent ? C.white : C.charcoal,
        width: 100,
        lineHeight: 130,
      }),
      icon("forward", { size: 13, color: prominent ? C.lime : C.tertiary }),
    ],
  });
}

function buildDashboard() {
  const upcoming = [
    { product: "Urea 46-0-0", quantity: "36.70 kg", stage: "Top dressing at eight weeks", day: "7", month: "Nov" },
    { product: "DAP 18-46-0", quantity: "6.40 kg", stage: "Top dressing at eight weeks", day: "7", month: "Nov" },
  ];
  return screen("Dashboard", {
    nav: 0,
    children: [
      body(
        [
          row(
            [
              col(
                [
                  txt("Good morning,", { size: 14, color: C.secondary }),
                  heading("Demo farm", 22, { weight: 700 }),
                ],
                { width: 210, gap: 2 }
              ),
              icon("bell", { size: 22, color: C.charcoal }),
              spacer(1, SPACE.sm),
              icon("sliders", { size: 22, color: C.charcoal }),
              spacer(1, SPACE.sm),
              frame({
                width: 40,
                height: 40,
                fill: C.forest,
                radius: RADIUS.pill,
                axis: "HORIZONTAL",
                justify: "CENTER",
                align: "CENTER",
                children: [txt("DF", { size: 13, weight: 700, color: C.white })],
              }),
            ],
            { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER", name: "Dashboard header" }
          ),
          spacer(SPACE.xl),
          heroCard(),
          spacer(SPACE.xl),
          txt("Registered plots", { size: 16, weight: 600, color: C.charcoal }),
          spacer(SPACE.md),
          wrapRow(
            [
              metricCard("Registered plots", "3", { icon: "grid", caption: "Kibuye hill plot, Muyanza bean plot", width: 173 }),
              metricCard("Cultivated area", "0.87 ha", {
                icon: "ruler",
                caption: "Hectares",
                accent: C.terracotta,
                width: 173,
              }),
              metricCard("Active plans", "1", { icon: "calculate", accent: C.leaf, width: 173 }),
              metricCard("Upcoming applications", "3", {
                icon: "event",
                accent: C.info,
                width: 173,
              }),
            ],
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.xl),
          sectionHeader("Upcoming applications", { action: "View all" }),
          col(
            upcoming.map((entry) => dashboardSchedule(entry)),
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.xl),
          sectionHeader("Recent calculations", { action: "View all" }),
          calculationTile(),
          spacer(SPACE.xl),
          sectionHeader("Season overview"),
          card(
            [
              row(
                [
                  txt("Planned spending", { size: 12.5, color: C.secondary, width: 160 }),
                  txt("RWF 162,000", { size: 14, weight: 600, color: C.charcoal }),
                ],
                { width: 294, justify: "SPACE_BETWEEN" }
              ),
              spacer(SPACE.xs),
              row(
                [
                  txt("Actual spending", { size: 12.5, color: C.secondary, width: 160 }),
                  txt("RWF 170,000", { size: 14, weight: 600, color: C.terracotta }),
                ],
                { width: 294, justify: "SPACE_BETWEEN" }
              ),
              spacer(SPACE.lg),
              miniBarChart([
                { label: "2025 wet season", planned: 120000, actual: 131500 },
                { label: "2026 dry season", planned: 42000, actual: 38500 },
              ]),
              spacer(SPACE.lg),
              keyValue("Recorded yield", "4,200 kg/ha", { width: 294 }),
              spacer(SPACE.sm),
              txt("These charts describe what you recorded. Fertiliser is only one of many factors that shape a harvest.", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.xl),
          sectionHeader("Quick actions"),
          wrapRow(
            [
              quickTile("New calculation", "calculate", true),
              quickTile("Add plot", "plus", false),
              quickTile("Record application", "edit", false),
              quickTile("View schedule", "event", false),
              quickTile("Add product", "bag", false),
              quickTile("Seasonal reports", "chart", false),
            ],
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.xl),
          txt("HARVESTIQ plans fertiliser for smallholder plots. Every recommendation is guidance built from the crop data and prices in your library, and should be confirmed with a soil test and a local agricultural extension officer.", {
            size: 12.5,
            color: C.secondary,
            width: CONTENT_W,
            lineHeight: 145,
          }),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function dashboardSchedule(entry) {
  return card(
    [
      row(
        [
          frame({
            width: 52,
            height: 52,
            fill: C.cream,
            radius: RADIUS.md,
            justify: "CENTER",
            align: "CENTER",
            gap: 0,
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
                  txt("Kibuye hill plot · Maize", {
                    kind: "heading",
                    weight: 700,
                    size: 14,
                    color: C.charcoal,
                    width: 168,
                  }),
                  badgeNode("Upcoming", "info"),
                ],
                { width: 246, justify: "SPACE_BETWEEN", gap: 4, align: "CENTER" }
              ),
              txt(entry.product + " · " + entry.quantity, {
                size: 12.5,
                color: C.secondary,
                width: 246,
              }),
              txt(entry.stage, { size: 11.5, weight: 600, color: C.leaf, width: 246 }),
            ],
            { width: 246, gap: 4 }
          ),
        ],
        { width: 326, gap: 0, align: "MIN" }
      ),
    ],
    { padding: SPACE.md }
  );
}

function calculationTile() {
  return card(
    [
      iconSurface("leaf", { background: C.limeSoft, color: C.leaf, size: 44 }),
      spacer(1, SPACE.md),
      col(
        [
          txt("Maize", { kind: "heading", weight: 700, size: 14, color: C.charcoal }),
          txt("Kibuye hill plot · 0.50 ha", { size: 12.5, color: C.secondary }),
          txt("10 Oct 2026", { size: 11.5, color: C.secondary }),
        ],
        { width: 150, gap: 2 }
      ),
      spacer(1, 1),
      col(
        [
          txt("RWF 246,000", { size: 14, weight: 600, color: C.forest, align: "RIGHT", width: 90 }),
          txt("6 bags", { size: 11.5, color: C.secondary, align: "RIGHT", width: 90 }),
        ],
        { width: 90, gap: 2, align: "MAX" }
      ),
    ],
    { padding: SPACE.lg, align: "CENTER" }
  );
}

function buildPlots() {
  const plots = [
    {
      name: "Kibuye hill plot",
      crop: "Maize",
      area: "0.50 ha",
      soil: "Loamy",
      location: "Kibuye hill",
      planting: "12 Sep 2026",
      asset: "assets/images/field.jpg",
      icon: "leaf",
    },
    {
      name: "Muyanza bean plot",
      crop: "Common beans",
      area: "25 ares",
      soil: "Clay",
      location: "Muyanza valley",
      planting: "5 Oct 2026",
      asset: "assets/images/beans.jpg",
      icon: "grain",
    },
    {
      name: "Home vegetable garden",
      crop: "Leafy vegetables",
      area: "1,200 m2",
      soil: "Sandy",
      location: "Beside the house",
      planting: "18 Oct 2026",
      asset: "assets/images/vegetables.jpg",
      icon: "leaf",
    },
  ];
  return screen("My plots", {
    nav: 1,
    children: [
      body(
        [
          bigHeader("My plots", "Add plot", "plus"),
          spacer(SPACE.lg),
          inputBox("Search plots by name or crop", {
            placeholder: true,
            icon: "search",
            width: CONTENT_W,
            textWidth: 240,
          }),
          spacer(SPACE.md),
          row(
            [
              wrapRow(
                [chipNode("All", true), chipNode("Active", false), chipNode("Archived", false)],
                { width: 280, gap: 6 }
              ),
              icon("sort", { size: 21, color: C.secondary }),
            ],
            { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.md),
          col(plots.map((plot) => plotCard(plot)), { gap: SPACE.md, width: CONTENT_W }),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildPlotDetail() {
  return screen("Plot detail", {
    children: [
      appBar("Kibuye hill plot", { action: "edit" }),
      tabBarWide(["Details", "Fertiliser plans", "Applications", "Seasons"], 0),
      body(
        [
          photoPlaceholder(180, {
            icon: "leaf",
            iconSize: 56,
            caption: "assets/images/field.jpg",
          }),
          spacer(SPACE.lg),
          row(
            [
              heading("Kibuye hill plot", 22, { weight: 700, width: 230 }),
              badgeNode("Demonstration data", "demo"),
            ],
            { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.lg),
          card(
            [
              keyValue("Area", "0.50 ha", { width: 294 }),
              keyValue("Converted size", "5,000 m2", { width: 294 }),
              keyValue("Crop", "Maize", { width: 294 }),
              keyValue("Soil type", "Loamy", { width: 294 }),
              keyValue("Planting date", "12 Sep 2026", { width: 294 }),
              keyValue("Expected harvest", "20 Jan 2027", { width: 294 }),
              keyValue("Location", "Kibuye hill", { width: 294 }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  txt("Nutrient targets", { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
                  badgeNode("Demonstration data", "demo"),
                ],
                { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
              ),
              spacer(SPACE.md),
              keyValue("Nitrogen (N)", "120.0 kg/ha", { width: 294 }),
              keyValue("Phosphate (P2O5)", "60.0 kg/ha", { width: 294 }),
              keyValue("Potash (K2O)", "40.0 kg/ha", { width: 294 }),
              spacer(SPACE.sm),
              txt("Source: Demonstration recommendation modelled on common East African extension guidance", {
                size: 12.5,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.lg),
          card(
            [
              txt("Notes", { size: 14, weight: 600, color: C.charcoal }),
              spacer(SPACE.xs),
              txt("Sloping ground with good drainage. Rotate with beans next season.", {
                size: 14,
                color: C.secondary,
                width: 294,
                lineHeight: 145,
              }),
            ],
            { padding: SPACE.lg }
          ),
          spacer(SPACE.xl),
          button("Calculate for this plot", { icon: "calculate" }),
        ],
        { paddingBottom: SPACE.xl }
      ),
    ],
  });
}

function buildPlotForm() {
  return screen("New plot", {
    children: [
      appBar("New plot"),
      body(
        [
          field("Plot name", "", { required: true, placeholder: true, icon: "leaf" }),
          spacer(SPACE.lg),
          field("Area", "0.5", { required: true, suffix: "ha" }),
          spacer(SPACE.md),
          wrapRow(
            [chipNode("Square metres", false), chipNode("Ares", false), chipNode("Hectares", true), chipNode("Acres", false)],
            { gap: 6 }
          ),
          spacer(SPACE.lg),
          field("Crop", "Maize", { icon: "leaf", trailingIcon: "down" }),
          spacer(SPACE.lg),
          txt("Soil type", { size: 15, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          wrapRow(
            [chipNode("Sandy", false), chipNode("Clay", false), chipNode("Loamy", true), chipNode("Silty", false), chipNode("Volcanic", false)],
            { gap: 6 }
          ),
          spacer(SPACE.lg),
          row([dateCard("Planting date", "12 Sep 2026"), dateCard("Expected harvest", "20 Jan 2027")], {
            width: CONTENT_W,
            gap: SPACE.md,
          }),
          spacer(SPACE.lg),
          field("Location", "Kibuye hill, twelve minutes from the cooperatives market", { icon: "location" }),
          spacer(SPACE.lg),
          field("Notes", "Sloping ground with good drainage. Rotate with beans next season.", { height: 96 }),
          spacer(SPACE.md),
          callout("Photographs are not stored by this installation. The plot card uses a botanical visual instead.", "earth"),
          spacer(SPACE.xl),
          button("Save", { icon: "check" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildCropLibrary() {
  const crops = [
    {
      name: "Maize",
      stages: 3,
      n: "N 120 kg/ha",
      p: "P2O5 60 kg/ha",
      k: "K2O 40 kg/ha",
      source: "Demonstration recommendation modelled on common East African extension guidance",
      region: "East African highlands, medium rainfall",
      version: "1.0",
    },
    {
      name: "Common beans",
      stages: 2,
      n: "N 40 kg/ha",
      p: "P2O5 50 kg/ha",
      k: "K2O 30 kg/ha",
      source: "Demonstration recommendation modelled on common East African extension guidance",
      region: "East African smallholder systems",
      version: "1.0",
    },
    {
      name: "Irish potatoes",
      stages: 3,
      n: "N 110 kg/ha",
      p: "P2O5 90 kg/ha",
      k: "K2O 120 kg/ha",
      source: "Demonstration recommendation modelled on common East African extension guidance",
      region: "Volcanic and loamy highland soils",
      version: "1.0",
    },
  ];
  return screen("Crop library", {
    children: [
      appBar("Crop library"),
      body(
        [
          inputBox("Search the library", {
            placeholder: true,
            icon: "search",
            width: CONTENT_W,
            textWidth: 240,
          }),
          spacer(SPACE.md),
          col(
            crops.map((crop) =>
              card(
                [
                  row(
                    [
                      iconSurface("leaf", { background: C.limeSoft, color: C.leaf, size: 42 }),
                      spacer(1, SPACE.md),
                      col(
                        [
                          txt(crop.name, { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
                          txt(crop.stages + " growth stages", { size: 12.5, color: C.secondary }),
                        ],
                        { width: 130, gap: 2 }
                      ),
                      badgeNode("Demonstration data", "demo"),
                    ],
                    { width: 326, gap: 0, align: "CENTER" }
                  ),
                  spacer(SPACE.md),
                  wrapRow(
                    [badgeNode(crop.n, "forest"), badgeNode(crop.p, "forest"), badgeNode(crop.k, "forest")],
                    { width: 326, gap: 6 }
                  ),
                  spacer(SPACE.md),
                  rule(C.divider, 326),
                  keyValue("Recommendation source", crop.source, { width: 326 }),
                  keyValue("Region and soil conditions", crop.region, { width: 326 }),
                  keyValue("Version", crop.version, { width: 326 }),
                ],
                { padding: SPACE.lg }
              )
            ),
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.lg),
          row(
            [
              frame({ width: 1, height: 1 }),
              row(
                [icon("plus", { size: 20, color: C.forest }), txt("Add crop", { size: 14, weight: 600, color: C.forest })],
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

function buildCropForm() {
  const stages = [
    { name: "Basal at planting", day: "0 days after planting", shares: "N 15% · P 100% · K 50%" },
    { name: "Top dressing at four weeks", day: "28 days after planting", shares: "N 50% · K 30%" },
    { name: "Top dressing at eight weeks", day: "56 days after planting", shares: "N 35% · K 20%" },
  ];
  return screen("Crop form", {
    children: [
      appBar("Maize"),
      body(
        [
          field("Crop name", "Maize", { required: true }),
          spacer(SPACE.lg),
          txt("Nutrient targets", { size: 15, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          field("Nitrogen (N)", "120", { suffix: "kg/ha" }),
          spacer(SPACE.md),
          field("Phosphate (P2O5)", "60", { suffix: "kg/ha" }),
          spacer(SPACE.md),
          field("Potash (K2O)", "40", { suffix: "kg/ha" }),
          spacer(SPACE.lg),
          field("Recommendation source", "Demonstration recommendation modelled on common East African extension guidance", { height: 76 }),
          spacer(SPACE.lg),
          field("Region and soil conditions", "East African highlands, medium rainfall"),
          spacer(SPACE.lg),
          row(
            [
              txt("Growth stages", { size: 15, weight: 600, color: C.charcoal }),
              badgeNode("3 stages", "success"),
            ],
            { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER" }
          ),
          spacer(SPACE.sm),
          col(
            stages.map((stage) =>
              card(
                [
                  row(
                    [
                      txt(stage.name, { size: 14, weight: 600, color: C.charcoal, width: 230 }),
                      icon("edit", { size: 17, color: C.leaf }),
                    ],
                    { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
                  ),
                  txt(stage.day, { size: 12.5, color: C.secondary }),
                  txt(stage.shares, { size: 12.5, color: C.leaf }),
                ],
                { padding: SPACE.md }
              )
            ),
            { gap: SPACE.sm, width: CONTENT_W }
          ),
          spacer(SPACE.md),
          callout("Shares add up to 100 percent.", "success"),
          spacer(SPACE.xl),
          button("Save", { icon: "check" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildFertiliserLibrary() {
  const products = [
    {
      name: "Urea",
      label: "46-0-0",
      type: "Straight nitrogen",
      price: "RWF 35,000 / 50 kg",
      perKg: "RWF 700",
      supplier: "District agro dealer",
      availability: "Available",
      disabled: false,
    },
    {
      name: "DAP",
      label: "18-46-0",
      type: "Phosphate starter",
      price: "RWF 48,000 / 50 kg",
      perKg: "RWF 960",
      supplier: "District agro dealer",
      availability: "Available",
      disabled: false,
    },
    {
      name: "MOP",
      label: "0-0-60",
      type: "Straight potash",
      price: "RWF 45,000 / 50 kg",
      perKg: "RWF 900",
      supplier: "District agro dealer",
      availability: "Limited stock",
      disabled: false,
    },
    {
      name: "CAN",
      label: "26-0-0",
      type: "Straight nitrogen",
      price: "RWF 32,000 / 50 kg",
      perKg: "RWF 640",
      supplier: "Cooperative supply store",
      availability: "Available",
      disabled: true,
    },
  ];
  return screen("Fertiliser library", {
    children: [
      appBar("Fertiliser library"),
      body(
        [
          inputBox("Search the library", {
            placeholder: true,
            icon: "search",
            width: CONTENT_W,
            textWidth: 240,
          }),
          spacer(SPACE.md),
          wrapRow([chipNode("All", true), chipNode("Used in plans", false), chipNode("Disabled", false)], { gap: 6 }),
          spacer(SPACE.md),
          col(
            products.map((product) =>
              card(
                [
                  row(
                    [
                      iconSurface("grain", {
                        background: product.disabled ? C.sage : C.limeSoft,
                        color: product.disabled ? C.tertiary : C.forest,
                        size: 42,
                      }),
                      spacer(1, SPACE.md),
                      col(
                        [
                          txt(product.name, { kind: "heading", weight: 700, size: 16, color: C.charcoal }),
                          txt(product.type, { size: 12.5, color: C.secondary }),
                        ],
                        { width: 140, gap: 2 }
                      ),
                      switchControl(!product.disabled),
                    ],
                    { width: 326, gap: 0, align: "CENTER" }
                  ),
                  spacer(SPACE.md),
                  wrapRow(
                    [
                      badgeNode(product.label.split("-")[0] + "N - " + product.label.split("-")[1] + "P2O5 - " + product.label.split("-")[2] + "K2O", "forest"),
                      badgeNode("50 kg", "neutral"),
                    ],
                    { gap: 6, width: 326 }
                  ),
                  spacer(SPACE.md),
                  rule(C.divider, 326),
                  keyValue("Price per bag", product.price, { width: 326, emphasis: true }),
                  keyValue("Price per kilogram", product.perKg, { width: 326 }),
                  keyValue("Supplier", product.supplier, { width: 326 }),
                  keyValue("Availability", product.availability, { width: 326 }),
                  spacer(SPACE.xs),
                  wrapRow(
                    [
                      badgeNode("Demonstration data", "demo"),
                      product.disabled ? badgeNode("Disabled", "neutral") : badgeNode("Used in plans", "info"),
                    ],
                    { gap: 6, width: 326 }
                  ),
                ],
                { padding: SPACE.lg, color: product.disabled ? C.cream : C.white }
              )
            ),
            { gap: SPACE.md, width: CONTENT_W }
          ),
          spacer(SPACE.lg),
          row(
            [
              frame({ width: 1, height: 1 }),
              row(
                [icon("plus", { size: 20, color: C.forest }), txt("Add product", { size: 14, weight: 600, color: C.forest })],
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

function buildFertiliserForm() {
  return screen("Fertiliser form", {
    children: [
      appBar("Urea"),
      body(
        [
          field("Product name", "Urea", { required: true }),
          spacer(SPACE.lg),
          field("Product type", "Straight nitrogen"),
          spacer(SPACE.lg),
          field("Nitrogen percentage", "46", { suffix: "%" }),
          spacer(SPACE.md),
          field("Phosphate percentage (P2O5)", "0", { suffix: "%" }),
          spacer(SPACE.md),
          field("Potash percentage (K2O)", "0", { suffix: "%" }),
          spacer(SPACE.lg),
          row(
            [
              field("Bag size in kilograms", "50", { width: 171, suffix: "kg" }),
              field("Price per bag", "35,000", { width: 171, suffix: "RWF" }),
            ],
            { width: CONTENT_W, gap: SPACE.md }
          ),
          spacer(SPACE.lg),
          txt("Currency", { size: 15, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          wrapRow([chipNode("RWF", true), chipNode("USD", false), chipNode("KSh", false), chipNode("USh", false)], { gap: 6 }),
          spacer(SPACE.lg),
          field("Supplier", "District agro dealer", { icon: "location" }),
          spacer(SPACE.lg),
          txt("Availability", { size: 15, weight: 600, color: C.charcoal }),
          spacer(SPACE.sm),
          wrapRow([chipNode("Available", true), chipNode("Limited stock", false), chipNode("Unavailable", false)], { gap: 6 }),
          spacer(SPACE.lg),
          card(
            [
              row(
                [
                  col(
                    [
                      txt("Use this product in plans", { size: 14, weight: 600, color: C.charcoal }),
                      txt("Disabled products are ignored by the calculator.", {
                        size: 12.5,
                        color: C.secondary,
                        width: 240,
                      }),
                    ],
                    { width: 250, gap: 2 }
                  ),
                  switchControl(true),
                ],
                { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
              ),
            ],
            { padding: SPACE.md }
          ),
          spacer(SPACE.lg),
          field("Notes", "Highest nitrogen share of the straight fertilisers stocked locally.", { height: 88 }),
          spacer(SPACE.xl),
          button("Save", { icon: "check" }),
        ],
        { paddingBottom: SPACE.xxl }
      ),
    ],
  });
}

function buildCalculatorPlot() {
  return calculatorFrame(
    "Calculator step 1 plot",
    0,
    [
      txt("Use a saved plot", { size: 16, weight: 600, color: C.charcoal }),
      spacer(SPACE.md),
      wrapRow(
        [
          chipWithIcon("Kibuye hill plot · 0.50 ha", true, "leaf"),
          chipWithIcon("Muyanza bean plot · 25 ares", false, "leaf"),
          chipWithIcon("Home vegetable garden · 1,200 m2", false, "leaf"),
        ],
        { gap: SPACE.md }
      ),
      spacer(SPACE.lg),
      row(
        [
          frame({
            width: 18,
            height: 18,
            radius: RADIUS.pill,
            stroke: C.tertiary,
            strokeWeight: 1.6,
          }),
          txt("Calculate without saving a plot", { size: 14, color: C.secondary }),
        ],
        { gap: SPACE.sm, align: "CENTER" }
      ),
      spacer(SPACE.xl),
      txt("Choose a crop", { size: 16, weight: 600, color: C.charcoal }),
      spacer(SPACE.md),
      inputBox("Search crops", {
        placeholder: true,
        icon: "search",
        width: CONTENT_W,
        textWidth: 240,
      }),
      spacer(SPACE.md),
      wrapRow(
        [
          chipWithIcon("Maize", true, "leaf"),
          chipWithIcon("Common beans", false, "grain"),
          chipWithIcon("Irish potatoes", false, "drop"),
          chipWithIcon("Tomatoes", false, "leaf"),
          chipWithIcon("Rice", false, "drop"),
          chipWithIcon("Leafy vegetables", false, "leaf"),
        ],
        { gap: SPACE.md }
      ),
    ],
    { back: "Cancel" }
  );
}

function buildCalculatorSoil() {
  return calculatorFrame(
    "Calculator step 2 soil",
    1,
    [
      txt("Plot area", { size: 16, weight: 600, color: C.charcoal }),
      spacer(SPACE.md),
      card(
        [
          row(
            [
              iconSurface("grid", { background: C.sage, color: C.forest }),
              spacer(1, SPACE.md),
              col(
                [
                  txt("Kibuye hill plot", { size: 14, weight: 600, color: C.charcoal }),
                  txt("0.50 ha · 5,000 m2", { size: 12.5, color: C.secondary }),
                ],
                { width: 170, gap: 2 }
              ),
              txt("0.50 ha", { kind: "heading", weight: 700, size: 16, color: C.forest }),
            ],
            { width: 294, gap: 0, align: "CENTER" }
          ),
        ],
        { padding: SPACE.md }
      ),
      spacer(SPACE.lg),
      field("Soil test nitrogen", "0", { hint: "Optional, in kilograms per hectare", suffix: "kg/ha" }),
      spacer(SPACE.md),
      callout("Soil type alone cannot tell you exactly what your soil holds. A soil test gives a much better answer.", "earth"),
      spacer(SPACE.lg),
      field("Notes", "Optional", { height: 82, placeholder: true }),
    ],
    { back: "Back" }
  );
}

function nutrientCard(title, helper, value) {
  return card(
    [
      row(
        [
          txt(title, { size: 14, weight: 600, color: C.charcoal, width: 170 }),
          inputBox(String(value), {
            width: 120,
            height: 40,
            suffix: "kg/ha",
            textWidth: 40,
          }),
        ],
        { width: 294, justify: "SPACE_BETWEEN", align: "CENTER" }
      ),
      spacer(SPACE.xs),
      txt(helper, { size: 12.5, color: C.secondary, width: 294 }),
    ],
    { padding: SPACE.md }
  );
}

function buildCalculatorNutrients() {
  return calculatorFrame(
    "Calculator step 3 nutrients",
    2,
    [
      txt("Nutrient targets", { size: 16, weight: 600, color: C.charcoal }),
      spacer(SPACE.xs),
      txt("Targets are kilograms of nutrient per hectare for the crop you selected.", {
        size: 14,
        color: C.secondary,
        width: CONTENT_W,
      }),
      spacer(SPACE.lg),
      callout("These values are demonstration data, not a verified regional recommendation. Confirm them with an agronomist or your extension officer.", "warning"),
      spacer(SPACE.lg),
      nutrientCard("Nitrogen (N)", "Nitrogen drives leaf and stem growth.", 120),
      spacer(SPACE.md),
      nutrientCard("Phosphate (P2O5)", "Phosphate supports roots, flowers and early vigour.", 60),
      spacer(SPACE.md),
      nutrientCard("Potash (K2O)", "Potash supports tubers, grains and disease resistance.", 40),
      spacer(SPACE.lg),
      callout("Source: Demonstration recommendation modelled on common East African extension guidance", "neutral"),
      spacer(SPACE.lg),
      button("Reset · Maize", { variant: "secondary", icon: "sync" }),
    ],
    { back: "Back" }
  );
}

function buildCalculatorProducts() {
  return calculatorFrame(
    "Calculator step 4 products",
    3,
    [
      row(
        [
          txt("Products you can buy", { size: 16, weight: 600, color: C.charcoal, width: 220 }),
          txt("4 selected", { size: 13, weight: 600, color: C.leaf }),
        ],
        { width: CONTENT_W, justify: "SPACE_BETWEEN", align: "CENTER" }
      ),
      spacer(SPACE.xs),
      txt("Only the products you select are used in the plan. Disabled or unavailable products are ignored.", {
        size: 12.5,
        color: C.secondary,
        width: CONTENT_W,
        lineHeight: 145,
      }),
      spacer(SPACE.md),
      row([quietButton("Select all"), quietButton("Clear selection")], { gap: SPACE.sm }),
      spacer(SPACE.sm),
      productTile(
        { name: "Urea", label: "46-0-0", type: "Straight nitrogen", bag: "50", availability: "Available" },
        true,
        "RWF 35,000 / bag"
      ),
      spacer(SPACE.md),
      productTile(
        { name: "DAP", label: "18-46-0", type: "Phosphate starter", bag: "50", availability: "Available" },
        true,
        "RWF 48,000 / bag"
      ),
      spacer(SPACE.md),
      productTile(
        { name: "MOP", label: "0-0-60", type: "Straight potash", bag: "50", availability: "Limited stock" },
        true,
        "RWF 45,000 / bag"
      ),
      spacer(SPACE.md),
      productTile(
        { name: "NPK 17-17-17", label: "", type: "Compound blend", bag: "50", availability: "Available" },
        true,
        "RWF 42,000 / bag"
      ),
    ],
    { back: "Back" }
  );
}

function buildCalculatorReview() {
  return calculatorFrame(
    "Calculator step 5 review",
    4,
    [
      txt("Review and calculate", { size: 16, weight: 600, color: C.charcoal }),
      spacer(SPACE.lg),
      card(
        [
          keyValue("Plot", "Kibuye hill plot", { width: 294 }),
          keyValue("Area", "0.50 ha (5,000 m2)", { width: 294 }),
          keyValue("Crop", "Maize", { width: 294 }),
          keyValue("Soil type", "Loamy", { width: 294 }),
          keyValue("Nitrogen (N)", "120 kg/ha", { width: 294 }),
          keyValue("Phosphate (P2O5)", "60 kg/ha", { width: 294 }),
          keyValue("Potash (K2O)", "40 kg/ha", { width: 294 }),
          keyValue("Products", "4", { width: 294 }),
        ],
        { padding: SPACE.lg }
      ),
      spacer(SPACE.md),
      col(
        [
          ["Urea 46-0-0", "RWF 35,000"],
          ["DAP 18-46-0", "RWF 48,000"],
          ["MOP 0-0-60", "RWF 45,000"],
          ["NPK 17-17-17", "RWF 42,000"],
        ].map((entry) =>
          card(
            [
              row(
                [
                  icon("check", { size: 18, color: C.leaf }),
                  spacer(1, SPACE.sm),
                  txt(entry[0], { size: 14, color: C.charcoal, width: 240 }),
                  txt(entry[1], { size: 13, weight: 600, color: C.secondary }),
                ],
                { width: 334, align: "CENTER", justify: "SPACE_BETWEEN" }
              ),
            ],
            { padding: SPACE.md }
          )
        ),
        { gap: SPACE.sm, width: CONTENT_W }
      ),
      spacer(SPACE.md),
      callout("These values are demonstration data, not a verified regional recommendation. Confirm them with an agronomist or your extension officer.", "warning"),
    ],
    { back: "Back", next: "Calculate fertiliser", nextIcon: "calculate" }
  );
}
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
