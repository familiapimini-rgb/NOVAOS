#!/usr/bin/env bash
set -Eeuo pipefail
ISO="${1:-}"
[[ -s "$ISO" ]] || { echo "Uso: $0 NOVAOS-1.0.0-amd64.iso" >&2; exit 2; }
for c in file xorriso unsquashfs sha256sum grep; do command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 3; }; done
file "$ISO" | grep -q 'ISO 9660'
REPORT="$(xorriso -indev "$ISO" -report_el_torito plain 2>&1)"
printf '%s\n' "$REPORT"
printf '%s\n' "$REPORT" | grep -Eqi '0x00'
printf '%s\n' "$REPORT" | grep -Eqi '0xef'

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
xorriso -osirrox on -indev "$ISO" -extract /live/filesystem.squashfs "$TMP/filesystem.squashfs" >/dev/null 2>&1
[[ -s "$TMP/filesystem.squashfs" ]] || { echo "Falta filesystem.squashfs." >&2; exit 4; }
unsquashfs -s "$TMP/filesystem.squashfs" >/dev/null
unsquashfs -ll "$TMP/filesystem.squashfs" > "$TMP/tree.txt"

required=(
  "usr/lib/lordos/bin/lord-server"
  "usr/lib/lordos/bin/lord-sessiond"
  "usr/lib/lordos/themes/default/theme.bundle.js"
  "usr/lib/lordos/themes/default/theme.json"
  "usr/lib/lordos/themes/greeter/theme.bundle.js"
  "usr/share/plymouth/themes/lordos/nova-mark.png"
  "etc/novaos-release"
  "etc/os-release"
)
for path in "${required[@]}"; do
  grep -Fq "$path" "$TMP/tree.txt" || { echo "Falta en el Live: $path" >&2; exit 5; }
done

unsquashfs -cat "$TMP/filesystem.squashfs" etc/os-release | grep -Fq 'PRETTY_NAME="NOVAOS 1.0.0'
unsquashfs -cat "$TMP/filesystem.squashfs" usr/lib/lordos/themes/default/theme.json | grep -Fq '"name": "NOVA Flow"'
unsquashfs -cat "$TMP/filesystem.squashfs" usr/lib/lordos/themes/greeter/theme.json | grep -Fq '"name": "NOVA Access"'
unsquashfs -cat "$TMP/filesystem.squashfs" etc/hostname | grep -Fq 'novaos-live'

xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" >/dev/null 2>&1
grep -Fq 'NOVAOS' "$TMP/grub.cfg"
if grep -Eqi 'menuentry "LordOS|crown\.png|lumo-celestial' "$TMP/grub.cfg" "$TMP/tree.txt"; then
  echo "Se encontro identidad o arte de marca upstream dentro de la ISO." >&2
  exit 6
fi

ACTUAL="$(sha256sum "$ISO" | awk '{print $1}')"
echo "$ACTUAL  $(basename "$ISO")"
echo "NOVAOS NATIVE ISO QA: PASS"
echo "BIOS + UEFI + ISO9660 + SquashFS + compositor Wayland + greeter + NOVA Flow + NOVA boot identity: PASS"
echo "Prueba física de GPU, Wi-Fi, audio, suspensión, teclado/touchpad y consumo RAM: pendiente."
