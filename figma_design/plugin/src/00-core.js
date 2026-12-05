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
