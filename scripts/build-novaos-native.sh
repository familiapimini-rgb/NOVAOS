#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
UP="$ROOT/vendor/upstream/lordos"
WORK="${NOVA_WORK_DIR:-/var/tmp/novaos-flow-native}"
OUT="$WORK/out"
MAX_ISO_BYTES="${NOVA_MAX_ISO_BYTES:-3500000000}"
JOBS="${NOVA_BUILD_JOBS:-$(nproc)}"

mkdir -p "$OUT" "$ROOT/output"
trap 'status=$?; if (( status != 0 )); then echo "NOVAOS Flow build failed (exit $status)." >&2; fi' EXIT

[[ "$(dpkg --print-architecture)" == amd64 ]] || {
  echo "La primera ISO NOVAOS Flow es amd64." >&2
  exit 2
}
[[ -d "$UP/server" ]] || {
  echo "Falta el submódulo vendor/upstream/lordos; ejecuta git submodule update --init --recursive." >&2
  exit 3
}

# Docker compila con UID 0 sobre el workspace montado desde GitHub Actions (UID 1001).
# Marcar el checkout y el submódulo como seguros antes de ejecutar git -C en el constructor.
git config --global --add safe.directory "$ROOT"
git config --global --add safe.directory "$UP"

EXPECTED_UPSTREAM="fdf0818c2bcafbe84e38b420507d60ce3326d619"
ACTUAL_UPSTREAM="$(git -C "$UP" rev-parse HEAD)"
[[ "$ACTUAL_UPSTREAM" == "$EXPECTED_UPSTREAM" ]] || {
  echo "Pin LordOS no esperado: $ACTUAL_UPSTREAM (se requiere $EXPECTED_UPSTREAM)." >&2
  exit 4
}

df -h "$ROOT" "$WORK"

echo "== Preparando y compilando la interfaz NOVA Flow desde los componentes originales de Flow"
"$ROOT/scripts/build-nova-theme.sh"

cd "$UP"
echo "== Descargando las dos dependencias externas fijadas por upstream"
sh tools/tts/fetch-audiocpp.sh
sh tools/upscale/fetch-ncnn.sh

echo "== Comprobando encabezados de FreeRDP 3 y WinPR antes de compilar"
if ! pkg-config --exists freerdp3 freerdp-client3 winpr3; then
  echo "Faltan los metadatos de desarrollo freerdp3/freerdp-client3/winpr3; instala freerdp3-dev y libwinpr3-dev." >&2
  exit 8
fi
RDP_CFLAGS="$(pkg-config --cflags freerdp3 freerdp-client3 winpr3)"
if [[ -z "$RDP_CFLAGS" ]]; then
  echo "pkg-config no devolvió las rutas de inclusión de FreeRDP/WinPR." >&2
  exit 9
fi
printf '#include <freerdp/addin.h>\n#include <freerdp/client.h>\n#include <winpr/synch.h>\n' | \
  cc $RDP_CFLAGS -x c -fsyntax-only - || {
    echo "No se pueden resolver los encabezados de FreeRDP 3/WinPR con pkg-config." >&2
    exit 10
  }

echo "== Compilando compositor Wayland, servidor de sesión y procesos nativos"
make -C server -j"$JOBS"

echo "== Generando splash NOVA y menú de arranque"
python3 tools/boot/gen-boot-assets.py
# El upstream trae PNG de corona rastreados en el árbol. El tema NOVA usa nova-mark.png;
# eliminar los PNG antiguos antes de empaquetar para que nunca lleguen al medio Live.
for asset_dir in tools/boot/plymouth/lordos tools/iso/grub/lordos; do
  find "$asset_dir" -maxdepth 1 -type f -name 'crown*.png' -delete
done
test -s tools/boot/plymouth/lordos/nova-mark.png
test -s tools/iso/grub/lordos/nova-mark.png
if find tools/boot/plymouth/lordos tools/iso/grub/lordos -maxdepth 1 -type f -name 'crown*.png' -print -quit | grep -q .; then
  echo "Quedaron recursos PNG de marca LordOS en los recursos de arranque." >&2
  exit 11
fi

echo "== Empaquetando rclone verificado para el servicio Cloud"
sh tools/iso/mkdeb-rclone.sh "$OUT" amd64

echo "== Construyendo el sistema Live e instalable Debian 13 Trixie"
if (( EUID == 0 )); then
  tools/iso/build.sh "$WORK"
else
  command -v sudo >/dev/null 2>&1 || {
    echo "La construcción necesita root o sudo." >&2
    exit 5
  }
  sudo -E tools/iso/build.sh "$WORK"
fi

VERSION="$(python3 -c 'import json; print(json.load(open("package.json", encoding="utf-8"))["version"])')"
NATIVE_ISO="$OUT/lordos-live-${VERSION}-amd64.iso"
[[ -s "$NATIVE_ISO" ]] || {
  echo "No se produjo la ISO nativa esperada: $NATIVE_ISO" >&2
  exit 6
}

DEST="$ROOT/output/NOVAOS-1.1.0-amd64.iso"
install -m 644 "$NATIVE_ISO" "$DEST"
SIZE="$(stat -c '%s' "$DEST")"
(( SIZE <= MAX_ISO_BYTES )) || {
  echo "La ISO supera el límite de 3.5 GB para USB de 4 GB: $SIZE bytes." >&2
  exit 7
}
(
  cd "$ROOT/output"
  sha256sum NOVAOS-1.1.0-amd64.iso > NOVAOS-1.1.0-amd64.iso.sha256
)
echo "ISO NOVAOS Flow creada: $DEST ($SIZE bytes)"
SOURCES="$OUT/lordos-live-${VERSION}-amd64.sources.tsv"
if [[ -s "$SOURCES" ]]; then
  install -m 644 "$SOURCES" "$ROOT/output/NOVAOS-1.1.0-amd64.sources.tsv"
fi
cat "$ROOT/output/NOVAOS-1.1.0-amd64.iso.sha256"
