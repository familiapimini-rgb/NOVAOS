#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UPSTREAM="$ROOT/vendor/upstream/lordos"
EXPECTED="fdf0818c2bcafbe84e38b420507d60ce3326d619"

[[ -d "$UPSTREAM/.git" || -f "$UPSTREAM/.git" ]] || {
  echo "Falta el submódulo vendor/upstream/lordos." >&2; exit 2;
}
ACTUAL="$(git -C "$UPSTREAM" rev-parse HEAD)"
[[ "$ACTUAL" == "$EXPECTED" ]] || { echo "Pin upstream incorrecto: $ACTUAL" >&2; exit 3; }

python3 "$ROOT/scripts/prepare-novaos-flow.py"

# Keep the entire upstream Flow implementation: desktop coordinator, seven UI components,
# SDK wiring, window manager, dock gestures/animations, widgets, launcher and control center.
# Only NOVA-authored metadata and visual tokens replace the upstream defaults.
for f in index.jsx components/Dock.jsx components/MenuBar.jsx components/Launchpad.jsx \
         components/ControlCenter.jsx components/NotificationCenter.jsx components/Window.jsx \
         components/Menu.jsx; do
  [[ -s "$UPSTREAM/themes/default/$f" ]] || { echo "Falta Flow original: $f" >&2; exit 4; }
done
install -m 644 "$ROOT/desktop/nova-theme/theme.json" "$UPSTREAM/themes/default/theme.json"
install -m 644 "$ROOT/desktop/nova-theme/tokens.js" "$UPSTREAM/themes/default/tokens.js"

cd "$UPSTREAM"
npm ci --no-audit --no-fund
node tools/build-theme.mjs default greeter app-host theme-host sysapps
[[ -s themes/default/theme.bundle.js ]] || { echo "No se genero el bundle NOVA Flow." >&2; exit 5; }
[[ -s themes/greeter/theme.bundle.js ]] || { echo "No se genero NOVA Access." >&2; exit 6; }
grep -q '"name": "NOVA Flow"' themes/default/theme.json
grep -q '"name": "NOVA Access"' themes/greeter/theme.json

echo "NOVA Flow + NOVA Access: bundles nativos compilados."
echo "Componentes del Flow original conservados; solo identidad y recursos visibles adaptados."
