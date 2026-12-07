#!/usr/bin/env bash
set -Eeuo pipefail

ISO="${1:-}"
[[ -n "$ISO" && -s "$ISO" ]] || {
  echo "Uso: $0 output/NOVAOS-1.2.0-amd64.iso" >&2
  exit 2
}
for cmd in file xorriso unsquashfs sha256sum grep awk mcopy mdir sbverify sgdisk; do
  command -v "$cmd" >/dev/null 2>&1 || {
    echo "Falta la herramienta QA: $cmd" >&2
    exit 3
  }
done

file "$ISO" | grep -q 'ISO 9660'
REPORT="$(xorriso -indev "$ISO" -report_el_torito plain 2>&1)"
printf '%s\n' "$REPORT"
# xorriso -report_el_torito plain identifica las plataformas por nombre (BIOS/UEFI),
# no por los códigos numéricos de plataforma 0x00/0xef.
printf '%s\n' "$REPORT" | grep -Eqi 'BIOS'
printf '%s\n' "$REPORT" | grep -Eqi 'UEFI'

# Reject malformed or overlapping GPT layouts, not just missing boot catalog entries.
GPT_REPORT="$(sgdisk -v "$ISO" 2>&1)" || {
  printf '%s\n' "$GPT_REPORT" >&2
  echo "La tabla GPT de NOVAOS no supera la verificación." >&2
  exit 11
}
printf '%s\n' "$GPT_REPORT"
if printf '%s\n' "$GPT_REPORT" | grep -Eqi 'overlap|CRC mismatch|invalid GPT|corrupt'; then
  echo "La tabla GPT de NOVAOS contiene solapamientos o corrupción." >&2
  exit 11
fi

ESP_REPORT="$(sgdisk -i 2 "$ISO" 2>&1)" || {
  printf '%s\n' "$ESP_REPORT" >&2
  echo "Falta la partición ESP GPT número 2." >&2
  exit 12
}
printf '%s\n' "$ESP_REPORT"
if ! printf '%s\n' "$ESP_REPORT" | grep -Eqi 'EF00|EFI system partition'; then
  echo "La partición GPT número 2 no es una EFI System Partition." >&2
  exit 12
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
xorriso -osirrox on -indev "$ISO" -extract /live/filesystem.squashfs "$TMP/filesystem.squashfs" >/dev/null 2>&1
[[ -s "$TMP/filesystem.squashfs" ]] || {
  echo "Falta live/filesystem.squashfs." >&2
  exit 4
}
unsquashfs -s "$TMP/filesystem.squashfs" >/dev/null
unsquashfs -ll "$TMP/filesystem.squashfs" > "$TMP/tree.txt"

required=(
  "usr/lib/lordos/bin/lord-server"
  "usr/lib/lordos/bin/lord-sessiond"
  "usr/lib/lordos/themes/default/theme.bundle.js"
  "usr/lib/lordos/themes/default/theme.json"
  "usr/lib/lordos/themes/default/assets/nova-aurora.png"
  "usr/lib/lordos/themes/default/assets/nova-coast.png"
  "usr/lib/lordos/themes/default/assets/nova-golden.png"
  "usr/lib/lordos/themes/default/assets/nova-forest.png"
  "usr/lib/lordos/themes/greeter/theme.bundle.js"
  "usr/share/plymouth/themes/lordos/nova-mark.png"
  "usr/share/grub/themes/lordos/nova-mark.png"
  "etc/novaos-release"
  "etc/os-release"
  "usr/bin/novaos-hardware-center"
  "usr/libexec/novaos-hwctl"
  "usr/libexec/novaos-driver-manager"
  "usr/local/sbin/novaos-eac-check"
  "etc/systemd/system/novaos-power-limit.service"
  "usr/share/applications/novaos-hardware-center.desktop"
  "usr/share/polkit-1/actions/org.novaos.hardware.policy"
)
for path in "${required[@]}"; do
  grep -Fq "$path" "$TMP/tree.txt" || {
    echo "Falta en el sistema Live: $path" >&2
    exit 5
  }
done

