// NOVAOS Glass tokens — macOS clarity + Cutefish translucency + LordOS native behavior.
export const accents = {
  ocean: "#69d9e9",
  sky: "#73aafc",
  violet: "#a894ff",
  mint: "#67d8b4",
  rose: "#f28fab",
  amber: "#f2bd75",
};

export const wallpapers = [
  { id: "nova-aurora", category: "nature", name: "Aurora Lake", nameKey: "shell.wallpaper.aurora", src: "assets/nova-aurora.png", thumb: "assets/nova-aurora-thumb.png" },
  { id: "nova-coast", category: "nature", name: "Quiet Coast", nameKey: "shell.wallpaper.ocean", src: "assets/nova-coast.png", thumb: "assets/nova-coast-thumb.png" },
  { id: "nova-golden", category: "city", name: "Golden Gate", nameKey: "shell.wallpaper.sunset", src: "assets/nova-golden.png", thumb: "assets/nova-golden-thumb.png" },
  { id: "nova-forest", category: "nature", name: "Forest Dawn", nameKey: "shell.wallpaper.graphite", src: "assets/nova-forest.png", thumb: "assets/nova-forest-thumb.png" },
];

export function makeTheme({ mode = "dark", accent, effects = true }) {
  const dark = mode === "dark";
  const selected = accents[accent] ? accent : "ocean";
  const palette = accents[selected];
  const blur = effects ? 30 : 0;
  return {
    mode,
    accent: palette,
    accentName: selected,
    accents,
    wallpapers,
    effects,
    // Shared application surfaces.
    text: dark ? "#f3f7fc" : "#182333",
    textDim: dark ? "rgba(226,235,247,.62)" : "rgba(39,55,75,.62)",
    windowBg: dark ? "#172335" : "#f8fbff",
    sidebarBg: dark ? "#1d2c40" : "#edf3f9",
    separator: dark ? "rgba(226,240,255,.105)" : "rgba(31,54,82,.11)",
    hover: dark ? "rgba(218,237,255,.075)" : "rgba(29,64,105,.055)",
    control: dark ? "rgba(206,226,248,.13)" : "rgba(38,75,118,.10)",
    inputBg: dark ? "rgba(5,14,26,.36)" : "rgba(255,255,255,.68)",
    radius: 12,
    controlRadius: 11,
    controlRadiusSmall: 8,
    groupRadius: 14,
    menuRadius: 14,
    menuItemRadius: 9,
    menuHighlight: "subtle",
    selection: "fill",
    inputFocus: "ring",
    buttonBorder: true,
    popupBg: dark ? "rgba(17,29,46,.88)" : "rgba(250,253,255,.94)",
    focusRing: dark ? "rgba(105,217,233,.72)" : "rgba(39,145,190,.68)",
    toolbarBg: dark
      ? "linear-gradient(180deg, rgba(42,61,83,.92), rgba(27,42,61,.88))"
      : "linear-gradient(180deg, rgba(255,255,255,.95), rgba(239,246,253,.92))",
    buttonBg: dark ? "rgba(224,239,255,.10)" : "rgba(255,255,255,.76)",
    stateBorders: {
      normal: dark ? "rgba(231,243,255,.14)" : "rgba(43,77,111,.13)",
      hover: dark ? "rgba(231,243,255,.23)" : "rgba(43,77,111,.21)",
      pressed: dark ? "rgba(105,217,233,.48)" : "rgba(47,151,190,.38)",
      disabled: dark ? "rgba(231,243,255,.06)" : "rgba(43,77,111,.07)",
    },
    bevel: null,
    // Desktop chrome: translucent, separated from the wallpaper by a soft hairline.
    menuBg: dark ? "rgba(16,28,44,.56)" : "rgba(248,252,255,.66)",
    menuText: dark ? "#f2f7ff" : "#18283b",
    menuTextDim: dark ? "rgba(233,242,253,.63)" : "rgba(29,48,72,.58)",
    menuHover: dark ? "rgba(119,205,231,.18)" : "rgba(65,151,204,.14)",
    panelBg: dark
      ? (effects ? "rgba(19,32,51,.74)" : "#1b2b40")
      : (effects ? "rgba(247,251,255,.78)" : "#f2f7fc"),
    windowBorder: dark ? "rgba(224,240,255,.19)" : "rgba(36,70,105,.16)",
    titleBg: dark ? "rgba(25,40,60,.84)" : "rgba(246,250,255,.88)",
    dockBg: dark ? "rgba(18,31,49,.48)" : "rgba(246,251,255,.56)",
    dockBorder: dark ? "rgba(233,245,255,.30)" : "rgba(255,255,255,.78)",
    lightOff: dark ? "rgba(211,228,247,.28)" : "rgba(38,67,99,.22)",
    scrollThumb: dark ? "rgba(232,243,255,.30)" : "rgba(33,60,91,.27)",
    scrollThumbHover: dark ? "rgba(232,243,255,.48)" : "rgba(33,60,91,.42)",
    blur,
    shadow: dark ? "0 18px 54px rgba(1,8,19,.38)" : "0 18px 54px rgba(31,61,92,.18)",
  };
}
