#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UPSTREAM="$ROOT/vendor/upstream/lordos"
EXPECTED="fdf0818c2bcafbe84e38b420507d60ce3326d619"

if [[ ! -d "$UPSTREAM/.git" && ! -f "$UPSTREAM/.git" ]]; then
  echo "No está inicializado vendor/upstream/lordos." >&2
  echo "Ejecuta: git submodule update --init --recursive vendor/upstream/lordos" >&2
  exit 2
fi

ACTUAL="$(git -C "$UPSTREAM" rev-parse HEAD)"
[[ "$ACTUAL" == "$EXPECTED" ]] || {
  echo "LordOS upstream no coincide con el pin revisado." >&2
  echo "Esperado: $EXPECTED" >&2
  echo "Actual:   $ACTUAL" >&2
  exit 3
}

for f in LICENSE THIRD_PARTY.md server/Makefile tools/iso/build.sh tools/build-theme.mjs          runtime/index.js sdk/index.js themes/default/theme.json themes/greeter/theme.json; do
  [[ -s "$UPSTREAM/$f" ]] || { echo "Falta en upstream: $f" >&2; exit 4; }
done

grep -q '^MIT License$' "$UPSTREAM/LICENSE"
grep -q 'QuickJS' "$UPSTREAM/THIRD_PARTY.md"
grep -q 'Wayland' "$UPSTREAM/docs/ARCHITECTURE.md"
grep -q 'Xwayland' "$UPSTREAM/docs/WAYLAND.md"

echo "NOVAOS upstream source pin: PASS ($EXPECTED)"
echo "MIT notice and third-party inventory: present"
echo "This verifies source provenance only; it does not build or validate a NOVAOS ISO."
