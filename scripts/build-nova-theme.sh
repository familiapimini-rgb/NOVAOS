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

# Build NOVA's independent shell entry point and its own components. The upstream Flow
# components stay in the source checkout for provenance/reference, but are not the active shell.
[[ -s "$ROOT/desktop/nova-theme/index.jsx" ]] || { echo "Falta el entry point del shell NOVA." >&2; exit 4; }
[[ -s "$ROOT/desktop/nova-theme/components/ControlCenter.jsx" ]] || { echo "Falta el Control Center nativo de NOVA." >&2; exit 5; }
install -m 644 "$ROOT/desktop/nova-theme/index.jsx" "$UPSTREAM/themes/default/index.jsx"
install -m 644 "$ROOT/desktop/nova-theme/theme.json" "$UPSTREAM/themes/default/theme.json"
install -m 644 "$ROOT/desktop/nova-theme/tokens.js" "$UPSTREAM/themes/default/tokens.js"
install -d "$UPSTREAM/themes/default/components"
cp -a "$ROOT/desktop/nova-theme/components/." "$UPSTREAM/themes/default/components/"

cd "$UPSTREAM"
npm ci --no-audit --no-fund
node tools/build-theme.mjs
[[ -s themes/default/theme.bundle.js ]] || { echo "No se genero el bundle NOVA Flow." >&2; exit 5; }
grep -Fq 'NOVA_NATIVE_SHELL_1' themes/default/theme.bundle.js || {
  echo "El bundle default no contiene la huella del shell NOVA nativo." >&2; exit 9;
}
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
echo "Shell NOVA nativo compilado desde desktop/nova-theme; Flow upstream no es el shell activo."
