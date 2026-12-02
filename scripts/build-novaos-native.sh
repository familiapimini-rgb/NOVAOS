#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UP="$ROOT/vendor/upstream/lordos"
WORK="${NOVA_WORK_DIR:-/var/tmp/novaos-flow-native}"
OUT="$WORK/out"
mkdir -p "$OUT" "$ROOT/output"
trap 's=$?; if (( s != 0 )); then echo "NOVAOS native build failed at line $LINENO (exit $s)." >&2; fi' EXIT

[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "La primera ISO NOVAOS es amd64." >&2; exit 2; }
[[ -d "$UP/server" ]] || { echo "Falta el submodulo LordOS." >&2; exit 3; }
df -h "$ROOT" "$WORK"

python3 "$ROOT/scripts/prepare-novaos-flow.py"
"$ROOT/scripts/build-nova-theme.sh"

cd "$UP"
echo "== Compilando compositor, gestor de sesiones y helpers nativos"
sh tools/tts/fetch-audiocpp.sh
sh tools/upscale/fetch-ncnn.sh
make -C server -j"$(nproc)"

echo "== Generando splash NOVA y menu de arranque"
python3 tools/boot/gen-boot-assets.py

echo "== Empaquetando rclone verificado"
sh tools/iso/mkdeb-rclone.sh "$OUT" amd64

echo "== Construyendo imagen Live nativa Wayland en Debian 13"
if [[ "$EUID" -eq 0 ]]; then
  tools/iso/build.sh "$WORK"
else
  sudo -E tools/iso/build.sh "$WORK"
fi

VERSION="$(sed -n 's/.*"version": *"\([^"]*\)".*/\1/p' package.json | head -1)"
NATIVE_ISO="$OUT/lordos-live-${VERSION}-amd64.iso"
[[ -s "$NATIVE_ISO" ]] || { echo "No se produjo la imagen nativa esperada: $NATIVE_ISO" >&2; exit 4; }
DEST="$ROOT/output/NOVAOS-1.0.0-amd64.iso"
install -m 644 "$NATIVE_ISO" "$DEST"
(cd "$ROOT/output" && sha256sum NOVAOS-1.0.0-amd64.iso > NOVAOS-1.0.0-amd64.iso.sha256)
echo "ISO NOVAOS nativa compilada: $DEST"
stat -c 'Tamaño: %s bytes' "$DEST"
SOURCES="$OUT/lordos-live-${VERSION}-amd64.sources.tsv"
if [[ -s "$SOURCES" ]]; then
  install -m 644 "$SOURCES" "$ROOT/output/NOVAOS-1.0.0-amd64.sources.tsv"
fi
cat "$ROOT/output/NOVAOS-1.0.0-amd64.iso.sha256"
