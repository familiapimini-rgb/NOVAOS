#!/usr/bin/env bash
set -Eeuo pipefail
trap 's=$?; echo "QA ERROR línea $LINENO: $BASH_COMMAND" >&2; exit "$s"' ERR

ISO="${1:-}"
[[ -n "$ISO" && -s "$ISO" ]] || { echo "Uso: $0 archivo.iso" >&2; exit 2; }
SIZE="$(stat -c '%s' "$ISO")"
(( SIZE <= 3500000000 )) || { echo "ISO supera 3.5 GB: $SIZE bytes" >&2; exit 1; }
for c in file xorriso unsquashfs sha256sum find; do
  command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 3; }
done
command -v mount >/dev/null || { echo "Falta mount (util-linux)." >&2; exit 3; }
command -v sudo >/dev/null || { echo "Falta sudo para inspección de solo lectura." >&2; exit 3; }

file "$ISO" | grep -q 'ISO 9660'
ELTORITO="$(xorriso -indev "$ISO" -report_el_torito plain 2>&1)"
printf '%s\n' "$ELTORITO"
printf '%s\n' "$ELTORITO" | grep -qi 'BIOS'
printf '%s\n' "$ELTORITO" | grep -qi 'UEFI'

TMP="$(mktemp -d)"
mkdir -p "$TMP/iso" "$TMP/root"
cleanup() {
  sudo umount "$TMP/root" 2>/dev/null || true
  sudo umount "$TMP/iso" 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT

# Mount the ISO and its SquashFS read-only. Do not expand the entire rootfs:
# that would need several extra GiB and caused the previous QA false-negative.
sudo mount -t iso9660 -o loop,ro,nosuid,nodev "$ISO" "$TMP/iso"
SQUASH="$TMP/iso/live/filesystem.squashfs"
[[ -s "$SQUASH" ]] || { echo "No existe /live/filesystem.squashfs dentro de la ISO." >&2; exit 1; }
unsquashfs -s "$SQUASH" >/dev/null
sudo mount -t squashfs -o loop,ro,nosuid,nodev "$SQUASH" "$TMP/root"
ROOT="$TMP/root"

required=(
 usr/bin/openbox usr/bin/plank usr/bin/tint2 usr/bin/jgmenu
 usr/bin/picom usr/bin/pcmanfm usr/bin/netsurf-gtk
 usr/sbin/lightdm usr/bin/nova-menu usr/bin/nova-finder
 usr/bin/nova-browser usr/bin/nova-settings usr/bin/nova-power-menu
 usr/bin/nova-dock-config usr/bin/nova-status usr/bin/nova-profile
 usr/share/xsessions/nova.desktop
 usr/share/plank/themes/NOVA-Glass/dock.theme
 usr/share/backgrounds/novaos/nova-glass.png
 etc/lightdm/lightdm-gtk-greeter.conf
 usr/bin/rsvg-convert usr/bin/feh
 usr/share/applications/nova-installer.desktop
 usr/share/applications/nova-finder.desktop
 usr/share/applications/nova-browser.desktop
 usr/share/applications/nova-settings.desktop
 usr/share/applications/nova-location.desktop
 etc/skel/.config/plank/dock1/launchers/nova-finder.dockitem
 etc/skel/.config/plank/dock1/launchers/nova-browser.dockitem
 etc/skel/.config/plank/dock1/launchers/nova-settings.dockitem
 etc/skel/.config/openbox/autostart
 etc/skel/.config/openbox/rc.xml
 etc/skel/.config/tint2/nova-bar.conf
 etc/skel/.config/jgmenu/jgmenurc
 etc/skel/.config/jgmenu/prepend.csv
 etc/skel/.config/picom/picom.conf
 etc/systemd/system/nova-live-autologin.service
 etc/novaos-release
)
for p in "${required[@]}"; do
  [[ -s "$ROOT/$p" ]] || { echo "Falta en el sistema Live: $p" >&2; exit 1; }
done

INSTALLER_BIN="$(find "$ROOT/usr" \( -type f -o -type l \) -path '*/debian-installer-launcher' -print -quit)"
[[ -n "$INSTALLER_BIN" && -x "$INSTALLER_BIN" ]] || {
  echo "No está instalado /usr/sbin/debian-installer-launcher." >&2; exit 1;
}
SU_TO_ROOT="$(find "$ROOT/usr" \( -type f -o -type l \) -name su-to-root -print -quit)"
[[ -n "$SU_TO_ROOT" && -x "$SU_TO_ROOT" ]] || {
  echo "Falta su-to-root para ejecutar el instalador gráfico con privilegios." >&2; exit 1;
}

grep -Fq 'FillStartColor=225;;238;;255;;142' "$ROOT/usr/share/plank/themes/NOVA-Glass/dock.theme"
grep -Fq 'blur-background = true' "$ROOT/etc/skel/.config/picom/picom.conf"
grep -Fq 'background=/usr/share/backgrounds/novaos/nova-glass.png' "$ROOT/etc/lightdm/lightdm-gtk-greeter.conf"
grep -Fq 'indicators=' "$ROOT/etc/lightdm/lightdm-gtk-greeter.conf"
grep -Fq 'feh --no-fehbg --bg-fill' "$ROOT/etc/skel/.config/openbox/autostart"
grep -Fq 'panel_position = top center horizontal' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'background_color = #17243a 72' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'zoom-enabled true' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'theme "'\''NOVA-Glass'\''"' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'gsub(/%/,"",$4); print $4' "$ROOT/usr/bin/nova-status"
grep -Fq 'color_sel_bg = #7297c7 95' "$ROOT/etc/skel/.config/jgmenu/jgmenurc"
grep -Fq 'Instalar NOVAOS,su-to-root -X -c /usr/sbin/debian-installer-launcher' "$ROOT/etc/skel/.config/jgmenu/prepend.csv"
grep -Fq 'ConditionKernelCommandLine=boot=live' "$ROOT/etc/systemd/system/nova-live-autologin.service"

python3 - "$ROOT" <<'PY'
from pathlib import Path
import sys
root=Path(sys.argv[1])
status=(root/"var/lib/dpkg/status").read_text(errors="replace")
installed=set()
for para in status.split("\n\n"):
    fields={}
    for line in para.splitlines():
        if ": " in line:
            k,v=line.split(": ",1)
            fields[k]=v
    if fields.get("Status")=="install ok installed":
        installed.add(fields.get("Package",""))
needed={"live-boot","live-config","xserver-xorg","openbox","plank","tint2",
        "jgmenu","picom","lightdm","pcmanfm","netsurf-gtk",
        "debian-installer-launcher","user-setup","sudo","menu","librsvg2-bin","network-manager","pipewire-pulse","zram-tools"}
missing=sorted(needed-installed)
if missing:
    raise SystemExit("Paquetes faltantes: "+", ".join(missing))
forbidden={"xfce4","gnome-shell","kde-plasma-desktop","lxqt","gnome-session"}
found=sorted(forbidden & installed)
if found:
    raise SystemExit("Entorno de escritorio no solicitado incluido: "+", ".join(found))
PY

sha256sum "$ISO"
echo "NOVAOS LIVE STATIC QA: PASS"
echo "BIOS + UEFI + ISO9660 + SquashFS (read-only mount) + installer + NOVA Glass: PASS"
echo "Inicio gráfico y consumo RAM deben probarse en hardware real."