unsquashfs -cat "$TMP/filesystem.squashfs" etc/os-release | grep -Fq 'PRETTY_NAME="NOVAOS 1.2.0'
unsquashfs -cat "$TMP/filesystem.squashfs" etc/novaos-release | grep -Fq 'NOVAOS_VERSION=1.2.0'
unsquashfs -cat "$TMP/filesystem.squashfs" usr/lib/lordos/themes/default/theme.json | grep -Fq '"name": "NOVA Glass"'
unsquashfs -cat "$TMP/filesystem.squashfs" usr/lib/lordos/themes/greeter/theme.json | grep -Fq '"name": "NOVA Access"'
unsquashfs -cat "$TMP/filesystem.squashfs" etc/hostname | grep -Fq 'novaos-live'

# La edición NOVA preview no debe habilitar ni instalar el repositorio ni los fondos de marca upstream.
for forbidden in \
  "usr/lib/lordos/apt/lordos.sources" \
  "etc/apt/sources.list.d/lordos.sources" \
  "usr/share/keyrings/lordos-archive-keyring.gpg" \
  "usr/share/backgrounds/lordos" \
  "usr/lib/lordos/assets/mascot" \
  "usr/share/plymouth/themes/lordos/crown.png" \
  "usr/share/plymouth/themes/lordos/crown@2x.png" \
  "usr/share/grub/themes/lordos/crown.png"; do
  if grep -Fq "$forbidden" "$TMP/tree.txt"; then
    echo "Se detectó un recurso o repositorio upstream que NOVAOS no debe distribuir: $forbidden" >&2
    exit 8
  fi
done


# El escritorio nativo no debe regresar al shell X11 anterior.
for legacy in usr/bin/openbox usr/bin/plank usr/bin/tint2 usr/bin/picom; do
  if grep -Fq "$legacy" "$TMP/tree.txt"; then
    echo "Se detectó el shell X11 anterior: $legacy" >&2
    exit 6
  fi
done

# Debian Secure Boot chain: Microsoft-signed shim -> Debian-signed GRUB -> Debian-signed kernel.
# Read the EFI image's actual ISO path from the El Torito catalog. GRUB's
# staging path is not guaranteed to be /boot/grub/efi.img.
EFI_INDEX="$(printf '%s\\n' "$REPORT" | awk '$1=="El" && $2=="Torito" && $3=="boot" && $4=="img" && $7=="UEFI" { print $6; exit }')"
[[ -n "$EFI_INDEX" ]] || { echo "No se encontró el índice de arranque UEFI en El Torito." >&2; exit 13; }
EFI_PATH="$(printf '%s\\n' "$REPORT" | awk -v n="$EFI_INDEX" '$1=="El" && $2=="Torito" && $3=="img" && $4=="path" && $6==n { print $7; exit }')"
[[ -n "$EFI_PATH" ]] || {
  echo "El catálogo El Torito no identifica la ruta de su imagen UEFI." >&2
  exit 13
}
echo "El Torito EFI image: $EFI_PATH"
xorriso -osirrox on -indev "$ISO" -extract "$EFI_PATH" "$TMP/efi.img" >/dev/null 2>&1
[[ -s "$TMP/efi.img" ]] || { echo "No se pudo extraer la imagen EFI El Torito." >&2; exit 13; }

