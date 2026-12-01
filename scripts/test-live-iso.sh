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

sudo mount -t iso9660 -o loop,ro,nosuid,nodev "$ISO" "$TMP/iso"
SQUASH="$TMP/iso/live/filesystem.squashfs"
[[ -s "$SQUASH" ]] || { echo "No existe /live/filesystem.squashfs dentro de la ISO." >&2; exit 1; }
unsquashfs -s "$SQUASH" >/dev/null
sudo mount -t squashfs -o loop,ro,nosuid,nodev "$SQUASH" "$TMP/root"
ROOT="$TMP/root"

required=(
 usr/bin/openbox usr/bin/plank usr/bin/tint2 usr/bin/jgmenu
 usr/bin/picom usr/bin/pcmanfm usr/bin/netsurf-gtk usr/bin/hardinfo2
 usr/sbin/lightdm usr/sbin/slick-greeter usr/bin/light-locker
 usr/bin/yad usr/bin/dm-tool usr/bin/nova-menu usr/bin/nova-finder
 usr/bin/nova-browser usr/bin/nova-settings usr/bin/nova-power-menu
 usr/bin/nova-dock-config usr/bin/nova-status usr/bin/nova-profile
 usr/bin/nova-control-center usr/bin/nova-volume usr/bin/nova-brightness
 usr/bin/nova-network usr/bin/nova-bluetooth usr/bin/nova-hardware
 usr/bin/nova-audio-start usr/bin/nova-personalize usr/bin/nova-startup-sound usr/bin/nova-drivers
 usr/bin/nova-compositor-start usr/bin/nova-hardware-enable
 usr/sbin/ethtool
 usr/sbin/ip
 etc/systemd/system/nova-hardware-enable.service
 etc/modules-load.d/nova-laptop-input.conf
 etc/X11/xorg.conf.d/40-nova-libinput.conf
 etc/NetworkManager/conf.d/10-novaos-hardware.conf
 usr/share/backgrounds/novaos/nova-nature-alpine.png
 usr/share/backgrounds/novaos/nova-nature-forest.png
 usr/share/backgrounds/novaos/nova-nature-coastal.png
 usr/share/backgrounds/novaos/nova-nature-alpine.jpg
 usr/share/backgrounds/novaos/nova-nature-forest.jpg
 usr/share/backgrounds/novaos/nova-nature-coastal.jpg
 usr/sbin/plymouth-set-default-theme
 usr/share/xsessions/nova.desktop
 usr/share/plank/themes/NOVA-Glass/dock.theme
 usr/share/themes/NOVA-MacGlass/openbox-3/themerc
 usr/share/themes/NOVA-MacGlass/openbox-3/close.xbm
 usr/share/themes/NOVA-MacGlass/openbox-3/iconify.xbm
 usr/share/themes/NOVA-MacGlass/openbox-3/max.xbm
 usr/share/themes/NOVA-MacGlass/openbox-3/max_toggled.xbm
 usr/share/backgrounds/novaos/nova-golden-gate.png
 usr/share/backgrounds/novaos/nova-golden-gate-night.png
 usr/share/sounds/novaos/startup.wav
 usr/share/plymouth/themes/nova-golden-gate/nova-golden-gate.plymouth
 usr/share/plymouth/themes/nova-golden-gate/nova-golden-gate.script
 usr/share/plymouth/themes/nova-golden-gate/logo.png
 usr/share/plymouth/themes/nova-golden-gate/progress-track.png
 usr/share/plymouth/themes/nova-golden-gate/progress-fill.png
 etc/plymouth/plymouthd.conf
 etc/lightdm/slick-greeter.conf
 etc/lightdm/lightdm.conf.d/50-novaos.conf
 usr/share/applications/nova-installer.desktop
 usr/share/applications/nova-hardware.desktop
 usr/share/applications/nova-control-center.desktop
 usr/share/applications/nova-drivers.desktop
 usr/share/applications/nova-volume.desktop
 usr/share/applications/nova-brightness.desktop
 usr/share/icons/hicolor/scalable/apps/novaos-mark.svg
 usr/share/icons/hicolor/scalable/apps/nova-finder.svg
 usr/share/icons/hicolor/scalable/apps/nova-hardware.svg
 usr/share/pixmaps/novaos-mark.svg
 etc/skel/.face
 etc/skel/.config/plank/dock1/launchers/nova-hardware.dockitem
 etc/skel/.config/plank/dock1/launchers/nova-drivers.dockitem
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

grep -Fq 'FillStartColor=232;;244;;255;;58' "$ROOT/usr/share/plank/themes/NOVA-Glass/dock.theme"
grep -Fq 'FillEndColor=16;;34;;55;;86' "$ROOT/usr/share/plank/themes/NOVA-Glass/dock.theme"
grep -Fq 'blur-background = true' "$ROOT/etc/skel/.config/picom/picom.conf"
grep -Eq 'background=.*/nova-nature-alpine\.(jpg|png)' "$ROOT/etc/lightdm/slick-greeter.conf"
grep -Fq 'show-clock=true' "$ROOT/etc/lightdm/slick-greeter.conf"
grep -Fq 'content-align=center' "$ROOT/etc/lightdm/slick-greeter.conf"
grep -Fq 'greeter-session=slick-greeter' "$ROOT/etc/lightdm/lightdm.conf.d/50-novaos.conf"
grep -Fq 'position_mode = pointer' "$ROOT/etc/skel/.config/jgmenu/jgmenurc"
grep -Fq 'panel_size = 100% 28' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'execp_lclick_command = /usr/bin/nova-control-center' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'zoom-enabled true' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'MODE=auto' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'ICON=50' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'zoom-percent 135' "$ROOT/usr/bin/nova-dock-config"
grep -Fq '<titleLayout>CIML</titleLayout>' "$ROOT/etc/skel/.config/openbox/rc.xml"
grep -Fq 'window.active.button.close.image.color: #ff5f57' "$ROOT/usr/share/themes/NOVA-MacGlass/openbox-3/themerc"
grep -Fq 'gtk-theme-name=Arc-Dark' "$ROOT/etc/skel/.config/gtk-3.0/settings.ini"
grep -Fq 'nvidia-detect' "$ROOT/usr/bin/nova-drivers"
grep -Fq 's/#14283e 42/#eaf1f6 42/' "$ROOT/usr/bin/nova-personalize"
grep -Fq 's/#14283e 62/#eaf1f6 72/' "$ROOT/usr/bin/nova-personalize"
grep -Fq 'close_bits[] = { 0x08, 0x1c, 0x3e, 0x7f, 0x7f, 0x3e, 0x1c }' "$ROOT/usr/share/themes/NOVA-MacGlass/openbox-3/close.xbm"
grep -Fq 'wpctl set-volume @DEFAULT_AUDIO_SINK@' "$ROOT/usr/bin/nova-volume"
grep -Fq 'nmcli radio wifi on' "$ROOT/usr/bin/nova-network"
grep -Fq 'rfkill unblock all' "$ROOT/usr/bin/nova-hardware-enable"
grep -Fq 'nmcli radio wifi on' "$ROOT/usr/bin/nova-hardware-enable"
grep -Fq 'modprobe -b "$device_alias"' "$ROOT/usr/bin/nova-hardware-enable"
grep -Fq 'bluetoothctl power on' "$ROOT/usr/bin/nova-hardware-enable"
grep -Fq 'backend = "glx";' "$ROOT/usr/bin/nova-profile"
grep -Fq 'blur-method = "dual_kawase";' "$ROOT/usr/bin/nova-profile"
if grep -Fq 'glx-no-stencil = true;' "$ROOT/usr/bin/nova-profile"; then echo 'GLX blur must retain the stencil buffer' >&2; exit 1; fi
grep -Fq 'backend = "xrender";' "$ROOT/usr/bin/nova-compositor-start"
grep -Eq 'nova-nature-alpine\.(jpg|png)' "$ROOT/etc/skel/.config/novaos/wallpaper"
grep -Fq 'elan_i2c' "$ROOT/etc/modules-load.d/nova-laptop-input.conf"
grep -Fq 'Driver "libinput"' "$ROOT/etc/X11/xorg.conf.d/40-nova-libinput.conf"
grep -Fq 'exec hardinfo2' "$ROOT/usr/bin/nova-hardware"
grep -Fq 'lxpolkit' "$ROOT/etc/skel/.config/openbox/autostart"
grep -Fq 'nova-audio-start' "$ROOT/etc/skel/.config/openbox/autostart"
grep -Fq 'light-locker --lock-on-suspend' "$ROOT/etc/skel/.config/openbox/autostart"
grep -Fq 'panel_position = top center horizontal' "$ROOT/etc/skel/.config/tint2/nova-bar.conf"
grep -Fq 'MODE=auto' "$ROOT/usr/bin/nova-dock-config"
grep -Fq 'Plymouth.SetBootProgressFunction' "$ROOT/usr/share/plymouth/themes/nova-golden-gate/nova-golden-gate.script"
grep -Fq 'nova-startup-sound' "$ROOT/etc/skel/.config/openbox/autostart"
grep -Eq 'background=.*/nova-nature-alpine\.(jpg|png)' "$ROOT/etc/lightdm/slick-greeter.conf"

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
        "jgmenu","picom","lightdm","slick-greeter","light-locker","pcmanfm",
        "netsurf-gtk","hardinfo2","yad","debian-installer-launcher","user-setup",
        "sudo","menu","librsvg2-bin","plymouth","plymouth-themes","network-manager","network-manager-gnome",
        "pipewire","pipewire-pulse","pipewire-alsa","libspa-0.2-bluetooth","wireplumber","rtkit","wpasupplicant","iw","wireless-regdb","xserver-xorg-input-libinput","libinput-tools","i2c-tools","evtest","pavucontrol","zram-tools","arc-theme","nvidia-detect",
        "alsa-ucm-conf","xserver-xorg-video-amdgpu","xserver-xorg-video-radeon",
        "xserver-xorg-video-intel","xserver-xorg-video-nouveau",
        "firmware-intel-graphics","firmware-intel-misc","firmware-intel-sound",
        "firmware-mediatek","firmware-nvidia-graphics","firmware-nvidia-gsp",
        "firmware-qcom-soc","firmware-qcom-media","firmware-libertas",
        "firmware-samsung","firmware-ti-connectivity","firmware-cirrus",
        "firmware-bnx2","firmware-bnx2x","firmware-cavium","firmware-qlogic","firmware-ipw2x00","firmware-zd1211","firmware-carl9170","firmware-ath9k-htc","atmel-firmware","ethtool","iproute2"}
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
echo "BIOS + UEFI + ISO9660 + SquashFS + installer + NOVA Golden Gate Plymouth + auto-hide dock + startup sound + personalization + hardware controls: PASS"
echo "Inicio gráfico, bloqueo interactivo, Wi-Fi/audio y consumo RAM deben probarse en hardware real."
