#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
cd "$ROOT"
required=(README.md LICENSE auto/config config/package-lists/novaos.list.chroot
 config/hooks/live/0100-novaos-system.hook.chroot
 config/hooks/live/0200-novaos-desktop-completion.hook.chroot
 config/hooks/live/0300-novaos-golden-gate.hook.chroot
 config/hooks/live/0400-novaos-hardware-nature.hook.chroot
 scripts/build-iso.sh scripts/test-live-iso.sh scripts/measure-idle.sh)
for f in "${required[@]}"; do [[ -s "$f" ]] || { echo "Falta: $f" >&2; exit 1; }; done
for f in auto/config config/hooks/live/*.hook.chroot; do sh -n "$f"; done
for f in scripts/*.sh; do bash -n "$f"; done

packages=(plank tint2 picom netsurf-gtk hardinfo2 slick-greeter light-locker yad
 network-manager network-manager-gnome wpasupplicant iw wireless-regdb
 pipewire pipewire-pulse pipewire-alsa libspa-0.2-bluetooth rtkit wireplumber
 xserver-xorg-input-libinput libinput-tools i2c-tools evtest
 pavucontrol brightnessctl lxpolkit plymouth plymouth-themes arc-theme nvidia-detect
 xserver-xorg-video-amdgpu xserver-xorg-video-radeon xserver-xorg-video-intel xserver-xorg-video-nouveau
 firmware-intel-graphics firmware-intel-misc firmware-intel-sound firmware-mediatek
 firmware-nvidia-graphics firmware-nvidia-gsp firmware-qcom-soc firmware-qcom-media
 firmware-libertas firmware-samsung firmware-ti-connectivity firmware-cirrus
 firmware-bnx2 firmware-bnx2x firmware-cavium firmware-qlogic firmware-ipw2x00 firmware-zd1211 firmware-carl9170 firmware-ath9k-htc atmel-firmware ethtool iproute2 alsa-ucm-conf
 firmware-linux firmware-linux-free firmware-linux-nonfree xserver-xorg-video-vesa xserver-xorg-video-fbdev)
for p in "${packages[@]}"; do
  grep -Eq "^$p$" config/package-lists/novaos.list.chroot || {
    echo "Falta paquete requerido: $p" >&2; exit 1;
  }
done

grep -Fq 'position_mode = pointer' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'panel_size = 100% 28' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'greeter-session=slick-greeter' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'wpctl set-volume @DEFAULT_AUDIO_SINK@' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'nm-applet' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'hardinfo2' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'nova-control-center' config/hooks/live/0200-novaos-desktop-completion.hook.chroot
grep -Fq 'FillStartColor=230;;242;;252;;78' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'zoom-enabled true' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'blur-background = true' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'NOVA-Glass' config/hooks/live/0100-novaos-system.hook.chroot
grep -Fq 'Theme=nova-golden-gate' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'Plymouth.SetBootProgressFunction' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'MODE=auto' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'icon-size "$ICON"' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'nova-personalize' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'background=/usr/share/backgrounds/novaos/nova-golden-gate.png' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'FillEndColor=18;;37;;58;;112' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'zoom-percent 135' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'ICON=50' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq '<titleLayout>CIML</titleLayout>' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'window.active.button.close.image.color: #ff5f57' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'gtk-theme-name=Arc-Dark' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'nova-drivers' config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'backend = "glx";' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'blur-method = "dual_kawase";' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'rfkill unblock all' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'modprobe -b "$device_alias"' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'download_wallpaper' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'nmcli radio wifi on' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'elan_i2c' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'nova-nature-alpine.png' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq 'nova-compositor-start' config/hooks/live/0400-novaos-hardware-nature.hook.chroot
grep -Fq "s/#14283e 58/#eaf1f6 58/" config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq "s/#14283e 76/#eaf1f6 82/" config/hooks/live/0300-novaos-golden-gate.hook.chroot
grep -Fq 'close_bits[] = { 0x08, 0x1c, 0x3e, 0x7f, 0x7f, 0x3e, 0x1c }' config/hooks/live/0300-novaos-golden-gate.hook.chroot

python3 - <<'PY'
from pathlib import Path
import re
hook=(Path("config/hooks/live/0200-novaos-desktop-completion.hook.chroot").read_text() + "\n" + Path("config/hooks/live/0300-novaos-golden-gate.hook.chroot").read_text() + "\n" + Path("config/hooks/live/0400-novaos-hardware-nature.hook.chroot").read_text())
for marker in ("nova-volume", "nova-brightness", "nova-network", "nova-hardware",
               "nova-control-center", "nova-personalize", "nova-golden-gate", "startup.wav", "slick-greeter", "light-locker",
               "pipewire.socket", "lxpolkit", "position_mode = pointer", "nova-drivers", "NOVA-MacGlass", "Arc-Dark", "FillStartColor=230;;242;;252;;78", "nova-hardware-enable.service", "backend = \"glx\";", "dual_kawase", "nova-nature-alpine.png", "libinput touchpads"):
    if marker not in hook:
        raise SystemExit("Falta integración de escritorio: " + marker)
packages=Path("config/package-lists/novaos.list.chroot").read_text()
for package in ("hardinfo2", "slick-greeter", "light-locker", "yad", "pipewire-pulse", "pipewire-alsa", "libspa-0.2-bluetooth", "rtkit", "wpasupplicant", "iw", "wireless-regdb", "xserver-xorg-input-libinput", "libinput-tools", "i2c-tools", "evtest", "arc-theme", "nvidia-detect", "firmware-intel-graphics", "firmware-nvidia-graphics", "firmware-ipw2x00", "firmware-zd1211", "firmware-carl9170", "firmware-ath9k-htc", "atmel-firmware", "ethtool", "iproute2"):
    if not re.search(r"^" + re.escape(package) + r"$", packages, re.M):
        raise SystemExit("Falta paquete: " + package)
# Ensure ISO QA assertions match the final (last-applied) desktop hook, not an older base hook.
final_hook=Path("config/hooks/live/0300-novaos-golden-gate.hook.chroot").read_text()
iso_test=Path("scripts/test-live-iso.sh").read_text()
def final_heredoc(target):
    marker=f"cat > {target} <<'EOF'"+chr(10)
    blocks=re.findall(re.escape(marker)+r"(.*?)"+chr(10)+r"EOF", final_hook, re.S)
    if not blocks:
        raise SystemExit("No se encontró configuración final generada: "+target)
    return blocks[-1]
greeter=final_heredoc("/etc/lightdm/slick-greeter.conf")
tint2=final_heredoc("/etc/skel/.config/tint2/nova-bar.conf")
background=re.search(r"^background=(.+)$", greeter, re.M)
panel_size=re.search(r"^panel_size = (.+)$", tint2, re.M)
if not background or not panel_size:
    raise SystemExit("La configuración final de Slick Greeter o Tint2 está incompleta")
# The 0400 hook intentionally changes the desktop/login default from Golden Gate to Alpine Nature.
nature_hook=Path("config/hooks/live/0400-novaos-hardware-nature.hook.chroot").read_text()
background_value=background.group(1)
# 0400 prefers the downloaded Alpine JPG when reachable and uses the bundled PNG otherwise.
background_check="grep -Eq 'background=.*/nova-nature-alpine\\.(jpg|png)' \"$ROOT/etc/lightdm/slick-greeter.conf\""
if background_check not in iso_test:
    raise SystemExit("La QA de ISO no acepta las variantes fotográfica y de respaldo del fondo Alpine")
panel_check=f"grep -Fq 'panel_size = {panel_size.group(1)}' \"$ROOT/etc/skel/.config/tint2/nova-bar.conf\""
if panel_check not in iso_test:
    raise SystemExit("La QA de ISO no coincide con la altura del panel: "+panel_size.group(1))
if "nova-glass.png" in iso_test:
    raise SystemExit("La QA aún contiene una referencia obsoleta a nova-glass.png")
print("ISO QA assertions match final Slick Greeter wallpaper and Tint2 panel height: OK")
print("NOVA hardware controls, network, audio, lock screen and glass menu: OK")
PY

echo "NOVAOS project validation: PASS"
