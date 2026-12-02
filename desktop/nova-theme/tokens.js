export const accents = {
  nova: '#70d9e8',
  violet: '#a89aff',
  blue: '#4c9aff',
  graphite: '#91a0b5',
};

export function makeTheme({ mode = 'dark', accent = 'nova', effects = true } = {}) {
  const dark = mode !== 'light';
  const glass = effects !== false;
  return {
    mode: dark ? 'dark' : 'light',
    accent: accents[accent] || accents.nova,
    accents,
    // NOVA's own values: no LordOS wallpaper, logo, mascot or theme assets.
    wallpapers: [],
    text: dark ? '#f4f7fc' : '#172331',
    textDim: dark ? 'rgba(230,239,250,.62)' : 'rgba(31,48,66,.62)',
    windowBg: dark ? '#182331' : '#f8fbff',
    sidebarBg: dark ? '#202e3d' : '#edf3f8',
    separator: dark ? 'rgba(255,255,255,.13)' : 'rgba(20,42,64,.13)',
    hover: dark ? 'rgba(255,255,255,.09)' : 'rgba(25,54,82,.07)',
    control: dark ? 'rgba(255,255,255,.12)' : 'rgba(25,54,82,.10)',
    inputBg: dark ? 'rgba(5,14,23,.52)' : 'rgba(255,255,255,.82)',
    titleBg: dark ? 'rgba(20,32,46,.90)' : 'rgba(247,250,255,.91)',
    panelBg: dark ? 'rgba(20,32,48,.76)' : 'rgba(247,250,255,.76)',
    windowBorder: dark ? 'rgba(230,243,255,.18)' : 'rgba(28,52,78,.16)',
    menuBg: dark ? 'rgba(22,35,51,.83)' : 'rgba(249,252,255,.84)',
    menuHover: dark ? 'rgba(112,217,232,.22)' : 'rgba(22,127,153,.12)',
    dockBg: dark ? 'rgba(18,31,47,.55)' : 'rgba(245,250,255,.62)',
    dockBorder: dark ? 'rgba(230,245,255,.24)' : 'rgba(255,255,255,.85)',
    blur: glass ? 26 : 0,
    shadow: dark ? '0 18px 52px rgba(0,0,0,.38)' : '0 18px 48px rgba(20,42,64,.18)',
    effects: glass,
    radius: 14,
  };
}
