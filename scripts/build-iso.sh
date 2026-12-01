#!/usr/bin/env bash
set -Eeuo pipefail
trap 's=$?; echo "BUILD ERROR línea $LINENO: $BASH_COMMAND" >&2; exit "$s"' ERR
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/output"
MAX_BYTES="${NOVA_MAX_ISO_BYTES:-3500000000}"
cd "$ROOT"
if [[ "$EUID" -ne 0 ]]; then
  command -v sudo >/dev/null 2>&1 || { echo "Ejecuta como root o instala sudo." >&2; exit 2; }
  exec sudo -E "$0" "$@"
fi
[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "La primera edición NOVAOS es amd64." >&2; exit 3; }
FREE_KB="$(df -Pk "$ROOT" | awk 'NR==2 {print $4}')"
MIN_FREE_KB="${NOVA_MIN_FREE_KB:-6291456}"
df -h "$ROOT"
(( FREE_KB >= MIN_FREE_KB )) || { echo "Espacio insuficiente: disponibles ${FREE_KB} KiB; mínimo ${MIN_FREE_KB} KiB." >&2; exit 4; }
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends live-build debootstrap xorriso squashfs-tools grub-pc-bin grub-efi-amd64-bin mtools dosfstools rsync ca-certificates file
chmod +x auto/config config/hooks/live/*.hook.chroot
lb clean
./auto/config
lb build 2>&1 | tee "$ROOT/build.log"
ISO_SOURCE="$ROOT/live-image-amd64.hybrid.iso"
[[ -s "$ISO_SOURCE" ]] || { echo "live-build no produjo live-image-amd64.hybrid.iso." >&2; exit 5; }
mkdir -p "$OUT"
mv -- "$ISO_SOURCE" "$OUT/NOVAOS-1.0.0-amd64.iso"
# Remove the large live-build working trees before Release packaging needs
# temporary room for split parts. The final ISO now lives safely in output/.
if ! lb clean --all; then
  echo "Aviso: lb clean --all no terminó; limpiando directorios temporales conocidos." >&2
  rm -rf "$ROOT/chroot" "$ROOT/cache" "$ROOT/binary" "$ROOT/.build"
fi
apt-get clean
rm -rf /var/lib/apt/lists/*
df -h "$ROOT"
SIZE="$(stat -c '%s' "$OUT/NOVAOS-1.0.0-amd64.iso")"
(( SIZE <= MAX_BYTES )) || { echo "ISO supera 3.5 GB: $SIZE bytes." >&2; exit 6; }
(cd "$OUT" && sha256sum NOVAOS-1.0.0-amd64.iso > NOVAOS-1.0.0-amd64.iso.sha256)
echo "ISO creada: $OUT/NOVAOS-1.0.0-amd64.iso ($SIZE bytes)"
cat "$OUT/NOVAOS-1.0.0-amd64.iso.sha256"
