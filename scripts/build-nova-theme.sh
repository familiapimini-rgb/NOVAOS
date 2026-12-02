#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UPSTREAM="$ROOT/vendor/upstream/lordos"
EXPECTED="fdf0818c2bcafbe84e38b420507d60ce3326d619"

[[ -d "$UPSTREAM/.git" || -f "$UPSTREAM/.git" ]] || {
  echo "Falta el submódulo vendor/upstream/lordos. Ejecuta checkout con submodules: recursive." >&2
  exit 2
}
ACTUAL="$(git -C "$UPSTREAM" rev-parse HEAD)"
[[ "$ACTUAL" == "$EXPECTED" ]] || {
  echo "Pin upstream incorrecto: esperado $EXPECTED, encontrado $ACTUAL." >&2
  exit 3
}

for f in package.json package-lock.json tools/build-theme.mjs server/Makefile sdk/index.js; do
  [[ -s "$UPSTREAM/$f" ]] || { echo "Falta archivo upstream: $f" >&2; exit 4; }
done

# NOVA's own theme replaces Flow as the default shell in the build workspace.
# The pinned submodule working tree is disposable in CI; upstream itself is never modified.
rm -rf "$UPSTREAM/themes/default"
mkdir -p "$UPSTREAM/themes/default"
cp -a "$ROOT/desktop/nova-theme/." "$UPSTREAM/themes/default/"

if grep -RniE 'LordOS|Lumo|crown' "$ROOT/desktop/nova-theme"; then
  echo "NOVA theme must not contain LordOS branding assets or labels." >&2
  exit 5
fi

cd "$UPSTREAM"
npm ci --no-audit --no-fund
node tools/build-theme.mjs default
[[ -s themes/default/theme.bundle.js ]] || { echo "NOVA theme bundle missing." >&2; exit 6; }
grep -q '"name": "NOVA Glass"' themes/default/theme.json

echo "NOVA Glass theme: bundle built successfully against the pinned native SDK."
echo "This is a theme compilation check, not an ISO or a hardware-validation result."
