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

# Generate NOVA's own backgrounds, then layer NOVA's visual language over Flow's real
# native components. Flow continues to provide the compositor, window manager and actions.
python3 "$ROOT/scripts/generate-nova-wallpapers.py"
python3 "$ROOT/scripts/prepare-novaos-flow.py"
install -m 644 "$ROOT/desktop/nova-theme/theme.json" "$UPSTREAM/themes/default/theme.json"

# Check that the NOVA Glass identity is present and that the native controls still exist.
bash "$ROOT/scripts/verify-flow-interface-parity.sh"

cd "$UPSTREAM"
npm ci --no-audit --no-fund
node tools/build-theme.mjs
[[ -s themes/default/theme.bundle.js ]] || { echo "No se genero el bundle NOVA Glass." >&2; exit 5; }
[[ -s themes/greeter/theme.bundle.js ]] || { echo "No se genero NOVA Access." >&2; exit 6; }
grep -q '"name": "NOVA Glass"' themes/default/theme.json
grep -q '"name": "NOVA Access"' themes/greeter/theme.json
for id in classic luna workspaces; do
  [[ -s "themes/$id/theme.bundle.js" ]] || { echo "No se generó el tema opcional upstream: $id" >&2; exit 7; }
done
[[ -s code-manifest.d/lordos-themes.json ]] || { echo "No se generó el manifiesto del paquete opcional lordos-themes." >&2; exit 8; }
grep -Fq '"package": "lordos-themes"' code-manifest.d/lordos-themes.json
grep -Fq '"lordos": "0.8.9.6.3"' code-manifest.d/lordos-themes.json

echo "NOVA Glass: fondos originales, paleta propia y estilo glass compilados."
echo "Flow native: gestor de ventanas, Dock, menús y controles del sistema conservados e integrados."
echo "NOVA Access: greeter y bloqueo nativos con identidad NOVAOS."
echo "Classic/Luna/Workspaces: bundles y manifiesto de paquete opcional listos."
