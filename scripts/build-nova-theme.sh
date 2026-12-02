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

# Keep the complete upstream desktop set required by its ISO packager:
# Flow, greeter, and the optional Classic/Luna/Workspaces theme package.
# NOVA identity replaces only the default Flow and greeter surfaces; the other themes
# remain optional upstream desktops, with their original MIT/third-party notices intact.
for f in index.jsx components/Dock.jsx components/MenuBar.jsx components/Launchpad.jsx \
         components/ControlCenter.jsx components/NotificationCenter.jsx components/Window.jsx \
         components/Menu.jsx; do
  [[ -s "$UPSTREAM/themes/default/$f" ]] || { echo "Falta Flow original: $f" >&2; exit 4; }
done
install -m 644 "$ROOT/desktop/nova-theme/theme.json" "$UPSTREAM/themes/default/theme.json"
install -m 644 "$ROOT/desktop/nova-theme/tokens.js" "$UPSTREAM/themes/default/tokens.js"

cd "$UPSTREAM"
npm ci --no-audit --no-fund
node tools/build-theme.mjs
[[ -s themes/default/theme.bundle.js ]] || { echo "No se genero el bundle NOVA Flow." >&2; exit 5; }
[[ -s themes/greeter/theme.bundle.js ]] || { echo "No se genero NOVA Access." >&2; exit 6; }
grep -q '"name": "NOVA Flow"' themes/default/theme.json
grep -q '"name": "NOVA Access"' themes/greeter/theme.json
for id in classic luna workspaces; do
  [[ -s "themes/$id/theme.bundle.js" ]] || { echo "No se generó el tema opcional upstream: $id" >&2; exit 7; }
done
[[ -s code-manifest.d/lordos-themes.json ]] || { echo "No se generó el manifiesto del paquete opcional lordos-themes." >&2; exit 8; }
grep -Fq '"package": "lordos-themes"' code-manifest.d/lordos-themes.json
grep -Fq '"lordos": "0.8.9.6.3"' code-manifest.d/lordos-themes.json

echo "NOVA Flow + NOVA Access: bundles nativos compilados."
echo "Classic/Luna/Workspaces: bundles y manifiesto de paquete opcional listos."
echo "Todos los componentes originales de Flow se conservan; NOVA aporta la identidad principal."
