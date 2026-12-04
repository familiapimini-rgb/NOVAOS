// NOVA Flow visual system: NOVA-authored presentation tokens for parity with the LordOS Flow experience.
// The native Wayland compositor and SDK provide infrastructure; the desktop shell is implemented by NOVAOS.
export const accents = {
  nova: '#63d7e6',
  ocean: '#4a9ff0',
  violet: '#a99aff',
  rose: '#f18aa8',
  graphite: '#92a5b8',
  forest: '#58c9a5',
};

// Keep the theme's own abstract wallpapers; do not surface upstream LordOS/Lumo wallpaper collections.
export const wallpapers = [
  { id: 'aurora', category: 'gradients', name: 'NOVA Aurora', nameKey: 'shell.wallpaper.aurora', src: 'assets/aurora.png', thumb: 'assets/thumbs/aurora.jpg' },
  { id: 'ocean', category: 'gradients', name: 'NOVA Ocean', nameKey: 'shell.wallpaper.ocean', src: 'assets/ocean.png', thumb: 'assets/thumbs/ocean.jpg' },
  { id: 'sunset', category: 'gradients', name: 'NOVA Sunset', nameKey: 'shell.wallpaper.sunset', src: 'assets/sunset.png', thumb: 'assets/thumbs/sunset.jpg' },
  { id: 'graphite', category: 'gradients', name: 'NOVA Graphite', nameKey: 'shell.wallpaper.graphite', src: 'assets/graphite.png', thumb: 'assets/thumbs/graphite.jpg' },
];

export function makeTheme({ mode = 'dark', accent = 'nova', effects = true } = {}) {
  const dark = mode !== 'light';
  const glass = effects !== false;
  return {
    mode: dark ? 'dark' : 'light',
    accent: accents[accent] || accents.nova,
    accentName: accents[accent] ? accent : 'nova',
    accents,
    wallpapers,
    effects: glass,
    text: dark ? '#f4f8fc' : '#162537',
    textDim: dark ? 'rgba(229,240,250,.62)' : 'rgba(27,47,68,.60)',
    windowBg: dark ? 'rgba(19,31,45,.94)' : 'rgba(250,253,255,.96)',
    sidebarBg: dark ? 'rgba(25,41,58,.96)' : 'rgba(235,243,249,.96)',
    separator: dark ? 'rgba(227,241,252,.13)' : 'rgba(19,49,73,.13)',
    hover: dark ? 'rgba(226,244,255,.09)' : 'rgba(22,65,91,.07)',
    control: dark ? 'rgba(233,246,255,.13)' : 'rgba(24,65,94,.10)',
    inputBg: dark ? 'rgba(5,16,27,.56)' : 'rgba(255,255,255,.86)',
    menuBg: dark ? 'rgba(14,27,42,.78)' : 'rgba(247,252,255,.80)',
    menuText: dark ? '#f4f8fc' : '#162537',
    menuTextDim: dark ? 'rgba(244,248,252,.62)' : 'rgba(22,37,55,.55)',
    menuHover: dark ? 'rgba(99,215,230,.19)' : 'rgba(35,143,164,.12)',
    panelBg: dark
      ? (glass ? 'rgba(20,37,55,.70)' : '#172a3d')
      : (glass ? 'rgba(245,251,255,.76)' : '#f3f8fc'),
    windowBorder: dark ? 'rgba(222,241,255,.19)' : 'rgba(35,74,102,.17)',
    titleBg: dark ? 'rgba(24,41,58,.90)' : 'rgba(242,248,252,.92)',
    dockBg: dark ? 'rgba(14,29,45,.54)' : 'rgba(242,249,253,.57)',
    dockBorder: dark ? 'rgba(222,241,255,.25)' : 'rgba(255,255,255,.82)',
    lightOff: dark ? '#506276' : '#c5d5e1',
    scrollThumb: dark ? 'rgba(255,255,255,.30)' : 'rgba(15,44,68,.27)',
    scrollThumbHover: dark ? 'rgba(255,255,255,.48)' : 'rgba(15,44,68,.42)',
    blur: glass ? 28 : 0,
  };
}
