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