# The appended GPT ESP must contain exactly the same signed FAT image as El Torito.
ESP_FIRST="$(printf '%s\\n' "$ESP_REPORT" | awk -F: '/First sector:/ { sub(/^[[:space:]]+/, "", $2); split($2, a, /[[:space:]]+/); print a[1]; exit }')"
ESP_LAST="$(printf '%s\\n' "$ESP_REPORT" | awk -F: '/Last sector:/ { sub(/^[[:space:]]+/, "", $2); split($2, a, /[[:space:]]+/); print a[1]; exit }')"
[[ "$ESP_FIRST" =~ ^[0-9]+$ && "$ESP_LAST" =~ ^[0-9]+$ && "$ESP_LAST" -ge "$ESP_FIRST" ]] || {
  echo "No se pudieron leer los límites de la partición ESP GPT." >&2
  exit 14
}
ESP_SECTORS=$((ESP_LAST - ESP_FIRST + 1))
dd if="$ISO" of="$TMP/efi-gpt.img" bs=512 skip="$ESP_FIRST" count="$ESP_SECTORS" status=none
cmp "$TMP/efi.img" "$TMP/efi-gpt.img" >/dev/null || {
  echo "La ESP añadida a GPT no coincide byte a byte con la imagen EFI firmada de El Torito." >&2
  exit 14
}
mcopy -i "$TMP/efi.img" ::/EFI/BOOT/BOOTX64.EFI "$TMP/BOOTX64.EFI"
mcopy -i "$TMP/efi.img" ::/EFI/BOOT/grubx64.efi "$TMP/grubx64.efi"
mcopy -i "$TMP/efi.img" ::/EFI/BOOT/mmx64.efi "$TMP/mmx64.efi"
sbverify --list "$TMP/BOOTX64.EFI" >/dev/null
sbverify --list "$TMP/grubx64.efi" >/dev/null
xorriso -osirrox on -indev "$ISO" -extract /live/vmlinuz "$TMP/vmlinuz" >/dev/null 2>&1
sbverify --list "$TMP/vmlinuz" >/dev/null

xorriso -osirrox on -indev "$ISO" -extract /boot/grub/grub.cfg "$TMP/grub.cfg" >/dev/null 2>&1
grep -Fq 'NOVAOS' "$TMP/grub.cfg"
grep -Fq 'insmod tpm' "$TMP/grub.cfg"
for flag in intel_iommu=on iommu.passthrough=0 iommu.strict=1 lockdown=integrity 'lsm=landlock,lockdown,yama,integrity,apparmor,bpf'; do
  grep -Fq "$flag" "$TMP/grub.cfg"
done
unsquashfs -cat "$TMP/filesystem.squashfs" etc/sysctl.d/99-novaos-eac.conf | grep -Fq 'kernel.kexec_load_disabled = 1'
unsquashfs -cat "$TMP/filesystem.squashfs" var/lib/dpkg/status > "$TMP/dpkg-status"
grep -Fq 'Package: steam-installer' "$TMP/dpkg-status"
for package in fwupd dmidecode lm-sensors linux-cpupower zram-tools python3-psutil intel-gpu-tools; do
  grep -Fq "Package: $package" "$TMP/dpkg-status" || { echo "Falta el paquete de hardware: $package" >&2; exit 9; }
done
awk 'BEGIN { RS=""; FS="\n" } { package=0; installed=0; version=0; for (i=1; i<=NF; i++) { if ($i == "Package: linux-image-amd64") package=1; if ($i == "Status: install ok installed") installed=1; if ($i ~ /^Version: 7\./) version=1; } if (package && installed && version) found=1; } END { exit !found }' "$TMP/dpkg-status" || { echo "No se detectó el metapaquete de kernel Debian 7.x instalado." >&2; exit 10; }
# Revisar únicamente el menú de arranque. La búsqueda anterior también
# escaneaba todos los nombres del filesystem y daba falsos positivos por
# recursos/documentación upstream que no se muestran durante el arranque.
if grep -Eqi 'menuentry[[:space:]]+"LordOS|crown[.]png|lumo-celestial' "$TMP/grub.cfg"; then
  echo "Se encontró marca gráfica upstream en el menú de arranque GRUB." >&2
  grep -Ein 'menuentry|crown[.]png|lumo-celestial' "$TMP/grub.cfg" >&2 || true
  exit 7
fi

ACTUAL="$(sha256sum "$ISO" | awk '{print $1}')"
echo "$ACTUAL  $(basename "$ISO")"
echo "NOVAOS GLASS NATIVE ISO QA: PASS"
echo "BIOS + UEFI + Debian shim/GRUB/kernel signatures + TPM measurement hook + EAC kernel flags + ISO9660 + SquashFS + NOVA Glass: PASS"
echo "Prueba física de GPU, Wi-Fi, audio, suspensión, teclado/touchpad y consumo RAM: pendiente."
