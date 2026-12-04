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

# The canonical GUI is LordOS Flow itself. NOVAOS adapts the OS integration and product
# identity, but does not substitute a second JSX shell, a custom token set or a visual reskin.
python3 "$ROOT/scripts/prepare-novaos-flow.py"

# Give the bundled desktop a NOVAOS product label without replacing the original Flow layout,
# components, interactions, theme tokens or supported controls.
python3 - "$UPSTREAM/themes/default/theme.json" <<'PY'
import json, sys
from pathlib import Path
p = Path(sys.argv[1])
data = json.loads(p.read_text(encoding="utf-8"))
data["name"] = "NOVA Flow"
data["description"] = "Interfaz nativa Flow conservada e integrada en NOVAOS."
p.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
PY

bash "$ROOT/scripts/verify-flow-interface-parity.sh"

# Build the pinned original Flow desktop and its greeter. The upstream default theme entry point,
# components and tokens are compiled in place; no desktop/nova-theme overlay is copied over them.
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

echo "NOVA Flow: interfaz original Flow compilada con su JSX, componentes e identidad visual conservados."
echo "NOVAOS: la identidad de la distribución y las integraciones de sistema se preparan por separado."
echo "Classic/Luna/Workspaces: bundles y manifiesto de paquete opcional listos."
