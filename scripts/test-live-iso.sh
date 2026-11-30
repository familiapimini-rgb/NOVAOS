#!/usr/bin/env bash
set -Eeuo pipefail
trap 's=$?; echo "QA ERROR línea $LINENO: $BASH_COMMAND" >&2; exit "$s"' ERR
ISO="${1:-}"
[[ -n "$ISO" && -s "$ISO" ]] || { echo "Uso: $0 archivo.iso" >&2; exit 2; }
SIZE="$(stat -c '%s' "$ISO")"
(( SIZE <= 3500000000 )) || { echo "ISO supera 3.5 GB: $SIZE bytes" >&2; exit 1; }
for c in file xorriso unsquashfs sha256sum; do command -v "$c" >/dev/null || { echo "Falta $c" >&2; exit 3; }; done
file "$ISO" | grep -q 'ISO 9660'
ELTORITO="$(xorriso -indev "$ISO" -report_el_torito plain 2>&1)"
printf '%s\n' "$ELTORITO" | grep -qi 'El Torito'
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
xorriso -osirrox on -indev "$ISO" -extract /live/filesystem.squashfs "$TMP/filesystem.squashfs" >/dev/null 2>&1
[[ -s "$TMP/filesystem.squashfs" ]]
unsquashfs -no-progress -d "$TMP/root" "$TMP/filesystem.squashfs" >/dev/null
ROOT="$TMP/root"
required=(
 usr/bin/openbox usr/bin/plank usr/bin/tint2 usr/bin/jgmenu
 usr/bin/picom usr/bin/pcmanfm usr/bin/netsurf-gtk
 usr/sbin/lightdm usr/sbin/debian-installer-launcher
 usr/bin/nova-menu usr/bin/nova-finder usr/bin/nova-browser
 usr/bin/nova-settings usr/bin/nova-power-menu usr/bin/nova-dock-config
 usr/bin/nova-status usr/share/xsessions/nova.desktop
 usr/share/plank/themes/NOVA-Glass/dock.theme
 usr/share/applications/debian-installer-launcher.desktop
 usr/share/applications/nova-finder.desktop
 usr/share/applications/nova-browser.desktop
 usr/share/applications/nova-settings.desktop
 etc/skel/.config/openbox/autostart
 etc/skel/.config/openbox/rc.xml
 etc/skel/.config/tint2/nova-bar.conf
 etc/skel/.config/jgmenu/jgmenurc
 etc/skel/.config/picom/picom.conf
 etc/systemd/system/nova-live-autologin.service
 etc/novaos-release
)
for p in "${required[@]}"; do [[ -s "$ROOT/$p" ]] || { echo "Falta en Live: $p" >&2; exit 1; }; done
grep -Fq 'FillStartColor=225;;238;;255;;142' "$ROOT/usr/share/plank/themes/NOVA-Glass/dock.theme"
grep -Fq 'blur-background = true' "$ROOT/etc/skel/.config/picom/picom.conf"
grep -Fq 'panel_position = top center horizontal' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'zoom-enabled true' "$ROOT/usr/bin/nova-dock-config"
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
            k,v=line.split(": ",1); fields[k]=v
    if fields.get("Status")=="install ok installed":
        installed.add(fields.get("Package",""))
needed={"live-boot","live-config","xserver-xorg","openbox","plank","tint2",
        "jgmenu","picom","lightdm","pcmanfm","netsurf-gtk",
        "debian-installer-launcher","network-manager","pipewire-pulse","zram-tools"}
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
echo "ISO 9660 + El Torito + SquashFS + NOVA Glass + Installer files: PASS"
echo "La prueba gráfica, de glass y RAM en hardware sigue pendiente."
