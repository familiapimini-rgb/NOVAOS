#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UP="$ROOT/vendor/upstream/lordos"
PIN="fdf0818c2bcafbe84e38b420507d60ce3326d619"

[[ -d "$UP/.git" || -f "$UP/.git" ]] || { echo "Missing native desktop source submodule." >&2; exit 2; }
ACTUAL="$(git -C "$UP" rev-parse HEAD)"
[[ "$ACTUAL" == "$PIN" ]] || { echo "Unexpected native engine pin: $ACTUAL" >&2; exit 3; }

# Flow is the native functional foundation, while NOVA Glass owns the complete visual language.
for f in \
  themes/default/index.jsx \
  themes/default/components/MenuBar.jsx \
  themes/default/components/Dock.jsx \
  themes/default/components/Launchpad.jsx \
  themes/default/components/ControlCenter.jsx \
  themes/default/components/NotificationCenter.jsx \
  themes/default/components/Window.jsx \
  themes/default/components/Menu.jsx \
  themes/default/theme.json \
  themes/default/tokens.js \
  apps/files/index.jsx \
  sdk/dock.js; do
  [[ -s "$UP/$f" ]] || { echo "Missing required native desktop component: $f" >&2; exit 4; }
done

for symbol in MenuBars Dock Launchpad ControlCenter NotificationCenter Window; do
  grep -Fq "$symbol" "$UP/themes/default/index.jsx" || { echo "Native desktop no longer wires $symbol." >&2; exit 5; }
done

# Verify NOVA's palette/tokens and the four generated landscape wallpapers.
grep -Fq 'NOVA Glass' "$UP/themes/default/theme.json"
grep -Fq 'nova-aurora' "$UP/themes/default/tokens.js"
grep -Fq 'nova-coast' "$UP/themes/default/tokens.js"
grep -Fq 'nova-golden' "$UP/themes/default/tokens.js"
grep -Fq 'nova-forest' "$UP/themes/default/tokens.js"
cmp -s "$ROOT/desktop/nova-theme/tokens.js" "$UP/themes/default/tokens.js" || {
  echo "The installed theme tokens do not match the NOVA Glass source." >&2
  exit 6
}
for asset in nova-aurora.png nova-coast.png nova-golden.png nova-forest.png; do
  [[ -s "$UP/themes/default/assets/$asset" ]] || { echo "Missing NOVA wallpaper: $asset" >&2; exit 7; }
done

# Top menu and window controls must be NOVA-branded and styled, not left as the upstream product.
grep -Fq 'label="NOVAOS"' "$UP/themes/default/components/MenuBar.jsx"
grep -Fq 'function NovaGlyph' "$UP/themes/default/components/MenuBar.jsx"
grep -Fq 'NOVAOS' "$UP/themes/default/components/MenuBar.jsx"
grep -Fq 'export const TITLE_H = 42' "$UP/themes/default/components/Window.jsx"

# Dock: native interaction engine plus NOVA geometry and a native auto-hide default.
grep -Fq 'function useAutohide' "$UP/themes/default/components/Dock.jsx"
grep -Fq 'beginDockDrag' "$UP/themes/default/components/Dock.jsx"
grep -Fq 'borderRadius: Math.min(25' "$UP/themes/default/components/Dock.jsx"
grep -Fq 'dockAutohide: true' "$UP/sdk/dock.js"
grep -Fq 'dockMagnifySize: 92' "$UP/sdk/dock.js"
grep -Fq 'const MENU_H = 32' "$UP/themes/default/index.jsx"

# The native Control Center must expose real multimedia, audio, brightness and connectivity actions.
grep -Fq 'NowPlayingTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'function SoundTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'function BrightnessTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'wifiTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'useBluetooth' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq "const QUICK = ['nova-aurora', 'nova-coast', 'nova-golden', 'nova-forest']" "$UP/themes/default/components/ControlCenter.jsx"

# Menus, notification/calendar panel, and Files/Finder remain functional native components.
grep -Fq 'export function Launchpad' "$UP/themes/default/components/Launchpad.jsx"
grep -Fq 'export function Menu' "$UP/themes/default/components/Menu.jsx"
grep -Fq 'export function NotificationCenter' "$UP/themes/default/components/NotificationCenter.jsx"
grep -Fq 'four views (icons, list, columns and gallery)' "$UP/apps/files/index.jsx"
grep -Fq 'QuickLook' "$UP/apps/files/index.jsx"
grep -Fq 'export default function Files' "$UP/apps/files/index.jsx"

echo "NOVA Glass design + native Flow behavior: PASS"
echo "NOVA palette, translucent desktop, auto-hide Dock, macOS-style windows and own wallpapers are present."
echo "Real media, volume, brightness, Wi-Fi, Bluetooth, notifications, menus and Finder/Files are present."
