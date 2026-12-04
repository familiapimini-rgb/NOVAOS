#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UP="$ROOT/vendor/upstream/lordos"
PIN="fdf0818c2bcafbe84e38b420507d60ce3326d619"

[[ -d "$UP/.git" || -f "$UP/.git" ]] || { echo "Missing LordOS source submodule." >&2; exit 2; }
ACTUAL="$(git -C "$UP" rev-parse HEAD)"
[[ "$ACTUAL" == "$PIN" ]] || { echo "Unexpected Flow source pin: $ACTUAL" >&2; exit 3; }

# These are the original Flow entry point and presentation components. They must stay
# in the compiled desktop; NOVAOS must not substitute a parallel hand-written shell.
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
  apps/files/index.jsx; do
  [[ -s "$UP/$f" ]] || { echo "Missing original Flow interface component: $f" >&2; exit 4; }
done

# The shell composition must use Flow's complete, native component set.
for symbol in MenuBars Dock Launchpad ControlCenter NotificationCenter Window; do
  grep -Fq "$symbol" "$UP/themes/default/index.jsx" || { echo "Flow shell no longer wires $symbol." >&2; exit 5; }
done
grep -Fq 'StatusItems' "$UP/themes/default/components/MenuBar.jsx"
grep -Fq 'onControlCenter' "$UP/themes/default/components/MenuBar.jsx"
grep -Fq 'export function ControlCenter' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'function SoundTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'function BrightnessTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'NowPlayingTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'wifiTile' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'useBluetooth' "$UP/themes/default/components/ControlCenter.jsx"
grep -Fq 'beginDockDrag' "$UP/themes/default/components/Dock.jsx"
grep -Fq 'dockAutohide' "$UP/themes/default/index.jsx"
grep -Fq 'dockMagnify' "$UP/themes/default/index.jsx"
grep -Fq 'export function Launchpad' "$UP/themes/default/components/Launchpad.jsx"
grep -Fq 'beginDockDrag' "$UP/themes/default/components/Launchpad.jsx"
grep -Fq 'export const Window' "$UP/themes/default/components/Window.jsx"
grep -Fq 'export function Menu' "$UP/themes/default/components/Menu.jsx"
grep -Fq 'export function NotificationCenter' "$UP/themes/default/components/NotificationCenter.jsx"

# The Flow Finder-equivalent is the upstream Files app, not a decorative NOVA mockup.
grep -Fq 'four views (icons, list, columns and gallery)' "$UP/apps/files/index.jsx"
grep -Fq 'QuickLook' "$UP/apps/files/index.jsx"
grep -Fq 'export default function Files' "$UP/apps/files/index.jsx"

# NOVAOS may adapt OS identity and brand artwork, but must not overlay a different
# theme implementation or replace Flow's visual design tokens.
TMP="$(mktemp)"
trap 'rm -f "$TMP"' EXIT
git -C "$UP" show "$PIN:themes/default/tokens.js" > "$TMP"
cmp -s "$TMP" "$UP/themes/default/tokens.js" || {
  echo "Flow tokens were replaced; remove the visual-theme overlay." >&2
  exit 6
}
git -C "$UP" show "$PIN:themes/default/index.jsx" > "$TMP"
cmp -s "$TMP" "$UP/themes/default/index.jsx" || {
  echo "Flow desktop entry point was replaced; use the pinned upstream Flow UI." >&2
  exit 7
}

# The primary visual controls must also remain byte-for-byte original. Distribution
# branding is not allowed to replace the Flow top bar or Dock artwork/interactions.
for f in \
  themes/default/components/MenuBar.jsx \
  themes/default/components/Dock.jsx \
  themes/default/components/Launchpad.jsx \
  themes/default/components/NotificationCenter.jsx \
  themes/default/components/Window.jsx \
  themes/default/components/Menu.jsx; do
  git -C "$UP" show "$PIN:$f" > "$TMP"
  cmp -s "$TMP" "$UP/$f" || {
    echo "Flow UI component was modified: $f" >&2
    exit 9
  }
done

echo "Flow interface parity: PASS"
echo "Original Flow shell, window UI, Dock, Launchpad, menus, notifications, Quick Settings and Files are present."
echo "Original Flow entry point, visual tokens, Menu Bar, Dock, Launcher, windows and menus are preserved byte-for-byte."
